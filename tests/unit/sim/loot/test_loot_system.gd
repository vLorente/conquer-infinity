extends GdUnitTestSuite
## Tests for LootSystem (src/sim/loot/loot_system.gd).

const STARTER_COUNT: int = 6
const BOSS_ZONE: int = 50
const MINIBOSS_ZONE: int = 10
## Every enemy drops and no drop is Unique, so a Unique-only filter rejects them all.
const NO_UNIQUES: Dictionary = {&"drop_chance_normal": 1.0, &"rarity_weight_unique": 0.0}

var _session: GameSession
var _loot: LootSystem
var _inventory: InventoryState
var _received: Array[bool] = []


func _setup(overrides: Dictionary = {}) -> void:
	_session = SimFixtures.session(overrides)
	_loot = _session.loot
	_inventory = _session.account.inventory
	_received.clear()
	_loot.item_received.connect(func(_item: Item, kept: bool) -> void: _received.append(kept))


func _last_index() -> int:
	return _session.curve.enemies_per_zone() - 1


func _stash_item(item_type: StringName) -> int:
	var item: Item = Item.new()
	item.item_type = item_type
	item.base_id = &"iron_ring"
	item.ilvl = 10
	item.rarity = Item.Rarity.MAGIC
	return _inventory.add(item)


func test_drop_chance_comes_from_params() -> void:
	_setup({&"drop_chance_normal": 0.02})
	assert_float(_loot.drop_chance()).is_equal_approx(0.02, 1e-9)


func test_miniboss_drop_chance_is_multiplied() -> void:
	_setup({&"drop_chance_normal": 0.01, &"miniboss_drop_mult": 6.0, &"miniboss_drop_cap": 0.5})
	assert_float(_loot.miniboss_drop_chance()).is_equal_approx(0.06, 1e-9)


func test_miniboss_drop_chance_is_capped() -> void:
	_setup({&"drop_chance_normal": 0.2, &"miniboss_drop_mult": 6.0, &"miniboss_drop_cap": 0.5})
	assert_float(_loot.miniboss_drop_chance()).is_equal_approx(0.5, 1e-9)


func test_standard_enemy_drops_with_certain_chance() -> void:
	_setup({&"drop_chance_normal": 1.0})
	_loot.on_enemy_killed(3, 0)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 1)
	assert_array(_received).contains_exactly([true])


func test_standard_enemy_never_drops_with_zero_chance() -> void:
	_setup({&"drop_chance_normal": 0.0})
	for index: int in _session.curve.enemies_per_zone():
		_loot.on_enemy_killed(3, index)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
	assert_array(_received).is_empty()


func test_dropped_item_level_is_the_zone() -> void:
	_setup({&"drop_chance_normal": 1.0})
	_inventory.auto_equip = false
	_loot.on_enemy_killed(17, 0)
	assert_int(_inventory.stash_items()[0].ilvl).is_equal(17)


func test_miniboss_uses_miniboss_chance() -> void:
	_setup({&"drop_chance_normal": 0.2, &"miniboss_drop_mult": 5.0, &"miniboss_drop_cap": 1.0})
	_loot.on_enemy_killed(MINIBOSS_ZONE, _last_index())
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 1)


func test_miniboss_with_zero_cap_never_drops() -> void:
	_setup({&"drop_chance_normal": 1.0, &"miniboss_drop_cap": 0.0})
	_loot.on_enemy_killed(MINIBOSS_ZONE, _last_index())
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)


func test_boss_first_victory_gives_chest() -> void:
	_setup({&"drop_chance_normal": 0.0, &"boss_chest_items": 3})
	_loot.on_enemy_killed(BOSS_ZONE, _last_index())
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 3)
	assert_array(Array(_session.run.boss_chests_claimed)).contains_exactly([BOSS_ZONE])


func test_boss_chest_uses_default_item_count() -> void:
	_setup({&"drop_chance_normal": 0.0})
	var expected: int = SimFixtures.params().get_int(&"boss_chest_items")
	_loot.on_enemy_killed(BOSS_ZONE, _last_index())
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + expected)


