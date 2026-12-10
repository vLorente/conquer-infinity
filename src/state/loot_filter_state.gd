class_name LootFilterState
extends RefCounted
## Player settings of the Loot Filter (GDD Loot §7.1). Account-wide, kept on prestige.
##
## The defaults keep every item: minimum rarity Common for every item type, no item
## level rule and no wanted affixes.

## Default item level margin shown when the rule is first turned on.
const DEFAULT_ILVL_MARGIN: int = 10
## Worst affix Tier of the slice (Tiers go from T10, worst, to T1, best).
const WORST_TIER: int = 10

## Minimum [enum Item.Rarity] kept per item type. Missing types use Common.
var min_rarity: Dictionary[StringName, int] = {}
## When true, items below "account max zone − [member ilvl_margin]" are dismantled.
var ilvl_rule_enabled: bool = false
## Zones below the account's max zone an item level may be and still be kept.
var ilvl_margin: int = DEFAULT_ILVL_MARGIN
## Affix ids the player wants; empty means affixes are not checked.
var wanted_affixes: Array[StringName] = []
## Worst Tier a wanted affix may have (10 = any Tier).
var min_tier: int = WORST_TIER
## Bumped on every change so views know when to refresh.
var revision: int = 0


## Minimum rarity kept for [param item_type].
func min_rarity_of(item_type: StringName) -> int:
	return min_rarity.get(item_type, Item.Rarity.COMMON)


## Keeps only items of [param item_type] of [param rarity] or better. Invalid
## rarities are ignored.
func set_min_rarity(item_type: StringName, rarity: int) -> void:
	if rarity >= Item.Rarity.COMMON and rarity <= Item.Rarity.UNIQUE:
		min_rarity[item_type] = rarity
		touch()


## Turns the item level rule on or off with its zone [param margin] (at least 0).
func set_ilvl_rule(enabled: bool, margin: int) -> void:
	ilvl_rule_enabled = enabled
	ilvl_margin = maxi(margin, 0)
	touch()


## Adds or removes [param affix_id] from the wanted affixes.
func set_affix_wanted(affix_id: StringName, wanted: bool) -> void:
	if wanted and not affix_id in wanted_affixes:
		wanted_affixes.append(affix_id)
	elif not wanted:
		wanted_affixes.erase(affix_id)
	touch()


## Sets the worst Tier (1–10) a wanted affix may have.
func set_min_tier(tier: int) -> void:
	min_tier = clampi(tier, 1, WORST_TIER)
	touch()


## Records a change for views.
func touch() -> void:
	revision += 1


## Serialises to a JSON-friendly dictionary.
func to_dict() -> Dictionary:
	var rarities: Dictionary = {}
	for item_type: StringName in min_rarity:
		rarities[String(item_type)] = min_rarity[item_type]
	var affixes: Array[String] = []
	for affix_id: StringName in wanted_affixes:
		affixes.append(String(affix_id))
	return {
		"min_rarity": rarities,
		"ilvl_rule_enabled": ilvl_rule_enabled,
		"ilvl_margin": ilvl_margin,
		"wanted_affixes": affixes,
		"min_tier": min_tier,
	}


## Restores from [method to_dict] output. Missing or invalid fields keep their defaults.
static func from_dict(data: Dictionary) -> LootFilterState:
	var state: LootFilterState = LootFilterState.new()
	var rarities: Dictionary = (
		data.get("min_rarity") if data.get("min_rarity") is Dictionary else {}
	)
	for item_type: Variant in rarities:
		var rarity: int = int(rarities[item_type])
		if rarity >= Item.Rarity.COMMON and rarity <= Item.Rarity.UNIQUE:
			state.min_rarity[StringName(str(item_type))] = rarity
	state.ilvl_rule_enabled = bool(data.get("ilvl_rule_enabled", false))
	state.ilvl_margin = maxi(int(data.get("ilvl_margin", DEFAULT_ILVL_MARGIN)), 0)
	var affixes: Array = data.get("wanted_affixes") if data.get("wanted_affixes") is Array else []
	for affix_id: Variant in affixes:
		state.wanted_affixes.append(StringName(str(affix_id)))
	state.min_tier = clampi(int(data.get("min_tier", WORST_TIER)), 1, WORST_TIER)
	return state
