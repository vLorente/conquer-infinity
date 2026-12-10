extends GdUnitTestSuite
## Compulsive Hammer's Edge: boss clicks stack more damage for 3 s (GDD Loot §8.7).

const BIG_BOSS: Dictionary = {&"area_boss_life_mult": 1e9}


func _clicks(session: GameSession, count: int) -> Array[float]:
	var dealt: Array[float] = []
	for _i: int in count:
		var life: BigNumber = session.run.enemy_life.copy()
		session.combat.click()
		dealt.append(life.sub(session.run.enemy_life).to_float())
	return dealt


func test_each_boss_click_adds_two_percent() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS))
	UniqueKit.equip(session, &"compulsive_hammer_edge")
	var dealt: Array[float] = _clicks(session, 11)
	assert_int(session.combat.attack_state().hammer_stacks).is_equal(11)
	assert_float(dealt[10] / dealt[0]).is_equal_approx(1.2, 1e-6)


func test_stacks_expire_after_three_seconds() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS))
	UniqueKit.equip(session, &"compulsive_hammer_edge")
	_clicks(session, 5)
	session.combat.tick(2.9)
	assert_int(session.combat.attack_state().hammer_stacks).is_equal(5)
	session.combat.tick(0.2)
	assert_int(session.combat.attack_state().hammer_stacks).is_equal(0)


func test_stacks_are_capped() -> void:
	var overrides: Dictionary = UniqueKit.PLAIN.merged(BIG_BOSS).merged(
		{&"unique_hammer_max_stacks": 3}
	)
	var session: GameSession = UniqueKit.boss_session(overrides)
	UniqueKit.equip(session, &"compulsive_hammer_edge")
	_clicks(session, 6)
	assert_int(session.combat.attack_state().hammer_stacks).is_equal(3)


func test_wave_clicks_add_no_stacks() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN.merged(UniqueKit.ENDLESS))
	UniqueKit.equip(session, &"compulsive_hammer_edge")
	_clicks(session, 5)
	assert_int(session.combat.attack_state().hammer_stacks).is_equal(0)


func test_aggregate_jump_clears_the_stacks() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS))
	UniqueKit.equip(session, &"compulsive_hammer_edge")
	_clicks(session, 5)
	session.combat.change_zone(49)
	session.combat.advance_aggregate(60.0)
	assert_int(session.combat.attack_state().hammer_stacks).is_equal(0)
