extends GdUnitTestSuite
## Tests for BossFight (src/sim/combat/boss_fight.gd).


func test_start_sets_timer_and_barrier() -> void:
	var fight: BossFight = BossFight.start(30.0, 3.0, true)
	assert_float(fight.time_left).is_equal(30.0)
	assert_float(fight.attack_timer).is_equal(3.0)
	assert_int(fight.phase).is_equal(BossFight.Phase.PENDING)
	assert_bool(fight.is_barrier_up()).is_false()
	assert_int(BossFight.start(30.0, 3.0, false).phase).is_equal(BossFight.Phase.NONE)


func test_exposure_caps_and_renews() -> void:
	var fight: BossFight = BossFight.start(30.0, 3.0, false)
	for _i: int in 5:
		fight.add_exposure(3, 4.0)
	assert_int(fight.exposure_stacks).is_equal(3)
	fight.decay_exposure(3.0)
	fight.add_exposure(3, 4.0)
	fight.decay_exposure(3.5)
	assert_int(fight.exposure_stacks).is_equal(3)
	fight.decay_exposure(1.0)
	assert_int(fight.exposure_stacks).is_equal(0)
