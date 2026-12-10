extends GdUnitTestSuite
## Executioner Talisman: +100 % damage against Area Bosses below 30 % life
## (GDD Loot §8.7).

const BIG_BOSS: Dictionary = {&"area_boss_life_mult": 1e9}


func _click_at(session: GameSession, life_share: float) -> float:
	session.run.enemy_life = session.run.enemy_max_life.mul_scalar(life_share)
	var life: BigNumber = session.run.enemy_life.copy()
	session.combat.click()
	return life.sub(session.run.enemy_life).to_float()


func test_doubles_damage_on_a_boss_below_thirty_percent() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS))
	UniqueKit.equip(session, &"executioner_talisman")
	var healthy: float = _click_at(session, 0.5)
	var low: float = _click_at(session, 0.2)
	assert_float(low / healthy).is_equal_approx(2.0, 1e-6)


func test_no_bonus_above_the_threshold() -> void:
	var session: GameSession = UniqueKit.boss_session(UniqueKit.PLAIN.merged(BIG_BOSS))
	UniqueKit.equip(session, &"executioner_talisman")
	assert_float(_click_at(session, 0.31) / _click_at(session, 0.9)).is_equal_approx(1.0, 1e-6)


func test_bleed_ticks_on_low_bosses_are_doubled() -> void:
	var overrides: Dictionary = {
		&"crit_chance_base": 1.0,
		&"rage_per_hit_dealt": 0.0,
		&"rage_per_hit_received": 0.0,
		&"area_boss_life_mult": 1e9,
	}
	var drops: Array[float] = []
	for equip: bool in [false, true]:
		var session: GameSession = UniqueKit.boss_session(overrides)
		if equip:
			UniqueKit.equip(session, &"executioner_talisman")
		session.combat.attack_state().add_bleed(BigNumber.from_float(1000.0), 4.0, 3)
		session.run.enemy_life = session.run.enemy_max_life.mul_scalar(0.2)
		session.combat.attack_state().attack_timer = 10.0
		var life: BigNumber = session.run.enemy_life.copy()
		session.combat.tick(0.5)
		drops.append(life.sub(session.run.enemy_life).to_float())
	assert_float(drops[1] / drops[0]).is_equal_approx(2.0, 1e-3)


func test_wave_enemies_get_no_bonus() -> void:
	var session: GameSession = SimFixtures.session(UniqueKit.PLAIN.merged(UniqueKit.ENDLESS))
	var plain: float = _click_at(session, 0.1)
	UniqueKit.equip(session, &"executioner_talisman")
	assert_float(_click_at(session, 0.1)).is_equal_approx(plain, plain * 1e-9)
