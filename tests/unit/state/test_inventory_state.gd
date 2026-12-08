extends GdUnitTestSuite
## Tests for InventoryState (src/state/inventory_state.gd).


func _item(item_type: StringName, uid: int = 0) -> Item:
	var item: Item = Item.new()
	item.uid = uid
	item.item_type = item_type
	item.base_id = StringName("base_%s" % item_type)
	return item


func test_add_assigns_increasing_uids() -> void:
	var state: InventoryState = InventoryState.new()
	assert_int(state.add(_item(&"weapon"))).is_equal(1)
	assert_int(state.add(_item(&"helmet"))).is_equal(2)
	assert_int(state.next_uid).is_equal(3)
	assert_int(state.items.size()).is_equal(2)


func test_add_bumps_revision() -> void:
	var state: InventoryState = InventoryState.new()
	var before: int = state.revision
	state.add(_item(&"weapon"))
	assert_int(state.revision).is_greater(before)


func test_touch_bumps_revision() -> void:
	var state: InventoryState = InventoryState.new()
	state.touch()
	assert_int(state.revision).is_equal(1)


func test_remove_unequipped_item() -> void:
	var state: InventoryState = InventoryState.new()
	var uid: int = state.add(_item(&"weapon"))
	var before: int = state.revision
	assert_bool(state.remove(uid)).is_true()
	assert_bool(state.items.has(uid)).is_false()
	assert_int(state.revision).is_greater(before)


func test_remove_equipped_item_fails() -> void:
	var state: InventoryState = InventoryState.new()
	var uid: int = state.add(_item(&"weapon"))
	state.equip(uid, &"weapon")
	var before: int = state.revision
	assert_bool(state.remove(uid)).is_false()
	assert_bool(state.items.has(uid)).is_true()
	assert_int(state.revision).is_equal(before)


func test_remove_unknown_item_fails() -> void:
	var state: InventoryState = InventoryState.new()
	assert_bool(state.remove(99)).is_false()
	assert_int(state.revision).is_equal(0)


func test_equip_into_matching_slot() -> void:
	var state: InventoryState = InventoryState.new()
	var uid: int = state.add(_item(&"helmet"))
	var before: int = state.revision
	assert_bool(state.equip(uid, &"helmet")).is_true()
	assert_int(state.equipped[&"helmet"]).is_equal(uid)
	assert_bool(state.is_equipped(uid)).is_true()
	assert_object(state.equipped_item(&"helmet")).is_same(state.items[uid])
	assert_int(state.revision).is_greater(before)


func test_equip_into_wrong_slot_fails() -> void:
	var state: InventoryState = InventoryState.new()
	var uid: int = state.add(_item(&"helmet"))
	assert_bool(state.equip(uid, &"weapon")).is_false()
	assert_bool(state.equipped.is_empty()).is_true()


func test_equip_unknown_item_fails() -> void:
	var state: InventoryState = InventoryState.new()
	assert_bool(state.equip(5, &"weapon")).is_false()


func test_equip_replaces_previous_item_into_stash() -> void:
	var state: InventoryState = InventoryState.new()
	var old_uid: int = state.add(_item(&"weapon"))
	var new_uid: int = state.add(_item(&"weapon"))
	state.equip(old_uid, &"weapon")
	state.equip(new_uid, &"weapon")
	assert_int(state.equipped[&"weapon"]).is_equal(new_uid)
	assert_bool(state.is_equipped(old_uid)).is_false()
	assert_array(state.stash_items()).contains_exactly([state.items[old_uid]])


func test_equip_moves_ring_between_slots() -> void:
	var state: InventoryState = InventoryState.new()
	var uid: int = state.add(_item(&"ring"))
	state.equip(uid, &"ring_1")
	assert_bool(state.equip(uid, &"ring_2")).is_true()
	assert_bool(state.equipped.has(&"ring_1")).is_false()
	assert_int(state.equipped[&"ring_2"]).is_equal(uid)


func test_two_rings_fill_both_slots() -> void:
	var state: InventoryState = InventoryState.new()
	var first: int = state.add(_item(&"ring"))
	var second: int = state.add(_item(&"ring"))
	state.equip(first, &"ring_1")
	state.equip(second, &"ring_2")
	assert_int(state.equipped_items().size()).is_equal(2)
	assert_array(state.stash_items()).is_empty()


