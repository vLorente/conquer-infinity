extends GdUnitTestSuite
## Frenzied Click Gauntlets: 10 boss clicks within 2 s explode for 300 % of the passive
## DPS (GDD Loot §8.7).

const BIG_BOSS: Dictionary = {&"area_boss_life_mult": 1e9}


func _click_events(session: GameSession) -> Array[float]:
	var events: Array[float] = []
	session.combat.damage_dealt.connect(
		func(damage: BigNumber, _c: bool, click: bool) -> void: _note(damage, click, events)
	)
	return events


func _note(damage: BigNumber, from_click: bool, events: Array[float]) -> void:
	if from_click:
		events.append(damage.to_float())


func test_ten_quick_boss_clicks_explode() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS))
	UniqueKit.equip(session, &"frenzied_click_gauntlets")
	var events: Array[float] = _click_events(session)
	for _i: int in 10:
		session.combat.click()
	assert_int(events.size()).is_equal(11)
	var explosion: float = session.stats.passive_dps(session.run).to_float() * 3.0
	assert_float(events[-1]).is_equal_approx(explosion, explosion * 1e-6)


func test_slow_clicks_do_not_explode() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS))
	UniqueKit.equip(session, &"frenzied_click_gauntlets")
	var events: Array[float] = _click_events(session)
	for _i: int in 9:
		session.combat.click()
	session.combat.tick(2.1)
	for _i: int in 9:
		session.combat.click()
	assert_int(events.size()).is_equal(18)


func test_wave_clicks_do_not_count() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN.merged(UniqueKit.ENDLESS))
	UniqueKit.equip(session, &"frenzied_click_gauntlets")
	var events: Array[float] = _click_events(session)
	for _i: int in 12:
		session.combat.click()
	assert_int(events.size()).is_equal(12)


func test_explosion_never_passes_the_barrier() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS), false)
	UniqueKit.equip(session, &"frenzied_click_gauntlets")
	UniqueKit.equip(session, &"compulsive_hammer_edge")
	for _i: int in 9:
		session.combat.click()
	var threshold: BigNumber = session.run.enemy_max_life.mul_scalar(0.5)
	var click: BigNumber = session.stats.click_damage(session.run)
	# The 10th click crosses the threshold and would set off the explosion.
	session.run.enemy_life = threshold.add(click.mul_scalar(0.5))
	session.combat.click()
	assert_bool(session.combat.boss().is_barrier_up()).is_true()
	assert_bool(session.run.enemy_life.is_equal_approx(threshold)).is_true()
	# Clicks on the barrier still add Hammer stacks.
	var stacks: int = session.combat.attack_state().hammer_stacks
	session.combat.click()
	assert_int(session.combat.attack_state().hammer_stacks).is_equal(stacks + 1)