func test_repeated_boss_without_farm_chance_gives_nothing() -> void:
	_setup({&"drop_chance_normal": 0.0})
	_loot.on_enemy_killed(BOSS_ZONE, _last_index())
	var after_first: int = _inventory.items.size()
	_loot.on_enemy_killed(BOSS_ZONE, _last_index())
	assert_int(_inventory.items.size()).is_equal(after_first)
	assert_int(_session.run.boss_chests_claimed.size()).is_equal(1)


func test_repeated_boss_uses_farm_chance() -> void:
	_setup({&"drop_chance_normal": 0.5, &"boss_farm_drop_mult": 2.0, &"boss_chest_items": 2})
	_session.run.boss_chests_claimed.append(BOSS_ZONE)
	_loot.on_enemy_killed(BOSS_ZONE, _last_index())
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 2)


func test_repeated_boss_farm_mult_zero_gives_nothing() -> void:
	_setup({&"drop_chance_normal": 1.0, &"boss_farm_drop_mult": 0.0})
	_session.run.boss_chests_claimed.append(BOSS_ZONE)
	_loot.on_enemy_killed(BOSS_ZONE, _last_index())
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)


func test_other_boss_zone_still_gives_its_chest() -> void:
	_setup({&"drop_chance_normal": 0.0, &"boss_chest_items": 1})
	_session.run.boss_chests_claimed.append(BOSS_ZONE)
	_loot.on_enemy_killed(BOSS_ZONE * 2, _last_index())
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 1)
	assert_array(Array(_session.run.boss_chests_claimed)).contains_exactly(
		[BOSS_ZONE, BOSS_ZONE * 2]
	)


func test_non_last_enemy_of_boss_zone_is_standard() -> void:
	_setup({&"drop_chance_normal": 0.0})
	_loot.on_enemy_killed(BOSS_ZONE, 0)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
	assert_int(_session.run.boss_chests_claimed.size()).is_equal(0)


func test_enemies_farmed_rolls_each_kill() -> void:
	_setup({&"drop_chance_normal": 1.0})
	_loot.on_enemies_farmed(5, 4, 0)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 4)


func test_enemies_farmed_rolls_minibosses() -> void:
	_setup({&"drop_chance_normal": 0.5, &"miniboss_drop_mult": 2.0, &"miniboss_drop_cap": 1.0})
	_loot.on_enemies_farmed(MINIBOSS_ZONE, 0, 3)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 3)


func test_enemies_farmed_zero_chance_gives_nothing() -> void:
	_setup({&"drop_chance_normal": 0.0})
	_loot.on_enemies_farmed(5, 1000, 100)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)


func test_enemies_farmed_zero_kills_gives_nothing() -> void:
	_setup({&"drop_chance_normal": 1.0})
	_loot.on_enemies_farmed(5, 0, 0)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)


func test_drops_are_deterministic_with_same_seed() -> void:
	_setup({&"drop_chance_normal": 0.3})
	_inventory.auto_equip = false
	_loot.on_enemies_farmed(20, 50, 0)
	var first: Dictionary = _inventory.to_dict()
	_setup({&"drop_chance_normal": 0.3})
	_inventory.auto_equip = false
	_loot.on_enemies_farmed(20, 50, 0)
	assert_dict(_inventory.to_dict()).is_equal(first)


func test_auto_equip_off_keeps_items_in_stash() -> void:
	_setup({&"drop_chance_normal": 1.0})
	_inventory.auto_equip = false
	var equipped_before: Dictionary = _inventory.equipped.duplicate()
	_loot.on_enemies_farmed(60, 10, 0)
	assert_dict(_inventory.equipped).is_equal(equipped_before)
	assert_int(_inventory.stash_items().size()).is_equal(10)


