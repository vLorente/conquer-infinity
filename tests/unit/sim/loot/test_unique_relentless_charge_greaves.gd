extends GdUnitTestSuite
## Relentless Charge Greaves: +100 % attack speed for 3 s after entering a zone
## (GDD Loot §8.7).


func _session() -> GameSession:
	var run: RunState = SimFixtures.active_run()
	run.zone = 5
	run.highest_zone = 5
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN.merged(UniqueKit.ENDLESS), run)
	session.combat.set_auto_advance(false)
	return session


func _hits(session: GameSession) -> Array[float]:
	var hits: Array[float] = []
	session.combat.damage_dealt.connect(
		func(damage: BigNumber, _c: bool, _k: bool) -> void: hits.append(damage.to_float())
	)
	return hits


func test_entering_a_zone_doubles_the_attack_speed_for_three_seconds() -> void:
	var session: GameSession = _session()
	UniqueKit.equip(session, &"relentless_charge_greaves")
	session.combat.change_zone(4)
	assert_float(session.combat.attack_state().charge_left).is_equal_approx(3.0, 1e-9)
	var hits: Array[float] = _hits(session)
	session.combat.tick(2.95)
	# First hit at once, then 2.08 per second.
	assert_int(hits.size()).is_equal(floori(2.95 * 2.08) + 1)
	var charged: int = hits.size()
	session.combat.tick(3.0)
	assert_int(hits.size() - charged).is_between(3, 4)
	assert_float(session.combat.attack_state().charge_left).is_equal(0.0)


func test_without_the_greaves_there_is_no_charge() -> void:
	var session: GameSession = _session()
	session.combat.change_zone(4)
	assert_float(session.combat.attack_state().charge_left).is_equal(0.0)


func test_with_the_titan_the_charge_doubles_damage() -> void:
	var session: GameSession = _session()
	UniqueKit.equip(session, &"relentless_charge_greaves")
	UniqueKit.equip(session, &"titan_skullbreaker")
	session.combat.change_zone(4)
	var hits: Array[float] = _hits(session)
	session.combat.tick(2.95)
	assert_int(hits.size()).is_equal(3)
	var hit: float = session.stats.hit_damage(session.run).to_float()
	assert_float(hits[0]).is_equal_approx(hit * 2.0, hit * 1e-6)


func test_zero_duration_charge_leaves_the_swing_alone() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 5
	run.highest_zone = 5
	var overrides: Dictionary = UniqueKit.PLAIN.merged(UniqueKit.ENDLESS).merged(
		{&"unique_charge_duration_sec": 0.0}
	)
	var session: GameSession = SimFixtures.session(overrides, run)
	UniqueKit.equip(session, &"relentless_charge_greaves")
	session.combat.attack_state().attack_timer = 0.5
	session.combat.change_zone(4)
	assert_float(session.combat.attack_state().attack_timer).is_equal(0.5)
	assert_float(session.combat.attack_state().charge_left).is_equal(0.0)


func test_challenging_the_boss_starts_the_charge() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 49
	run.highest_zone = 50
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN, run)
	UniqueKit.equip(session, &"relentless_charge_greaves")
	assert_bool(session.combat.challenge_boss()).is_true()
	assert_float(session.combat.attack_state().charge_left).is_equal_approx(3.0, 1e-9)
