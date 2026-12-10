class_name Item
extends RefCounted
## One generated item: base, item level, rarity and rolled affixes (GDD Loot §3–4).
## Unique items also name their [UniqueDef] (GDD Loot §5, §8.7).

enum Rarity { COMMON, MAGIC, RARE, UNIQUE }

## Unique id inside the account inventory.
var uid: int = 0
var base_id: StringName
var item_type: StringName
## Item level = zone where it dropped (or highest zone of the run when gambled).
var ilvl: int = 1
var rarity: Rarity = Rarity.COMMON
## Id of the [UniqueDef] for Unique items, empty otherwise.
var unique_id: StringName = &""
## Rolled affixes: {"id": String, "kind": String, "stat": String, "tier": int,
## "value": float}.
var affixes: Array[Dictionary] = []


## True for Unique items.
func is_unique() -> bool:
	return rarity == Rarity.UNIQUE


## Sum of the rolled values of [param stat].
func stat_total(stat: StringName) -> float:
	var total: float = 0.0
	for affix: Dictionary in affixes:
		if StringName(affix["stat"]) == stat:
			total += float(affix["value"])
	return total


## Serialises to a JSON-friendly dictionary.
func to_dict() -> Dictionary:
	return {
		"uid": uid,
		"base_id": String(base_id),
		"item_type": String(item_type),
		"ilvl": ilvl,
		"rarity": rarity,
		"unique_id": String(unique_id),
		"affixes": affixes.duplicate(true),
	}


## Restores from [method to_dict] output.
static func from_dict(data: Dictionary) -> Item:
	var item: Item = Item.new()
	item.uid = int(data.get("uid", 0))
	item.base_id = StringName(data.get("base_id", ""))
	item.item_type = StringName(data.get("item_type", ""))
	item.ilvl = maxi(1, int(data.get("ilvl", 1)))
	item.rarity = clampi(int(data.get("rarity", 0)), Rarity.COMMON, Rarity.UNIQUE) as Rarity
	item.unique_id = StringName(data.get("unique_id", ""))
	if item.rarity == Rarity.UNIQUE and item.unique_id == &"":
		item.rarity = Rarity.RARE
	for affix: Variant in data.get("affixes", []):
		if affix is Dictionary:
			var entry: Dictionary = affix
			(
				item
				. affixes
				. append(
					{
						"id": String(entry.get("id", "")),
						"kind": String(entry.get("kind", "")),
						"stat": String(entry.get("stat", "")),
						"tier": int(entry.get("tier", 10)),
						"value": float(entry.get("value", 0.0)),
					}
				)
			)
	return item
