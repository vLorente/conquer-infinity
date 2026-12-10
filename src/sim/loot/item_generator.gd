class_name ItemGenerator
extends RefCounted
## Rolls new items: base, rarity and offensive affixes (GDD Loot §1 Roll 2, §4).
##
## Magic items get 1 prefix + 1 suffix, Rare items 2 + 2, never the same affix
## twice. Each affix gets a random Tier among those its item level allows and a
## random value inside that Tier. Unique items (GDD Loot §8.7) are picked at random
## among the Uniques of the item type (Rare when there is none) and get their fixed
## affixes at the best value of the highest Tier their item level allows. All
## randomness comes from the given stream.

## Prefixes (and suffixes) rolled per rarity.
const PREFIXES_BY_RARITY: Dictionary[int, int] = {
	Item.Rarity.COMMON: 0, Item.Rarity.MAGIC: 1, Item.Rarity.RARE: 2
}
## Item types of the starter set every new account receives (Common, item level 1).
const STARTER_TYPES: Array[StringName] = [
	&"weapon", &"offhand", &"helmet", &"chest", &"gloves", &"boots"
]
## Forge materials (GDD Crafting §2.2), in display order.
const MATERIALS: Array[StringName] = [&"forge_dust", &"crystal_essence", &"relic_shard"]
## Material given by dismantling an item of each rarity (GDD Loot §7.2).
const DISMANTLE_MATERIALS: Dictionary[int, StringName] = {
	Item.Rarity.COMMON: &"forge_dust",
	Item.Rarity.MAGIC: &"forge_dust",
	Item.Rarity.RARE: &"crystal_essence",
	Item.Rarity.UNIQUE: &"relic_shard",
}
## Balance parameter with the amount given per rarity.
const DISMANTLE_AMOUNT_KEYS: Dictionary[int, StringName] = {
	Item.Rarity.COMMON: &"dismantle_dust_common",
	Item.Rarity.MAGIC: &"dismantle_dust_magic",
	Item.Rarity.RARE: &"dismantle_essence_rare",
	Item.Rarity.UNIQUE: &"dismantle_shard_unique",
}

var _params: BalanceParams
var _curve: ZoneCurve
var _bases: Dictionary[StringName, ItemBaseDef]
var _affixes: Array[AffixDef]
var _uniques: Dictionary[StringName, UniqueDef]


func _init(
	params: BalanceParams,
	curve: ZoneCurve,
	bases: Dictionary[StringName, ItemBaseDef],
	affixes: Array[AffixDef],
	uniques: Dictionary[StringName, UniqueDef] = {}
) -> void:
	_params = params
	_curve = curve
	_bases = bases
	_affixes = affixes
	_uniques = uniques


## Rolls an item of [param item_type] and [param ilvl] using rarity weights
## [code][common, magic, rare, unique][/code].
func generate(
	rng: RandomNumberGenerator, item_type: StringName, ilvl: int, weights: PackedFloat32Array
) -> Item:
	var item: Item = Item.new()
	item.item_type = item_type
	item.ilvl = maxi(1, ilvl)
	item.base_id = _pick_base(rng, item_type)
	item.rarity = _pick_rarity(rng, weights)
	if item.rarity == Item.Rarity.UNIQUE:
		var candidates: Array[UniqueDef] = uniques_of_type(item_type)
		if not candidates.is_empty():
			_make_unique(item, candidates[rng.randi_range(0, candidates.size() - 1)])
			return item
		item.rarity = Item.Rarity.RARE
	var count: int = PREFIXES_BY_RARITY[item.rarity]
	_roll_affixes(rng, item, &"prefix", count)
	_roll_affixes(rng, item, &"suffix", count)
	return item


## A random item type among those that have bases, weighted by how many slots it
## fills ("random slot": rings are 2 of the 9 slots).
func random_item_type(rng: RandomNumberGenerator) -> StringName:
	var types: Array[StringName] = []
	for item_type: String in ItemBaseDef.ITEM_TYPES:
		if not _bases_of_type(StringName(item_type)).is_empty():
			for _slot: StringName in InventoryState.slots_for_type(StringName(item_type)):
				types.append(StringName(item_type))
	return types[rng.randi_range(0, types.size() - 1)]


## Rarity weights of monster drops.
func drop_weights() -> PackedFloat32Array:
	return _weights(&"rarity_weight_")


## Rarity weights of the Gambling Shop.
func gamble_weights() -> PackedFloat32Array:
	return _weights(&"gamble_weight_")


## Unique definitions of [param item_type], in data order.
func uniques_of_type(item_type: StringName) -> Array[UniqueDef]:
	var result: Array[UniqueDef] = []
	for unique: UniqueDef in _uniques.values():
		if unique.item_type == item_type:
			result.append(unique)
	return result


