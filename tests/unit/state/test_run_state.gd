extends GdUnitTestSuite
## Tests for RunState (src/state/run_state.gd).


func test_roundtrip_keeps_every_field() -> void:
	var state: RunState = RunState.new()
	state.zone = 37
	state.kills_in_zone = 4
	state.enemy_life = BigNumber.from_parts(3.5, 120)
	state.enemy_max_life = BigNumber.from_parts(7.0, 120)
	state.enemy_alive_sec = 0.4
	state.life_fraction = 0.35
	state.gold = BigNumber.from_parts(1.25, 400)
	state.xp = BigNumber.from_parts(9.99, 15)
	state.ranks = {&"warrior_brute_force": 10, &"warrior_might_mastery": 3}
	state.total_ranks = 13
	state.auto_advance = false
	state.highest_zone = 40
	state.elapsed_sec = 1234.5
	var json: String = JSON.stringify(state.to_dict(), "", true, true)
	var restored: RunState = RunState.from_dict(JSON.parse_string(json))
	assert_int(restored.zone).is_equal(37)
	assert_int(restored.kills_in_zone).is_equal(4)
	assert_bool(restored.enemy_life.is_equal_approx(state.enemy_life)).is_true()
	assert_bool(restored.enemy_max_life.is_equal_approx(state.enemy_max_life)).is_true()
	assert_float(restored.enemy_alive_sec).is_equal_approx(0.4, 1e-9)
	assert_float(restored.life_fraction).is_equal_approx(0.35, 1e-9)
	assert_bool(restored.gold.is_equal_approx(state.gold)).is_true()
	assert_bool(restored.xp.is_equal_approx(state.xp)).is_true()
	assert_int(restored.rank_of(&"warrior_brute_force")).is_equal(10)
	assert_int(restored.rank_of(&"warrior_might_mastery")).is_equal(3)
	assert_int(restored.level()).is_equal(13)
	assert_bool(restored.auto_advance).is_false()
	assert_int(restored.highest_zone).is_equal(40)
	assert_float(restored.elapsed_sec).is_equal_approx(1234.5, 1e-9)


func test_empty_dict_gives_new_run() -> void:
	var state: RunState = RunState.from_dict({})
	assert_int(state.zone).is_equal(1)
	assert_int(state.highest_zone).is_equal(1)
	assert_bool(state.auto_advance).is_true()
	assert_bool(state.xp.is_zero()).is_true()
	assert_int(state.rank_of(&"anything")).is_equal(0)


func test_invalid_zone_is_clamped() -> void:
	var state: RunState = RunState.from_dict({"zone": -3, "highest_zone": 0})
	assert_int(state.zone).is_equal(1)
	assert_int(state.highest_zone).is_equal(1)


func test_invalid_life_is_reset_to_full() -> void:
	assert_float(RunState.from_dict({"life_fraction": 0.0}).life_fraction).is_equal(1.0)
	assert_float(RunState.from_dict({"life_fraction": 3.0}).life_fraction).is_equal(1.0)