func test_auto_equip_on_equips_better_drop() -> void:
	_setup({&"drop_chance_normal": 1.0})
	_inventory.auto_equip = true
	var equipped: Array[Item] = []
	_loot.item_auto_equipped.connect(func(item: Item) -> void: equipped.append(item))
	# Starter gear is item level 1; zone 80 drops are clear upgrades.
	_loot.on_enemies_farmed(80, 20, 0)
	assert_array(equipped).is_not_empty()
	for item: Item in equipped:
		assert_int(item.ilvl).is_equal(80)


func test_gamble_deducts_cost_and_gives_item_at_highest_zone() -> void:
	_setup()
	_session.run.highest_zone = 20
	var cost: BigNumber = _session.curve.gamble_cost(20)
	assert_bool(_loot.gamble_cost().is_equal_approx(cost)).is_true()
	_session.run.gold = cost.mul_scalar(3.0)
	_inventory.auto_equip = false
	var item: Item = _loot.gamble(&"boots")
	assert_object(item).is_not_null()
	assert_int(item.ilvl).is_equal(20)
	assert_str(String(item.item_type)).is_equal("boots")
	assert_bool(_inventory.items.has(item.uid)).is_true()
	assert_bool(_session.run.gold.is_equal_approx(cost.mul_scalar(2.0))).is_true()


func test_gamble_ring_gives_ring() -> void:
	_setup()
	_session.run.gold = BigNumber.from_float(1e9)
	assert_str(String(_loot.gamble(&"ring").item_type)).is_equal("ring")


func test_gamble_without_enough_gold_returns_null() -> void:
	_setup()
	var cost: BigNumber = _loot.gamble_cost()
	_session.run.gold = cost.mul_scalar(0.99)
	assert_object(_loot.gamble(&"weapon")).is_null()
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
	assert_bool(_session.run.gold.is_equal_approx(cost.mul_scalar(0.99))).is_true()


func test_gamble_with_exact_gold_succeeds() -> void:
	_setup()
	_session.run.gold = _loot.gamble_cost()
	assert_object(_loot.gamble(&"weapon")).is_not_null()
	assert_bool(_session.run.gold.is_zero()).is_true()


func test_gamble_unknown_type_returns_null() -> void:
	_setup()
	_session.run.gold = BigNumber.from_float(1e9)
	assert_object(_loot.gamble(&"belt")).is_null()
	assert_float(_session.run.gold.to_float()).is_equal_approx(1e9, 1e-3)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)


func test_gamble_slot_name_returns_null() -> void:
	_setup()
	_session.run.gold = BigNumber.from_float(1e9)
	# "ring_1" is an equipment slot, not an item type: nothing is bought.
	assert_object(_loot.gamble(&"ring_1")).is_null()
	assert_float(_session.run.gold.to_float()).is_equal_approx(1e9, 1e-3)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)


func test_gamble_at_huge_zone_uses_big_numbers() -> void:
	_setup()
	_session.run.highest_zone = 3000
	var cost: BigNumber = _loot.gamble_cost()
	assert_float(cost.log10()).is_greater(100.0)
	_session.run.gold = cost.mul_scalar(1.5)
	assert_object(_loot.gamble(&"amulet")).is_not_null()
	assert_bool(_session.run.gold.is_equal_approx(cost.mul_scalar(0.5), 1e-6)).is_true()


func test_gamble_is_deterministic_with_same_seed() -> void:
	_setup()
	_session.run.gold = BigNumber.from_float(1e9)
	var first: Dictionary = _loot.gamble(&"weapon").to_dict()
	_setup()
	_session.run.gold = BigNumber.from_float(1e9)
	assert_dict(_loot.gamble(&"weapon").to_dict()).is_equal(first)


func test_dismantle_gives_materials_not_gold_and_removes_item() -> void:
	_setup()
	var uid: int = _stash_item(&"ring")
	assert_bool(_loot.dismantle(uid)).is_true()
	assert_bool(_inventory.items.has(uid)).is_false()
	assert_bool(_session.run.gold.is_zero()).is_true()
	assert_int(_session.account.material(&"forge_dust")).is_equal(
		SimFixtures.params().get_int(&"dismantle_dust_magic")
	)


