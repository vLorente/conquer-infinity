extends GdUnitTestSuite
## Tests for ZoneCurve (src/sim/combat/zone_curve.gd).

var _params: BalanceParams
var _curve: ZoneCurve


func before_test() -> void:
	_params = SimFixtures.params()
	_curve = ZoneCurve.new(_params)


func test_zone_one_life_is_base() -> void:
	assert_float(_curve.enemy_life(1).to_float()).is_equal_approx(
		_params.get_value(&"enemy_life_base"), 1e-9
	)


func test_life_grows_with_tier_one_rate() -> void:
	var ratio: float = _curve.enemy_life(11).div(_curve.enemy_life(10)).to_float()
	assert_float(ratio).is_equal_approx(_params.get_value(&"enemy_life_growth_t1"), 1e-9)


func test_life_switches_to_tier_two_rate_after_tier_end() -> void:
	var tier_end: int = _params.get_int(&"tier1_end_zone")
	var before: float = _curve.enemy_life(tier_end).div(_curve.enemy_life(tier_end - 1)).to_float()
	var after: float = _curve.enemy_life(tier_end + 1).div(_curve.enemy_life(tier_end)).to_float()
	assert_float(before).is_equal_approx(_params.get_value(&"enemy_life_growth_t1"), 1e-9)
	assert_float(after).is_equal_approx(_params.get_value(&"enemy_life_growth_t2"), 1e-9)


func test_life_is_finite_at_high_zones() -> void:
	var life: BigNumber = _curve.enemy_life(5000)
	assert_bool(life.gt(BigNumber.from_float(1e200))).is_true()
	assert_bool(is_finite(life.log10())).is_true()


func test_encounter_types() -> void:
	assert_int(_curve.zone_encounter(9)).is_equal(ZoneCurve.EncounterType.STANDARD)
	assert_int(_curve.zone_encounter(10)).is_equal(ZoneCurve.EncounterType.MINIBOSS)
	assert_int(_curve.zone_encounter(50)).is_equal(ZoneCurve.EncounterType.AREA_BOSS)
	assert_int(_curve.zone_encounter(100)).is_equal(ZoneCurve.EncounterType.AREA_BOSS)


func test_miniboss_is_last_enemy_of_tenth_zone() -> void:
	var count: int = _curve.enemies_per_zone()
	var mult: float = _params.get_value(&"miniboss_life_mult")
	var normal: BigNumber = _curve.enemy_life_at(10, 0, count)
	var miniboss: BigNumber = _curve.enemy_life_at(10, count - 1, count)
	assert_float(miniboss.div(normal).to_float()).is_equal_approx(mult, 1e-9)
	assert_float(_curve.reward_multiplier(10, count - 1, count)).is_equal_approx(mult, 1e-9)
	assert_float(_curve.reward_multiplier(11, count - 1, count)).is_equal(1.0)


func test_gold_is_life_over_divisor() -> void:
	var expected: float = _curve.enemy_life(7).to_float() / _params.get_value(&"gold_divisor")
	assert_float(_curve.enemy_gold(7).to_float()).is_equal_approx(expected, 1e-6)


func test_weapon_damage_uses_weapon_rates() -> void:
	assert_float(_curve.weapon_damage(1).to_float()).is_equal_approx(
		_params.get_value(&"weapon_damage_base"), 1e-9
	)
	var ratio: float = _curve.weapon_damage(3).div(_curve.weapon_damage(2)).to_float()
	assert_float(ratio).is_equal_approx(_params.get_value(&"weapon_growth_t1"), 1e-9)


func test_levels_below_one_clamp_to_one() -> void:
	assert_bool(_curve.enemy_life(0).is_equal_approx(_curve.enemy_life(1))).is_true()
	assert_bool(_curve.weapon_damage(-5).is_equal_approx(_curve.weapon_damage(1))).is_true()


func test_encounter_frequencies_come_from_data() -> void:
	var curve: ZoneCurve = ZoneCurve.new(
		SimFixtures.params({&"miniboss_every_zones": 5, &"area_boss_every_zones": 20})
	)
	assert_int(curve.zone_encounter(5)).is_equal(ZoneCurve.EncounterType.MINIBOSS)
	assert_int(curve.zone_encounter(20)).is_equal(ZoneCurve.EncounterType.AREA_BOSS)
	assert_int(curve.zone_encounter(50)).is_equal(ZoneCurve.EncounterType.MINIBOSS)