func test_stash_items_excludes_equipped() -> void:
	var state: InventoryState = InventoryState.new()
	var equipped_uid: int = state.add(_item(&"weapon"))
	var stash_uid: int = state.add(_item(&"boots"))
	state.equip(equipped_uid, &"weapon")
	var stash: Array[Item] = state.stash_items()
	assert_int(stash.size()).is_equal(1)
	assert_int(stash[0].uid).is_equal(stash_uid)


func test_equipped_item_of_empty_slot_is_null() -> void:
	assert_object(InventoryState.new().equipped_item(&"amulet")).is_null()


func test_slots_for_ring_are_both_ring_slots() -> void:
	assert_array(InventoryState.slots_for_type(&"ring")).contains_exactly([&"ring_1", &"ring_2"])


func test_slots_for_regular_type_is_itself() -> void:
	for item_type: StringName in [&"weapon", &"offhand", &"helmet", &"chest", &"amulet"]:
		assert_array(InventoryState.slots_for_type(item_type)).contains_exactly([item_type])


func test_slots_for_unknown_type_is_empty() -> void:
	assert_array(InventoryState.slots_for_type(&"belt")).is_empty()


func test_slots_for_ring_slot_name_is_empty() -> void:
	# "ring_1" is a slot, not an item type (ItemBaseDef.ITEM_TYPES).
	assert_array(InventoryState.slots_for_type(&"ring_1")).is_empty()


func test_roundtrip_through_json() -> void:
	var state: InventoryState = InventoryState.new()
	var weapon: int = state.add(_item(&"weapon"))
	var ring: int = state.add(_item(&"ring"))
	state.add(_item(&"boots"))
	state.equip(weapon, &"weapon")
	state.equip(ring, &"ring_2")
	state.auto_equip = false
	var text: String = JSON.stringify(state.to_dict())
	var restored: InventoryState = InventoryState.from_dict(JSON.parse_string(text) as Dictionary)
	assert_int(restored.items.size()).is_equal(3)
	assert_int(restored.equipped[&"weapon"]).is_equal(weapon)
	assert_int(restored.equipped[&"ring_2"]).is_equal(ring)
	assert_bool(restored.equipped.has(&"ring_1")).is_false()
	assert_int(restored.next_uid).is_equal(4)
	assert_bool(restored.auto_equip).is_false()
	assert_str(String(restored.items[ring].item_type)).is_equal("ring")


func test_from_empty_dict_gives_defaults() -> void:
	var state: InventoryState = InventoryState.from_dict({})
	assert_bool(state.items.is_empty()).is_true()
	assert_bool(state.equipped.is_empty()).is_true()
	assert_int(state.next_uid).is_equal(1)
	assert_bool(state.auto_equip).is_false()


func test_from_dict_drops_equipped_missing_item() -> void:
	var data: Dictionary = {"items": [_item(&"weapon", 1).to_dict()], "equipped": {"weapon": 99}}
	var state: InventoryState = InventoryState.from_dict(data)
	assert_bool(state.equipped.is_empty()).is_true()
	assert_int(state.items.size()).is_equal(1)


func test_from_dict_drops_equipped_wrong_slot() -> void:
	var data: Dictionary = {"items": [_item(&"helmet", 1).to_dict()], "equipped": {"weapon": 1}}
	var state: InventoryState = InventoryState.from_dict(data)
	assert_bool(state.equipped.is_empty()).is_true()


func test_from_dict_drops_unknown_slot() -> void:
	var data: Dictionary = {"items": [_item(&"helmet", 1).to_dict()], "equipped": {"hat": 1}}
	assert_bool(InventoryState.from_dict(data).equipped.is_empty()).is_true()


func test_from_dict_recomputes_next_uid() -> void:
	var data: Dictionary = {
		"items": [_item(&"weapon", 5).to_dict(), _item(&"boots", 12).to_dict()], "next_uid": 2
	}
	var state: InventoryState = InventoryState.from_dict(data)
	assert_int(state.next_uid).is_equal(13)
	assert_int(state.add(_item(&"helmet"))).is_equal(13)


func test_from_dict_keeps_larger_saved_next_uid() -> void:
	var data: Dictionary = {"items": [_item(&"weapon", 5).to_dict()], "next_uid": 40}
	assert_int(InventoryState.from_dict(data).next_uid).is_equal(40)


func test_from_dict_skips_items_without_uid_and_non_dicts() -> void:
	var data: Dictionary = {"items": [_item(&"weapon", 0).to_dict(), "junk", 3]}
	assert_bool(InventoryState.from_dict(data).items.is_empty()).is_true()
