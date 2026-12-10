extends GdUnitTestSuite
## Dried Blood Claws: +2 Bleed stacks and more damage against bleeding enemies
## (GDD Loot §8.7).

const ALWAYS_CRIT: Dictionary = {
	&"crit_chance_base": 1.0, &"rage_per_hit_dealt": 0.0, &"rage_per_hit_received": 0.0
}


func test_raises_the_bleed_cap() -> void:
	var session: GameSession = SimFixtures.session(ALWAYS_CRIT.merged(UniqueKit.ENDLESS))
	UniqueKit.equip(session, &"dried_blood_claws")
	assert_int(session.stats.bleed_max_stacks(session.run)).is_equal(5)
	session.run.ranks[&"warrior_battle_rhythm"] = 10  # 1.4 hits/s: 5.6 stacks would stack up
	session.combat.tick(6.0)
	assert_int(session.combat.attack_state().bleed_stacks()).is_equal(5)


func test_hits_on_bleeding_enemies_deal_more() -> void:
	var session: GameSession = SimFixtures.session(ALWAYS_CRIT.merged(UniqueKit.ENDLESS))
	UniqueKit.equip(session, &"dried_blood_claws")
	var hits: Array[float] = []
	session.combat.damage_dealt.connect(
		func(damage: BigNumber, _c: bool, _k: bool) -> void: hits.append(damage.to_float())
	)
	session.combat.tick(1.5)
	var crit: float = session.stats.hit_damage(session.run).to_float() * 1.5
	# The first hit finds no Bleed; the second one hits a bleeding enemy.
	assert_float(hits[0]).is_equal_approx(crit, crit * 1e-6)
	assert_float(hits[1]).is_equal_approx(crit * 1.25, crit * 1e-6)


func test_bleed_itself_gets_no_bonus() -> void:
	var session: GameSession = SimFixtures.session(ALWAYS_CRIT.merged(UniqueKit.ENDLESS))
	UniqueKit.equip(session, &"dried_blood_claws")
	session.combat.tick(1.5)
	var crit: float = session.stats.hit_damage(session.run).to_float() * 1.5
	var stack: float = session.combat.attack_state().bleed_dps[1].to_float()
	assert_float(stack).is_equal_approx(crit * 0.2, crit * 1e-6)


func test_aggregate_matches_hits() -> void:
	# The share of hits on bleeding enemies is estimated from the mean kill time (a
	# convex curve, like Bleed itself): the aggregate runs ~1.6 points high at 25 %
	# crit on top of the Bleed bias, so this checks a realistic crit chance.
	var overrides: Dictionary = {&"crit_chance_base": 0.1}
	var ratio: float = UniqueKit.aggregate_ratio(overrides, 20, 1800.0, [&"dried_blood_claws"])
	assert_float(ratio).is_between(0.95, 1.05)
