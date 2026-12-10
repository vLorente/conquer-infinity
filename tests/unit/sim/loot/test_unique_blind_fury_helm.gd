extends GdUnitTestSuite
## Blind Fury Helm: +25 maximum Rage and shockwaves during Frenzy (GDD Loot §8.7).


func test_adds_max_rage_and_longer_frenzy() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	UniqueKit.equip(session, &"blind_fury_helm")
	assert_float(session.stats.max_rage(session.run)).is_equal_approx(125.0, 1e-9)
	assert_float(session.stats.frenzy_duration(session.run)).is_equal_approx(5.0, 1e-9)
	assert_float(session.stats.frenzy_damage_mult(session.run)).is_equal_approx(1.025, 1e-9)


func test_shockwave_every_second_of_frenzy() -> void:
	var overrides: Dictionary = (
		{&"crit_chance_base": 0.0, &"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 200.0}
		. merged(UniqueKit.ENDLESS)
	)
	var session: GameSession = SimFixtures.session(overrides)
	UniqueKit.equip(session, &"blind_fury_helm")
	var hit: float = (
		session.stats.hit_damage(session.run).to_float()
		* session.stats.frenzy_damage_mult(session.run)
	)
	var waves: Array[float] = []
	session.combat.damage_dealt.connect(
		func(damage: BigNumber, _c: bool, _k: bool) -> void: _note(damage, hit, waves)
	)
	session.combat.tick(4.95)
	assert_int(waves.size()).is_equal(4)
	assert_float(waves[0]).is_equal_approx(hit * 0.5, hit * 1e-6)


func _note(damage: BigNumber, hit: float, waves: Array[float]) -> void:
	if is_equal_approx(damage.to_float() / hit, 0.5):
		waves.append(damage.to_float())


func test_no_shockwave_outside_frenzy() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN.merged(UniqueKit.ENDLESS, true))
	UniqueKit.equip(session, &"blind_fury_helm")
	var count: Array[int] = [0]
	session.combat.damage_dealt.connect(
		func(_d: BigNumber, _c: bool, _k: bool) -> void: count.append(1)
	)
	session.combat.tick(5.0)
	# Only automatic hits: the first one at once, then 1.04 per second.
	assert_int(count.size() - 1).is_equal(floori(5.0 * 1.04) + 1)


func test_aggregate_counts_the_shockwaves() -> void:
	var session: GameSession = SimFixtures.session({&"crit_chance_base": 0.0})
	var stats: CharacterStats = session.stats
	UniqueKit.equip(session, &"blind_fury_helm")
	var uptime: float = stats.frenzy_uptime(session.run)
	var mult: float = stats.frenzy_damage_mult(session.run)
	var rate: float = stats.attack_rate(session.run)
	var expected: float = (
		stats.hit_damage(session.run).to_float()
		* ((1.0 - uptime) * rate + uptime * (rate * 2.0 * mult + mult * 0.5))
	)
	var direct: float = stats.expected_direct_dps(session.run).to_float()
	assert_float(direct).is_equal_approx(expected, expected * 1e-9)


func test_aggregate_matches_hits() -> void:
	var ratio: float = UniqueKit.aggregate_ratio({}, 20, 1800.0, [&"blind_fury_helm"])
	assert_float(ratio).is_between(0.95, 1.05)


func test_aggregate_counts_only_whole_shockwave_intervals() -> void:
	var session: GameSession = SimFixtures.session(
		{&"crit_chance_base": 0.0, &"rage_max_base": 120.0}
	)
	var stats: CharacterStats = session.stats
	UniqueKit.equip(session, &"blind_fury_helm")
	# 145 Rage: 5.8 s of Frenzy and 5 shockwaves, not 5.8.
	assert_float(stats.frenzy_duration(session.run)).is_equal_approx(5.8, 1e-9)
	var uptime: float = stats.frenzy_uptime(session.run)
	var mult: float = stats.frenzy_damage_mult(session.run)
	var rate: float = stats.attack_rate(session.run)
	var expected: float = (
		stats.hit_damage(session.run).to_float()
		* ((1.0 - uptime) * rate + uptime * (rate * 2.0 * mult + mult * 0.5 * 5.0 / 5.8))
	)
	var direct: float = stats.expected_direct_dps(session.run).to_float()
	assert_float(direct).is_equal_approx(expected, expected * 1e-9)
