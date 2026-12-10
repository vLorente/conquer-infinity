extends GdUnitTestSuite
## Eternal Loop Seal: 30 % of the maximum Rage back when Frenzy ends (GDD Loot §8.7).


func test_frenzy_end_refunds_rage() -> void:
	var overrides: Dictionary = (
		{&"crit_chance_base": 0.0, &"rage_per_hit_dealt": 100.0, &"rage_per_hit_received": 0.0}
		. merged(UniqueKit.ENDLESS)
	)
	var session: GameSession = SimFixtures.session(overrides)
	UniqueKit.equip(session, &"eternal_loop_seal")
	var attack: AttackState = session.combat.attack_state()
	var ends: Array[int] = []
	session.combat.frenzy_ended.connect(func() -> void: ends.append(int(attack.rage)))
	session.combat.tick(4.5)
	assert_int(ends.size()).is_equal(1)
	assert_int(ends[0]).is_equal(30)


func test_shorter_refill_raises_the_uptime() -> void:
	var session: GameSession = SimFixtures.session(
		UniqueKit.PLAIN.merged({&"rage_per_hit_dealt": 4.0}, true)
	)
	var uptime: float = session.stats.frenzy_uptime(session.run)
	UniqueKit.equip(session, &"eternal_loop_seal")
	var rate: float = 4.0 * session.stats.attack_rate(session.run)
	var fill: float = 100.0 * 0.7 / rate
	assert_float(session.stats.frenzy_uptime(session.run)).is_equal_approx(4.0 / (fill + 4.0), 1e-9)
	assert_float(session.stats.frenzy_uptime(session.run)).is_greater(uptime)


func test_aggregate_matches_hits() -> void:
	var ratio: float = UniqueKit.aggregate_ratio({}, 20, 1800.0, [&"eternal_loop_seal"])
	assert_float(ratio).is_between(0.95, 1.05)


func test_full_refund_restarts_frenzy_at_once() -> void:
	var overrides: Dictionary = (
		{
			&"crit_chance_base": 0.0,
			&"rage_per_hit_dealt": 100.0,
			&"rage_per_hit_received": 0.0,
			&"unique_loop_rage_refund": 1.0,
		}
		. merged(UniqueKit.ENDLESS)
	)
	var session: GameSession = SimFixtures.session(overrides)
	UniqueKit.equip(session, &"eternal_loop_seal")
	var starts: Array[int] = []
	session.combat.frenzy_started.connect(func(_d: float) -> void: starts.append(1))
	session.combat.tick(4.5)
	assert_int(starts.size()).is_equal(2)
	assert_bool(session.combat.attack_state().is_frenzied()).is_true()
