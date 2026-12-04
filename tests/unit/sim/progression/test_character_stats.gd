extends GdUnitTestSuite
## Tests for CharacterStats (src/sim/progression/character_stats.gd).

var _params: BalanceParams
var _curve: ZoneCurve
var _tree: PassiveTree
var _stats: CharacterStats
var _state: RunState


func before_test() -> void:
	_params = SimFixtures.params()
	_curve = ZoneCurve.new(_params)
	_tree = PassiveTree.new(_params, SimFixtures.nodes())
	_stats = CharacterStats.new(_params, _curve, _tree)
	_state = SimFixtures.active_run()


func test_weapon_level_trails_zone_and_never_drops_below_one() -> void:
	var lag: int = _params.get_int(&"placeholder_gear_lag_zones")
	assert_int(_stats.placeholder_weapon_level(_state)).is_equal(1)
	_state.zone = 20
	assert_int(_stats.placeholder_weapon_level(_state)).is_equal(20 - lag)


func test_no_passive_dps_before_first_rank() -> void:
	var fresh: RunState = RunState.new()
	assert_bool(_stats.has_auto_attack(fresh)).is_false()
	assert_bool(_stats.passive_dps(fresh).is_zero()).is_true()
	assert_bool(_stats.click_damage(fresh).is_zero()).is_false()


func test_dps_is_weapon_times_rage_frenzy_and_tree() -> void:
	var expected: float = (
		_params.get_value(&"weapon_damage_base")
		* _params.get_value(&"rage_frenzy_mult")
		* (1.0 + _tree.stat_total(_state, &"attack_speed_pct"))
	)
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(expected, 1e-9)


func test_damage_and_speed_multiply() -> void:
	var base: float = _stats.passive_dps(_state).to_float() / 1.04
	_state.ranks[&"warrior_brute_force"] = 5
	_state.ranks[&"warrior_battle_rhythm"] = 5
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(base * 1.2 * 1.2, 1e-9)


func test_click_is_a_weapon_hit() -> void:
	var expected: float = _params.get_value(&"weapon_damage_base")
	assert_float(_stats.click_damage(_state).to_float()).is_equal_approx(expected, 1e-9)


func test_click_pct_scales_click_only() -> void:
	var click: float = _stats.click_damage(_state).to_float()
	var dps: float = _stats.passive_dps(_state).to_float()
	_state.ranks[&"warrior_heavy_hands"] = 10
	assert_float(_stats.click_damage(_state).to_float()).is_equal_approx(click * 2.0, 1e-9)
	assert_float(_stats.passive_dps(_state).to_float()).is_equal_approx(dps, 1e-9)
