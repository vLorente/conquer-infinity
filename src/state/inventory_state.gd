class_name InventoryState
extends RefCounted
## Account-wide items: the stash and the equipped set (GDD Loot §3). Survives
## prestige; every item is equippable at any time (no level requirement).

## Equipment slots in display order.
const SLOTS: Array[StringName] = [
	&"weapon", &"offhand", &"helmet", &"chest", &"gloves", &"boots", &"amulet", &"ring_1", &"ring_2"
]

## Every owned item (equipped or not), keyed by uid.
var items: Dictionary[int, Item] = {}
## Equipped item uid per slot.
var equipped: Dictionary[StringName, int] = {}
var next_uid: int = 1
## Bumped on every change of the owned or equipped items (cache key for stats).
var revision: int = 0
## Equip better items automatically when they arrive (player option, off by default).
var auto_equip: bool = false


## Slots that accept items of [param item_type].
static func slots_for_type(item_type: StringName) -> Array[StringName]:
	if item_type == &"ring":
		return [&"ring_1", &"ring_2"]
	if String(item_type) in ItemBaseDef.ITEM_TYPES:
		return [item_type]
	return []


## Stores [param item] with a new uid and returns that uid.
func add(item: Item) -> int:
	item.uid = next_uid
	next_uid += 1
	items[item.uid] = item
	touch()
	return item.uid


## Marks the inventory as changed (call after editing an item in place).
func touch() -> void:
	revision += 1


## Removes an unequipped item. Returns false for equipped or unknown items.
func remove(uid: int) -> bool:
	if not items.has(uid) or is_equipped(uid):
		return false
	items.erase(uid)
	touch()
	return true


## Item equipped in [param slot], or null.
func equipped_item(slot: StringName) -> Item:
	return items.get(equipped.get(slot, 0))


## Every equipped item.
func equipped_items() -> Array[Item]:
	var result: Array[Item] = []
	for slot: StringName in SLOTS:
		var item: Item = equipped_item(slot)
		if item != null:
			result.append(item)
	return result


## True when [param uid] is equipped in any slot.
func is_equipped(uid: int) -> bool:
	return uid in equipped.values()


## Items in the stash (owned and not equipped), oldest first.
func stash_items() -> Array[Item]:
	var result: Array[Item] = []
	for uid: int in items:
		if not is_equipped(uid):
			result.append(items[uid])
	return result


## Equips [param uid] in [param slot]; the previous item goes back to the stash.
func equip(uid: int, slot: StringName) -> bool:
	var item: Item = items.get(uid)
	if item == null or not slot in slots_for_type(item.item_type):
		return false
	for other_slot: StringName in equipped.keys():
		if equipped[other_slot] == uid:
			equipped.erase(other_slot)
	equipped[slot] = uid
	touch()
	return true


## Serialises to a JSON-friendly dictionary.
func to_dict() -> Dictionary:
	var item_list: Array[Dictionary] = []
	for uid: int in items:
		item_list.append(items[uid].to_dict())
	var equipped_data: Dictionary = {}
	for slot: StringName in equipped:
		equipped_data[String(slot)] = equipped[slot]
	return {
		"items": item_list,
		"equipped": equipped_data,
		"next_uid": next_uid,
		"auto_equip": auto_equip,
	}


## Restores from [method to_dict] output; drops equipped entries that point to
## missing items or the wrong slot.
static func from_dict(data: Dictionary) -> InventoryState:
	var state: InventoryState = InventoryState.new()
	for entry: Variant in data.get("items", []):
		if entry is Dictionary:
			var item: Item = Item.from_dict(entry)
			if item.uid > 0:
				state.items[item.uid] = item
	var max_uid: int = 0
	for uid: int in state.items:
		max_uid = maxi(max_uid, uid)
	state.next_uid = maxi(int(data.get("next_uid", 1)), max_uid + 1)
	var equipped_data: Dictionary = data.get("equipped", {})
	for slot: String in equipped_data:
		state.equip(int(equipped_data[slot]), StringName(slot))
	state.auto_equip = bool(data.get("auto_equip", false))
	return state
