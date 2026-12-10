extends GdUnitTestSuite
## Titan's Skullbreaker: fixed attack rate, excess speed (Frenzy included) becomes
## damage (GDD Loot §8.7).


func test_attack_speed_becomes_hit_damage() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	session.run.ranks[&"warrior_battle_rhythm"] = 10
	var stats: CharacterStats = session.stats
	var rate: float = stats.attack_rate(session.run)
	var hit: float = stats.hit_damage(session.run).to_float()
	UniqueKit.equip(session, &"titan_skullbreaker")
	assert_float(stats.attack_rate(session.run)).is_equal_approx(1.0, 1e-9)
	# The bare Titan has the same base as the sword: only the speed moved to damage.
	assert_float(stats.hit_damage(session.run).to_float()).is_equal_approx(hit * rate, 1e-6)


func test_frenzy_doubles_damage_instead_of_speed() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN)
	UniqueKit.equip(session, &"titan_skullbreaker")
	assert_float(session.stats.frenzy_speed_mult(session.run)).is_equal(1.0)
	assert_float(session.stats.frenzy_damage_mult(session.run)).is_equal_approx(2.0, 1e-9)


func test_frenzy_keeps_one_hit_per_second() -> void:
	var overrides: Dictionary = (
		{&"crit_chance_base": 0.0, &"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 100.0}
		. merged(UniqueKit.ENDLESS)
	)
	var session: GameSession = SimFixtures.session(overrides)
	UniqueKit.equip(session, &"titan_skullbreaker")
	var hits: Array[float] = []
	session.combat.damage_dealt.connect(
		func(damage: BigNumber, _c: bool, _k: bool) -> void: hits.append(damage.to_float())
	)
	session.combat.tick(3.95)
	assert_bool(session.combat.attack_state().is_frenzied()).is_true()
	assert_int(hits.size()).is_equal(4)
	var hit: float = session.stats.hit_damage(session.run).to_float()
	assert_float(hits[-1]).is_equal_approx(hit * 2.0, hit * 1e-6)


func test_aggregate_matches_hits() -> void:
	var ratio: float = UniqueKit.aggregate_ratio({}, 20, 1800.0, [&"titan_skullbreaker"])
	assert_float(ratio).is_between(0.95, 1.05)
