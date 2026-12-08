extends GdUnitTestSuite
## Tests for CharacterStats (src/sim/progression/character_stats.gd).

var _params: BalanceParams
var _session: GameSession
var _stats: CharacterStats
var _state: RunState


func before_test() -> void:
	_params = SimFixtures.params()
	_session = SimFixtures.session()
	_stats = _session.stats
	_state = _session.run


func _weapon() -> Item:
	return _session.account.inventory.equipped_item(&"weapon")


func _add_affix(item: Item, stat: String, value: float) -> void:
	item.affixes.append({"id": "test", "kind": "prefix", "stat": stat, "tier": 10, "value": value})
	_session.account.inventory.touch()


func test_weapon_damage_follows_the_weapon_item_level() -> void:
	assert_float(_stats.weapon_damage(_state).to_float()).is_equal_approx(
		_params.get_value(&"weapon_damage_base"), 1e-9
	)
	_weapon().ilvl = 20
	_session.account.inventory.touch()
	(
		assert_bool(_stats.weapon_damage(_state).is_equal_approx(_session.curve.weapon_damage(20)))
		. is_true()
	)


func test_added_damage_scales_with_its_item_level() -> void:
	var helmet: Item = _session.account.inventory.equipped_item(&"helmet")
	helmet.ilvl = 10
	_session.account.inventory.touch()
	_add_affix(helmet, "added_damage", 0.5)
	var expected: float = (
		_session.curve.weapon_damage(1).to_float()
		+ 0.5 * _session.curve.weapon_damage(10).to_float()
	)
	assert_float(_stats.weapon_damage(_state).to_float()).is_equal_approx(expected, 1e-6)


func test_no_passive_dps_before_first_rank() -> void:
	var fresh: RunState = RunState.new()
	assert_bool(_stats.has_auto_attack(fresh)).is_false()
	assert_bool(_stats.passive_dps(fresh).is_zero()).is_true()
	assert_bool(_stats.click_damage(fresh).is_zero()).is_false()


func test_dps_is_weapon_times_rage_frenzy_and_tree() -> void:
	var expected: float = (
		_params.get_value(&"weapon_damage_base")
		* _params.get_value(&"rage_frenzy_mult")
		* (1.0 + _session.tree.stat_total(_state, &"attack_speed_pct"))
	)
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(expected, 1e-9)


func test_gear_and_tree_bonuses_add_up() -> void:
	var base: float = _stats.passive_dps(_state).to_float() / 1.04
	_state.ranks[&"warrior_brute_force"] = 5
	_add_affix(_weapon(), "damage_pct", 0.1)
	_add_affix(_weapon(), "attack_speed_pct", 0.16)
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(base * 1.3 * 1.2, 1e-9)


func test_click_is_a_weapon_hit_plus_dps_share() -> void:
	var hit: float = _params.get_value(&"weapon_damage_base")
	assert_float(_stats.click_damage(_state).to_float()).is_equal_approx(hit, 1e-9)
	_add_affix(_weapon(), "click_dps_pct", 0.5)
	var expected: float = hit + 0.5 * _stats.passive_dps(_state).to_float()
	assert_float(_stats.click_damage(_state).to_float()).is_equal_approx(expected, 1e-9)


func test_click_pct_scales_click_only() -> void:
	var click: float = _stats.click_damage(_state).to_float()
	var dps: float = _stats.passive_dps(_state).to_float()
	_state.ranks[&"warrior_heavy_hands"] = 10
	assert_float(_stats.click_damage(_state).to_float()).is_equal_approx(click * 2.0, 1e-9)
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(dps, 1e-9)


func test_defenses_come_from_the_starter_set() -> void:
	var life: float = _session.curve.defense_life(1).to_float()
	var armor: float = _session.curve.defense_armor(1).to_float()
	assert_float(_stats.max_life(_state).to_float()).is_equal_approx(life, 1e-6)
	assert_float(_stats.armor(_state).to_float()).is_equal_approx(armor, 1e-6)
	assert_float(_stats.block_chance(_state)).is_equal_approx(0.2, 1e-9)


func test_life_has_a_floor_without_defensive_items() -> void:
	_session.account.inventory.equipped.clear()
	_session.account.inventory.touch()
	assert_float(_stats.max_life(_state).to_float()).is_equal(1.0)
	assert_bool(_stats.weapon_damage(_state).is_zero()).is_true()
	assert_float(_stats.block_chance(_state)).is_equal(0.0)


func test_block_chance_is_capped_with_two_shields() -> void:
	var inventory: InventoryState = _session.account.inventory
	var shield: Item = Item.new()
	shield.item_type = &"offhand"
	shield.base_id = &"warrior_shield"
	var uid: int = inventory.add(shield)
	inventory.equip(uid, &"offhand")
	var session: GameSession = SimFixtures.session({&"block_max_chance": 0.15})
	assert_float(session.stats.block_chance(session.run)).is_equal(0.15)


func test_cache_refreshes_when_the_inventory_is_replaced() -> void:
	var before: float = _stats.max_life(_state).to_float()
	var fresh: InventoryState = InventoryState.new()
	_session.account.inventory = fresh
	assert_float(_stats.max_life(_state).to_float()).is_equal(1.0)
	assert_float(before).is_greater(1.0)


func test_cache_refreshes_after_equip_and_remove() -> void:
	var inventory: InventoryState = _session.account.inventory
	var helmet: Item = Item.new()
	helmet.item_type = &"helmet"
	helmet.base_id = &"iron_helmet"
	helmet.ilvl = 30
	var uid: int = inventory.add(helmet)
	var before: float = _stats.max_life(_state).to_float()
	inventory.equip(uid, &"helmet")
	assert_float(_stats.max_life(_state).to_float()).is_greater(before)
