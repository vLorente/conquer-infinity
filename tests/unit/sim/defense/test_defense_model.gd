extends GdUnitTestSuite
## Tests for DefenseModel (src/sim/defense/defense_model.gd) and defensive stats.

var _params: BalanceParams
var _session: GameSession
var _run: RunState


func before_test() -> void:
	_params = SimFixtures.params()
	_session = SimFixtures.session()
	_run = _session.run


func test_armor_reduction_formula() -> void:
	var armor: float = _session.stats.armor(_run).to_float()
	var hit: BigNumber = BigNumber.from_float(armor)
	var factor: float = _params.get_value(&"armor_hit_factor")
	assert_float(_session.defense.armor_reduction(_run, hit)).is_equal_approx(
		1.0 / (1.0 + factor), 1e-9
	)


func test_armor_is_better_against_small_hits() -> void:
	var small: float = _session.defense.armor_reduction(_run, BigNumber.from_float(1.0))
	var big: float = _session.defense.armor_reduction(_run, BigNumber.from_float(1e6))
	assert_float(small).is_greater(big)
	assert_float(small).is_less_equal(_params.get_value(&"armor_max_reduction"))


func test_blocked_boss_hit_is_reduced() -> void:
	_run.zone = 50
	var normal: float = _session.defense.boss_hit_fraction(_run, false)
	var blocked: float = _session.defense.boss_hit_fraction(_run, true)
	var reduction: float = _params.get_value(&"block_reduction")
	assert_float(blocked).is_equal_approx(normal * (1.0 - reduction), 1e-9)


func test_boss_hit_concentrates_zone_dps() -> void:
	var dps: float = _session.curve.enemy_dps(50).to_float()
	var interval: float = _params.get_value(&"boss_attack_interval_sec")
	assert_float(_session.curve.boss_hit(50).to_float()).is_equal_approx(dps * interval, 1e-6)


func test_placeholder_defenses_trail_the_zone() -> void:
	_run.zone = 20
	var lag: int = _params.get_int(&"placeholder_defense_lag_zones")
	assert_int(_session.stats.placeholder_defense_level(_run)).is_equal(20 - lag)
	var expected: BigNumber = _session.curve.defense_life(20 - lag)
	assert_bool(_session.stats.max_life(_run).is_equal_approx(expected)).is_true()


func test_block_chance_is_capped() -> void:
	var session: GameSession = SimFixtures.session(
		{&"block_chance": 0.75, &"block_max_chance": 0.5}
	)
	assert_float(session.stats.block_chance(session.run)).is_equal(0.5)


func test_hit_chance_has_a_floor() -> void:
	assert_float(_session.stats.hit_chance(_run, 1e12)).is_equal_approx(
		_params.get_value(&"min_hit_chance"), 1e-9
	)
	assert_float(_session.stats.hit_chance(_run, 0.0)).is_equal(1.0)


func test_regeneration_outheals_early_waves() -> void:
	assert_float(_session.defense.wave_net_loss_fraction(_run)).is_less(0.0)
