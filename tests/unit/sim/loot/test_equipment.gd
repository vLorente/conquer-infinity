extends GdUnitTestSuite
## Tests for Equipment (src/sim/loot/equipment.gd).

var _session: GameSession
var _inventory: InventoryState


func before_test() -> void:
	_session = SimFixtures.session()
	_inventory = _session.account.inventory


func _add(item_type: StringName, base_id: StringName, ilvl: int, damage_pct: float = 0.0) -> int:
	var item: Item = Item.new()
	item.item_type = item_type
	item.base_id = base_id
	item.ilvl = ilvl
	if damage_pct > 0.0:
		item.rarity = Item.Rarity.MAGIC
		item.affixes.append(
			{
				"id": "increased_physical",
				"kind": "prefix",
				"stat": "damage_pct",
				"tier": 8,
				"value": damage_pct
			}
		)
	return _inventory.add(item)


func test_higher_item_level_weapon_is_an_upgrade() -> void:
	var uid: int = _add(&"weapon", &"warrior_sword", 20)
	assert_float(_session.equipment.score_delta(_session.run, uid, &"weapon")).is_greater(0.0)
	assert_bool(_session.equipment.try_upgrade(_session.run, uid)).is_true()
	assert_int(_inventory.equipped[&"weapon"]).is_equal(uid)


func test_lower_item_level_weapon_is_not_an_upgrade() -> void:
	SimFixtures.set_gear_level(_session, 20)
	var old_uid: int = _inventory.equipped[&"weapon"]
	var uid: int = _add(&"weapon", &"warrior_sword", 1)
	assert_bool(_session.equipment.try_upgrade(_session.run, uid)).is_false()
	assert_int(_inventory.equipped[&"weapon"]).is_equal(old_uid)


func test_identical_item_is_not_an_upgrade() -> void:
	var current: Item = _inventory.equipped_item(&"helmet")
	var uid: int = _add(&"helmet", current.base_id, current.ilvl)
	assert_bool(_session.equipment.try_upgrade(_session.run, uid)).is_false()
	assert_bool(_inventory.is_equipped(uid)).is_false()


func test_already_equipped_item_is_not_upgraded() -> void:
	var uid: int = _inventory.equipped[&"weapon"]
	var revision: int = _inventory.revision
	assert_bool(_session.equipment.try_upgrade(_session.run, uid)).is_false()
	assert_int(_inventory.revision).is_equal(revision)


func test_unknown_uid_is_not_upgraded() -> void:
	assert_bool(_session.equipment.try_upgrade(_session.run, 999)).is_false()


func test_score_delta_leaves_equipment_unchanged() -> void:
	var before: Dictionary = _inventory.equipped.duplicate()
	var uid: int = _add(&"weapon", &"warrior_sword", 30)
	_session.equipment.score_delta(_session.run, uid, &"weapon")
	assert_dict(_inventory.equipped).is_equal(before)
	assert_bool(_inventory.is_equipped(uid)).is_false()


func test_score_delta_on_empty_slot_leaves_equipment_unchanged() -> void:
	var uid: int = _add(&"amulet", &"bone_amulet", 5, 0.1)
	_session.equipment.score_delta(_session.run, uid, &"amulet")
	assert_bool(_inventory.equipped.has(&"amulet")).is_false()


func test_score_after_score_delta_on_empty_slot_is_unchanged() -> void:
	var before: float = _session.equipment.score(_session.run)
	var uid: int = _add(&"amulet", &"bone_amulet", 5, 0.5)
	assert_float(_session.equipment.score_delta(_session.run, uid, &"amulet")).is_greater(0.0)
	# The item is not equipped any more, so the score must be back to its old value.
	assert_float(_session.equipment.score(_session.run)).is_equal_approx(before, 1e-9)


func test_score_delta_wrong_slot_is_zero() -> void:
	var uid: int = _add(&"weapon", &"warrior_sword", 30)
	assert_float(_session.equipment.score_delta(_session.run, uid, &"helmet")).is_equal(0.0)


func test_try_upgrade_fills_first_empty_ring_slot() -> void:
	var uid: int = _add(&"ring", &"iron_ring", 5, 0.1)
	assert_bool(_session.equipment.try_upgrade(_session.run, uid)).is_true()
	assert_int(_inventory.equipped[&"ring_1"]).is_equal(uid)
	assert_bool(_inventory.equipped.has(&"ring_2")).is_false()


func test_try_upgrade_uses_empty_ring_slot_over_replacing() -> void:
	var good: int = _add(&"ring", &"iron_ring", 5, 0.5)
	_inventory.equip(good, &"ring_1")
	var weaker: int = _add(&"ring", &"iron_ring", 5, 0.1)
	assert_bool(_session.equipment.try_upgrade(_session.run, weaker)).is_true()
	assert_int(_inventory.equipped[&"ring_1"]).is_equal(good)
	assert_int(_inventory.equipped[&"ring_2"]).is_equal(weaker)


func test_try_upgrade_replaces_worst_ring() -> void:
	var weak: int = _add(&"ring", &"iron_ring", 5, 0.05)
	var good: int = _add(&"ring", &"iron_ring", 5, 0.5)
	_inventory.equip(good, &"ring_1")
	_inventory.equip(weak, &"ring_2")
	var better: int = _add(&"ring", &"iron_ring", 5, 0.3)
	assert_bool(_session.equipment.try_upgrade(_session.run, better)).is_true()
	assert_int(_inventory.equipped[&"ring_1"]).is_equal(good)
	assert_int(_inventory.equipped[&"ring_2"]).is_equal(better)
	assert_bool(_inventory.is_equipped(weak)).is_false()


func test_common_ring_without_stats_is_not_an_upgrade() -> void:
	var uid: int = _add(&"ring", &"iron_ring", 50)
	assert_bool(_session.equipment.try_upgrade(_session.run, uid)).is_false()
	assert_bool(_inventory.equipped.has(&"ring_1")).is_false()
	assert_bool(_inventory.equipped.has(&"ring_2")).is_false()


func test_manual_equip_ignores_score() -> void:
	SimFixtures.set_gear_level(_session, 20)
	var uid: int = _add(&"weapon", &"warrior_sword", 1)
	assert_bool(_session.equipment.equip(uid, &"weapon")).is_true()
	assert_int(_inventory.equipped[&"weapon"]).is_equal(uid)


func test_score_delta_of_an_equipped_item_is_zero_and_changes_nothing() -> void:
	var session: GameSession = SimFixtures.session()
	var inventory: InventoryState = session.account.inventory
	var weapon_uid: int = inventory.equipped[&"weapon"]
	var before: Dictionary = inventory.equipped.duplicate()
	assert_float(session.equipment.score_delta(session.run, weapon_uid, &"weapon")).is_equal(0.0)
	assert_dict(inventory.equipped).is_equal(before)
