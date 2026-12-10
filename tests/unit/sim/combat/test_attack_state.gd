extends GdUnitTestSuite
## Tests for AttackState (src/sim/combat/attack_state.gd).

var _attack: AttackState


func before_test() -> void:
	_attack = AttackState.new()


func test_rage_fills_into_frenzy_and_empties() -> void:
	assert_bool(_attack.gain_rage(60.0, 100.0, 4.0)).is_false()
	assert_float(_attack.rage).is_equal(60.0)
	assert_bool(_attack.gain_rage(40.0, 100.0, 4.0)).is_true()
	assert_bool(_attack.is_frenzied()).is_true()
	assert_float(_attack.rage).is_equal(0.0)
	assert_float(_attack.frenzy_left).is_equal(4.0)


func test_no_rage_is_gained_during_frenzy() -> void:
	_attack.gain_rage(100.0, 100.0, 4.0)
	assert_bool(_attack.gain_rage(50.0, 100.0, 4.0)).is_false()
	assert_float(_attack.rage).is_equal(0.0)


func test_frenzy_ends_after_its_duration() -> void:
	_attack.gain_rage(100.0, 100.0, 4.0)
	assert_bool(_attack.advance_frenzy(3.0)).is_false()
	assert_bool(_attack.advance_frenzy(1.0)).is_true()
	assert_bool(_attack.is_frenzied()).is_false()
	assert_bool(_attack.advance_frenzy(1.0)).is_false()


func test_displayed_rage_drains_during_frenzy() -> void:
	_attack.gain_rage(30.0, 100.0, 4.0)
	assert_float(_attack.displayed_rage(100.0)).is_equal(30.0)
	_attack.gain_rage(70.0, 100.0, 4.0)
	assert_float(_attack.displayed_rage(100.0)).is_equal(100.0)
	_attack.advance_frenzy(1.0)
	assert_float(_attack.displayed_rage(100.0)).is_equal_approx(75.0, 1e-9)


func test_bleed_stacks_add_up_and_expire() -> void:
	_attack.add_bleed(BigNumber.from_float(2.0), 4.0, 3)
	_attack.advance_bleeds(1.0)
	_attack.add_bleed(BigNumber.from_float(3.0), 4.0, 3)
	assert_float(_attack.bleed_total().to_float()).is_equal(5.0)
	assert_float(_attack.next_bleed_expiry()).is_equal_approx(3.0, 1e-9)
	_attack.advance_bleeds(3.0)
	assert_int(_attack.bleed_stacks()).is_equal(1)
	assert_float(_attack.bleed_total().to_float()).is_equal(3.0)


func test_full_bleed_replaces_the_oldest_stack() -> void:
	for dps: float in [1.0, 2.0, 3.0, 4.0]:
		_attack.add_bleed(BigNumber.from_float(dps), 4.0, 3)
	assert_int(_attack.bleed_stacks()).is_equal(3)
	assert_float(_attack.bleed_total().to_float()).is_equal(9.0)


func test_no_bleed_means_no_expiry() -> void:
	assert_float(_attack.next_bleed_expiry()).is_equal(INF)
	assert_bool(_attack.bleed_total().is_zero()).is_true()


func test_reset_clears_everything() -> void:
	_attack.gain_rage(100.0, 100.0, 4.0)
	_attack.add_bleed(BigNumber.from_float(2.0), 4.0, 3)
	_attack.attack_timer = 0.5
	_attack.reset()
	assert_bool(_attack.is_frenzied()).is_false()
	assert_int(_attack.bleed_stacks()).is_equal(0)
	assert_float(_attack.attack_timer).is_equal(0.0)


func test_hammer_stacks_cap_and_expire_together() -> void:
	var attack: AttackState = AttackState.new()
	for _i: int in 5:
		attack.add_hammer_stack(3, 3.0)
	assert_int(attack.hammer_stacks).is_equal(3)
	attack.advance_hammer(2.0)
	attack.add_hammer_stack(3, 3.0)
	assert_float(attack.hammer_left).is_equal(3.0)
	attack.advance_hammer(3.0)
	assert_int(attack.hammer_stacks).is_equal(0)


func test_record_click_needs_the_clicks_inside_the_window() -> void:
	var attack: AttackState = AttackState.new()
	assert_bool(attack.record_click(0.0, 2.0, 3)).is_false()
	assert_bool(attack.record_click(1.0, 2.0, 3)).is_false()
	# The first click falls out of the window.
	assert_bool(attack.record_click(2.5, 2.0, 3)).is_false()
	assert_bool(attack.record_click(2.6, 2.0, 3)).is_true()
	assert_int(attack.click_times.size()).is_equal(0)


func test_charge_ends_and_shockwave_only_ages_in_frenzy() -> void:
	var attack: AttackState = AttackState.new()
	attack.charge_left = 1.0
	attack.shockwave_timer = 1.0
	assert_bool(attack.advance_unique_timers(0.5)).is_false()
	assert_float(attack.shockwave_timer).is_equal(1.0)
	assert_bool(attack.advance_unique_timers(0.5)).is_true()
	attack.frenzy_left = 2.0
	attack.advance_unique_timers(0.25)
	assert_float(attack.shockwave_timer).is_equal(0.75)


func test_reset_clears_the_unique_state() -> void:
	var attack: AttackState = AttackState.new()
	attack.add_hammer_stack(10, 3.0)
	attack.charge_left = 2.0
	attack.record_click(0.0, 2.0, 10)
	attack.reset()
	assert_int(attack.hammer_stacks).is_equal(0)
	assert_float(attack.charge_left).is_equal(0.0)
	assert_int(attack.click_times.size()).is_equal(0)