## A Unique item [param unique_id] of [param ilvl] (for tests and tools); null when
## the id is unknown.
func create_unique(unique_id: StringName, ilvl: int) -> Item:
	var unique: UniqueDef = _uniques.get(unique_id)
	if unique == null:
		return null
	var item: Item = Item.new()
	item.ilvl = maxi(1, ilvl)
	_make_unique(item, unique)
	return item


## The Common, item level 1 starter set (first base of each starter type).
func starter_set() -> Array[Item]:
	var result: Array[Item] = []
	for item_type: StringName in STARTER_TYPES:
		var bases: Array[ItemBaseDef] = _bases_of_type(item_type)
		if bases.is_empty():
			continue
		var item: Item = Item.new()
		item.item_type = item_type
		item.base_id = bases[0].id
		result.append(item)
	return result


## Forge material received for dismantling [param item] (GDD Loot §7.2).
func dismantle_material(item: Item) -> StringName:
	return DISMANTLE_MATERIALS[item.rarity]


## Amount of [method dismantle_material] received for dismantling [param item].
func dismantle_amount(item: Item) -> int:
	return _params.get_int(DISMANTLE_AMOUNT_KEYS[item.rarity])


func _weights(prefix: StringName) -> PackedFloat32Array:
	var weights: PackedFloat32Array = PackedFloat32Array()
	for rarity: String in ["common", "magic", "rare", "unique"]:
		weights.append(_params.get_value(StringName(prefix + rarity)))
	return weights


## Turns [param item] into the Unique [param unique]: its base and its fixed affixes
## at the best value of the highest Tier allowed by the item level.
func _make_unique(item: Item, unique: UniqueDef) -> void:
	item.rarity = Item.Rarity.UNIQUE
	item.unique_id = unique.id
	item.item_type = unique.item_type
	item.base_id = unique.base_id
	item.affixes.clear()
	for affix_id: StringName in unique.affix_ids:
		var best: AffixDef = null
		for tier: AffixDef in _allowed_tiers(affix_id, item.ilvl):
			if best == null or tier.tier < best.tier:
				best = tier
		if best != null:
			item.affixes.append(_affix_entry(best, best.max_value))


func _pick_base(rng: RandomNumberGenerator, item_type: StringName) -> StringName:
	var bases: Array[ItemBaseDef] = _bases_of_type(item_type)
	if bases.is_empty():
		return &""
	return bases[rng.randi_range(0, bases.size() - 1)].id


func _pick_rarity(rng: RandomNumberGenerator, weights: PackedFloat32Array) -> Item.Rarity:
	var total: float = 0.0
	for weight: float in weights:
		total += maxf(weight, 0.0)
	if total <= 0.0:
		return Item.Rarity.COMMON
	var roll: float = rng.randf() * total
	for index: int in weights.size():
		roll -= maxf(weights[index], 0.0)
		if roll < 0.0:
			return index as Item.Rarity
	return (weights.size() - 1) as Item.Rarity


func _roll_affixes(rng: RandomNumberGenerator, item: Item, kind: StringName, count: int) -> void:
	for _i: int in count:
		var ids: Array[StringName] = _available_ids(item, kind)
		if ids.is_empty():
			return
		var affix_id: StringName = ids[rng.randi_range(0, ids.size() - 1)]
		var tiers: Array[AffixDef] = _allowed_tiers(affix_id, item.ilvl)
		var tier: AffixDef = tiers[rng.randi_range(0, tiers.size() - 1)]
		item.affixes.append(_affix_entry(tier, rng.randf_range(tier.min_value, tier.max_value)))


## Stored affix of [param tier] with the raw [param value] (before affix_value_mult).
func _affix_entry(tier: AffixDef, value: float) -> Dictionary:
	return {
		"id": String(tier.id),
		"kind": String(tier.kind),
		"stat": String(tier.stat),
		"tier": tier.tier,
		"value": value * _params.get_value(&"affix_value_mult"),
	}


## Affix ids of [param kind] that the item can still roll (no duplicates and at
## least one Tier allowed by its item level), in data order.
func _available_ids(item: Item, kind: StringName) -> Array[StringName]:
	var taken: Array[StringName] = []
	for affix: Dictionary in item.affixes:
		taken.append(StringName(affix["id"]))
	var ids: Array[StringName] = []
	for affix: AffixDef in _affixes:
		if affix.kind == kind and affix.min_ilvl <= item.ilvl:
			if not affix.id in taken and not affix.id in ids:
				ids.append(affix.id)
	return ids


func _allowed_tiers(affix_id: StringName, ilvl: int) -> Array[AffixDef]:
	var tiers: Array[AffixDef] = []
	for affix: AffixDef in _affixes:
		if affix.id == affix_id and affix.min_ilvl <= ilvl:
			tiers.append(affix)
	return tiers


func _bases_of_type(item_type: StringName) -> Array[ItemBaseDef]:
	var result: Array[ItemBaseDef] = []
	for base: ItemBaseDef in _bases.values():
		if base.item_type == item_type:
			result.append(base)
	return result
