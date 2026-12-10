class_name AccountState
extends RefCounted
## Persistent account-wide progress (survives prestige).
##
## Max historical zone drives Embestida and Marcha del Conquistador (GDD Passive Tree
## §3.1.1 and §6); the inventory holds the stash and equipped items (GDD Loot §3);
## the Loot Filter and the forge materials are account-wide too (GDD Loot §7).

## Highest zone ever reached on this account.
var max_zone_reached: int = 0
## Number of prestiges performed on this account.
var prestige_count: int = 0
## Area/Master bosses defeated at least once (zone numbers), for skip rules.
var defeated_boss_zones: PackedInt32Array = PackedInt32Array()
## Stash and equipped items (GDD Loot §3).
var inventory: InventoryState = InventoryState.new()
## Loot Filter settings (GDD Loot §7.1).
var loot_filter: LootFilterState = LootFilterState.new()
## Forge materials from dismantling, by material id (GDD Loot §7.2).
var materials: Dictionary[StringName, int] = {}


## Amount of [param material] owned.
func material(material_id: StringName) -> int:
	return materials.get(material_id, 0)


## Adds [param amount] of [param material_id].
func add_material(material_id: StringName, amount: int) -> void:
	if amount > 0:
		materials[material_id] = material(material_id) + amount


## Serialises to a JSON-friendly dictionary.
func to_dict() -> Dictionary:
	return {
		"max_zone_reached": max_zone_reached,
		"prestige_count": prestige_count,
		"defeated_boss_zones": Array(defeated_boss_zones),
		"inventory": inventory.to_dict(),
		"loot_filter": loot_filter.to_dict(),
		"materials": _materials_dict(),
	}


## Restores from [method to_dict] output. Missing fields keep their defaults.
static func from_dict(data: Dictionary) -> AccountState:
	var state: AccountState = AccountState.new()
	state.max_zone_reached = int(data.get("max_zone_reached", 0))
	state.prestige_count = int(data.get("prestige_count", 0))
	var bosses: Array = data.get("defeated_boss_zones", [])
	for zone: Variant in bosses:
		state.defeated_boss_zones.append(int(zone))
	state.inventory = InventoryState.from_dict(data.get("inventory", {}))
	var filter: Variant = data.get("loot_filter")
	state.loot_filter = LootFilterState.from_dict(filter if filter is Dictionary else {})
	var owned: Dictionary = data.get("materials") if data.get("materials") is Dictionary else {}
	for material_id: Variant in owned:
		var amount: int = LootFilterState.number_or(owned[material_id], 0)
		state.add_material(StringName(str(material_id)), amount)
	return state


func _materials_dict() -> Dictionary:
	var result: Dictionary = {}
	for material_id: StringName in materials:
		result[String(material_id)] = materials[material_id]
	return result