func test_dismantle_refuses_equipped_item() -> void:
	_setup()
	var uid: int = _inventory.equipped[&"weapon"]
	assert_bool(_loot.dismantle(uid)).is_false()
	assert_bool(_inventory.items.has(uid)).is_true()
	assert_dict(_session.account.materials).is_empty()


func test_dismantle_unknown_item_fails() -> void:
	_setup()
	assert_bool(_loot.dismantle(999)).is_false()
	assert_dict(_session.account.materials).is_empty()


func test_full_stash_dismantles_new_item() -> void:
	_setup({&"drop_chance_normal": 1.0, &"stash_capacity": 2})
	_inventory.auto_equip = false
	_stash_item(&"ring")
	_stash_item(&"ring")
	_loot.on_enemy_killed(5, 0)
	assert_int(_inventory.stash_items().size()).is_equal(2)
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT + 2)
	assert_array(_received).contains_exactly([false])
	assert_dict(_session.account.materials).is_not_empty()


func test_stash_with_room_keeps_new_item() -> void:
	_setup({&"drop_chance_normal": 1.0, &"stash_capacity": 3})
	_inventory.auto_equip = false
	_stash_item(&"ring")
	_stash_item(&"ring")
	_loot.on_enemy_killed(5, 0)
	assert_int(_inventory.stash_items().size()).is_equal(3)
	assert_array(_received).contains_exactly([true])


func test_full_stash_gamble_dismantles_new_item_into_materials() -> void:
	_setup({&"stash_capacity": 0})
	_inventory.auto_equip = false
	_session.run.highest_zone = 10
	var cost: BigNumber = _loot.gamble_cost()
	_session.run.gold = cost.copy()
	var item: Item = _loot.gamble(&"helmet")
	assert_object(item).is_not_null()
	assert_bool(_inventory.items.has(item.uid)).is_false()
	assert_bool(_session.run.gold.is_zero()).is_true()
	var material: StringName = _session.generator.dismantle_material(item)
	assert_int(_session.account.material(material)).is_equal(
		_session.generator.dismantle_amount(item)
	)
	assert_array(_received).contains_exactly([false])


func test_full_stash_upgrade_dismantles_replaced_item() -> void:
	_setup({&"drop_chance_normal": 1.0, &"stash_capacity": 0})
	_inventory.auto_equip = true
	var old_weapon: int = _inventory.equipped[&"weapon"]
	_session.run.highest_zone = 60
	_session.run.gold = BigNumber.from_float(1e12)
	# A zone 60 weapon always beats the item level 1 starter weapon.
	var bought: Item = _loot.gamble(&"weapon")
	assert_bool(_inventory.is_equipped(bought.uid)).is_true()
	assert_bool(_inventory.items.has(old_weapon)).is_false()
	assert_array(_received).contains_exactly([true])
	assert_int(_inventory.stash_items().size()).is_equal(0)


func test_grant_starter_set_only_once() -> void:
	_setup()
	_loot.grant_starter_set_if_empty()
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
	assert_int(_inventory.equipped.size()).is_equal(STARTER_COUNT)


func test_grant_starter_set_skipped_when_account_has_items() -> void:
	_setup()
	_session.account.inventory = InventoryState.new()
	_inventory = _session.account.inventory
	_stash_item(&"ring")
	_loot.grant_starter_set_if_empty()
	assert_int(_inventory.items.size()).is_equal(1)


func test_grant_starter_set_equips_on_empty_account() -> void:
	_setup()
	_session.account.inventory = InventoryState.new()
	_inventory = _session.account.inventory
	_loot.grant_starter_set_if_empty()
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
	assert_int(_inventory.equipped.size()).is_equal(STARTER_COUNT)
	for slot: StringName in ItemGenerator.STARTER_TYPES:
		assert_object(_inventory.equipped_item(slot)).is_not_null()
	_loot.grant_starter_set_if_empty()
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
