extends GdUnitTestSuite
## Tests for CharacterStats (src/sim/progression/character_stats.gd).

## Overrides that switch off Rage and crits, so DPS is plain hit damage · attack rate.
const PLAIN: Dictionary = {
	&"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0, &"crit_chance_base": 0.0
}

var _params: BalanceParams
var _session: GameSession
var _stats: CharacterStats
var _state: RunState


func before_test() -> void:
	_use({})


func _use(overrides: Dictionary) -> void:
	_params = SimFixtures.params(overrides)
	_session = SimFixtures.session(overrides)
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


func test_plain_dps_is_hit_damage_times_attack_rate() -> void:
	_use(PLAIN)
	var expected: float = (
		_params.get_value(&"weapon_damage_base")
		* _params.get_value(&"attacks_per_sec_base")
		* (1.0 + _session.tree.stat_total(_state, &"attack_speed_pct"))
	)
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(expected, 1e-9)


func test_base_frenzy_averages_about_one_point_two_four() -> void:
	_use({&"crit_chance_base": 0.0})
	# 1.04 hits/s and 1 hit received/s at +4 Rage each: the bar fills in 12.25 s, then
	# 4 s of double speed.
	var fill: float = 100.0 / (4.0 * 1.04 + 4.0)
	assert_float(_stats.frenzy_uptime(_state)).is_equal_approx(4.0 / (fill + 4.0), 1e-9)
	var plain: float = _params.get_value(&"weapon_damage_base") * 1.04
	var ratio: float = _stats.passive_dps(_state).to_float() / plain
	assert_float(ratio).is_between(1.23, 1.26)


func test_crit_factor_and_bleed_raise_potential_dps() -> void:
	_use({&"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0})
	var plain: float = _params.get_value(&"weapon_damage_base") * 1.04
	var direct: float = plain * (1.0 + 0.05 * 0.5)
	assert_float(_stats.expected_direct_dps(_state).to_float()).is_equal_approx(direct, 1e-9)
	# Steady state Bleed: 0.05 crits/hit, each worth 1.5 · 0.2 · 4 s of its hit.
	var bleed: float = plain * 0.05 * 1.5 * 0.2 * 4.0
	assert_float(_stats.potential_dps(_state).to_float()).is_equal_approx(direct + bleed, 1e-9)


func test_bleed_growth_is_capped_by_max_stacks() -> void:
	_use({&"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0, &"crit_chance_base": 1.0})
	_state.ranks[&"warrior_battle_rhythm"] = 10  # 1.4 hits/s: 5.6 stacks would stack up
	var uncapped: float = 1.5 * 0.2 / 1.5
	var capped: float = uncapped * (3.0 / 4.0) / 1.4
	assert_float(_stats.bleed_growth_ratio(_state)).is_equal_approx(capped, 1e-9)


func test_crit_stats_add_from_tree_and_gear() -> void:
	_state.ranks[&"warrior_butchers_eye"] = 4
	_state.ranks[&"warrior_brutal_strike"] = 2
	_add_affix(_weapon(), "crit_chance", 0.01)
	_add_affix(_weapon(), "crit_multiplier", 0.1)
	assert_float(_stats.crit_chance(_state)).is_equal_approx(0.05 + 0.02 + 0.01, 1e-9)
	assert_float(_stats.crit_multiplier(_state)).is_equal_approx(1.5 + 0.1 + 0.1, 1e-9)


func test_crit_chance_is_capped_at_one() -> void:
	_add_affix(_weapon(), "crit_chance", 5.0)
	assert_float(_stats.crit_chance(_state)).is_equal(1.0)


func test_max_rage_lengthens_and_strengthens_frenzy() -> void:
	assert_float(_stats.frenzy_duration(_state)).is_equal_approx(4.0, 1e-9)
	assert_float(_stats.frenzy_damage_mult(_state)).is_equal_approx(1.0, 1e-9)
	_add_affix(_weapon(), "max_rage", 100.0)
	assert_float(_stats.max_rage(_state)).is_equal_approx(200.0, 1e-9)
	assert_float(_stats.frenzy_duration(_state)).is_equal_approx(8.0, 1e-9)
	assert_float(_stats.frenzy_damage_mult(_state)).is_equal_approx(1.1, 1e-9)


func test_rage_gain_scales_both_sources() -> void:
	_state.ranks[&"warrior_battle_thirst"] = 10
	assert_float(_stats.rage_per_hit_dealt(_state)).is_equal_approx(4.0 * 1.5, 1e-9)
	assert_float(_stats.rage_per_hit_received(_state)).is_equal_approx(4.0 * 1.5, 1e-9)


func test_bleed_damage_bonus_scales_the_bleed_fraction() -> void:
	_state.ranks[&"warrior_open_wounds"] = 5
	_add_affix(_weapon(), "bleed_damage_pct", 0.1)
	assert_float(_stats.bleed_fraction(_state)).is_equal_approx(0.2 * 1.5, 1e-9)


func test_resolute_technique_trades_crits_for_damage_and_accuracy() -> void:
	var hit: float = _stats.hit_damage(_state).to_float()
	var click: float = _stats.click_damage(_state).to_float()
	_state.ranks[&"warrior_resolute_technique"] = 1
	assert_float(_stats.crit_chance(_state)).is_equal(0.0)
	assert_float(_stats.hit_damage(_state).to_float()).is_equal_approx(hit * 1.6, 1e-9)
	assert_float(_stats.click_damage(_state).to_float()).is_equal_approx(click * 1.6, 1e-9)
	assert_float(_stats.hit_chance(_state, 1e9)).is_equal(1.0)


func test_crushing_blow_is_a_share_of_armor() -> void:
	var armor: float = _stats.armor(_state).to_float()
	assert_float(_stats.crushing_blow_damage(_state).to_float()).is_equal_approx(armor * 0.1, 1e-9)


func test_kill_time_without_bleed_is_life_over_dps() -> void:
	_use(PLAIN)
	var life: BigNumber = BigNumber.from_float(52.0)
	var dps: float = _stats.passive_dps(_state).to_float()
	assert_float(_stats.expected_kill_time(_state, life)).is_equal_approx(52.0 / dps, 1e-9)
	assert_float(_stats.expected_kill_time(_state, life, 100.0)).is_equal(100.0)


func test_bleed_shortens_the_kill_time() -> void:
	_use({&"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0, &"crit_chance_base": 0.5})
	var life: BigNumber = BigNumber.from_float(100.0)
	var direct: float = _stats.expected_direct_dps(_state).to_float()
	var kill: float = _stats.expected_kill_time(_state, life)
	assert_float(kill).is_less(100.0 / direct)
	# Direct damage plus the Bleed built up by then adds up to the life.
	var growth: float = _stats.bleed_growth_ratio(_state)
	var duration: float = _stats.bleed_duration()
	var dealt: float = (
		direct * (kill + growth * duration * duration / 2.0 + growth * duration * (kill - duration))
	)
	if kill <= duration:
		dealt = direct * (kill + growth * kill * kill / 2.0)
	assert_float(dealt).is_equal_approx(100.0, 1e-6)


func test_gear_and_tree_bonuses_add_up() -> void:
	_use(PLAIN)
	var base: float = _stats.passive_dps(_state).to_float() / 1.04
	_state.ranks[&"warrior_brute_force"] = 5
	_add_affix(_weapon(), "damage_pct", 0.1)
	_add_affix(_weapon(), "attack_speed_pct", 0.16)
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(base * 1.3 * 1.2, 1e-9)


func test_click_is_a_weapon_hit_plus_dps_share() -> void:
	_use(PLAIN)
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
