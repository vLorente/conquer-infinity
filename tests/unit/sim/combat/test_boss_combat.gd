extends GdUnitTestSuite
## Area Boss fights, defeat flow and Challenge Boss (src/sim/combat/wave_combat.gd).

const BOSS_ZONE: int = 50

var _session: GameSession
var _combat: WaveCombat
var _run: RunState
var _defeats: Array[int] = []
var _events: Array[String] = []


func before_test() -> void:
	_defeats.clear()
	_events.clear()


## Session placed in front of the zone 50 boss. [param veteran] marks the boss as
## already defeated by the account (no barrier).
func _at_boss(overrides: Dictionary = {}, veteran: bool = false) -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = BOSS_ZONE
	run.highest_zone = BOSS_ZONE
	run.kills_in_zone = 9
	_session = SimFixtures.session(overrides, run)
	_combat = _session.combat
	_run = _session.run
	if veteran:
		_session.account.defeated_boss_zones.append(BOSS_ZONE)
		_combat.set_state(_run, _session.account)
	_combat.defeated.connect(_on_defeated)
	_combat.boss_barrier_raised.connect(func(_z: int) -> void: _events.append("raised"))
	_combat.boss_barrier_broken.connect(func(_z: int) -> void: _events.append("broken"))
	_combat.boss_defeated.connect(func(_z: int) -> void: _events.append("defeated"))


func _on_defeated(_zone: int, reason: WaveCombat.DefeatReason) -> void:
	_defeats.append(reason)


func _params() -> BalanceParams:
	return SimFixtures.params()


func test_boss_has_ten_times_the_life_of_the_zone() -> void:
	_at_boss()
	var standard: BigNumber = _session.curve.enemy_life(BOSS_ZONE)
	var mult: float = _params().get_value(&"area_boss_life_mult")
	assert_float(_run.enemy_max_life.div(standard).to_float()).is_equal_approx(mult, 1e-9)
	assert_float(_combat.boss().time_left).is_equal(_params().get_value(&"area_boss_timer_sec"))


func test_veteran_boss_dies_without_barrier_and_pays_ten_times() -> void:
	_at_boss({&"weapon_damage_base": 1e12}, true)
	_combat.tick(0.1)
	assert_array(_events).contains_exactly(["defeated"])
	var mult: float = _params().get_value(&"area_boss_life_mult")
	var xp: float = _session.curve.enemy_xp(BOSS_ZONE).to_float()
	assert_float(_run.xp.to_float() / xp).is_equal_approx(mult, 1e-6)
	assert_int(_run.zone).is_equal(BOSS_ZONE + 1)
	assert_int(_run.highest_zone).is_equal(BOSS_ZONE + 1)


func test_first_encounter_raises_barrier_at_half_life() -> void:
	_at_boss({&"weapon_damage_base": 1e12})
	_combat.tick(0.1)
	assert_array(_events).contains_exactly(["raised"])
	assert_bool(_combat.boss().is_barrier_up()).is_true()
	var half: BigNumber = _run.enemy_max_life.mul_scalar(0.5)
	assert_bool(_run.enemy_life.is_equal_approx(half)).is_true()
	var timer: float = _combat.boss().time_left
	_combat.tick(2.0)
	assert_float(_combat.boss().time_left).is_equal_approx(timer, 1e-9)
	assert_bool(_run.enemy_life.is_equal_approx(half)).is_true()


func test_clicks_break_the_barrier_then_the_boss_dies() -> void:
	_at_boss({&"weapon_damage_base": 1e12})
	_combat.tick(0.1)
	for _i: int in _params().get_int(&"boss_phase_clicks"):
		_combat.click()
	assert_array(_events).contains_exactly(["raised", "broken"])
	_combat.tick(1.0)  # the next automatic hit lands within one attack interval
	assert_array(_events).contains_exactly(["raised", "broken", "defeated"])
	assert_bool(BOSS_ZONE in _session.account.defeated_boss_zones).is_true()


func test_barrier_timeout_is_a_defeat() -> void:
	_at_boss({&"weapon_damage_base": 1e12})
	_combat.tick(0.1)
	_combat.tick(_params().get_value(&"boss_phase_time_sec") + 0.2)
	assert_array(_defeats).contains_exactly([WaveCombat.DefeatReason.BARRIER])
	assert_int(_run.zone).is_equal(BOSS_ZONE - 1)
	assert_bool(_run.auto_advance).is_false()
	assert_object(_combat.boss()).is_null()
	assert_bool(BOSS_ZONE in _session.account.defeated_boss_zones).is_false()


func test_timer_expiry_is_a_defeat() -> void:
	_at_boss({}, true)
	_combat.tick(_params().get_value(&"area_boss_timer_sec") + 0.2)
	assert_array(_defeats).contains_exactly([WaveCombat.DefeatReason.TIMER])
	assert_int(_run.zone).is_equal(BOSS_ZONE - 1)
	assert_float(_run.life_fraction).is_equal(1.0)


func test_boss_hits_can_kill_the_character() -> void:
	_at_boss({&"enemy_dps_fraction": 1e6}, true)
	_combat.tick(_params().get_value(&"boss_attack_interval_sec") + 0.05)
	assert_array(_defeats).contains_exactly([WaveCombat.DefeatReason.DEATH])
	assert_int(_run.zone).is_equal(BOSS_ZONE - 1)


func test_boss_hits_land_every_interval() -> void:
	_at_boss({}, true)
	var interval: float = _params().get_value(&"boss_attack_interval_sec")
	_combat.tick(interval - 0.15)
	assert_float(_run.life_fraction).is_equal(1.0)
	_combat.tick(0.2)
	assert_float(_run.life_fraction).is_less(1.0)


func test_challenge_boss_after_defeat() -> void:
	_at_boss({}, true)
	_combat.tick(_params().get_value(&"area_boss_timer_sec") + 0.2)
	assert_bool(_combat.can_challenge_boss()).is_true()
	assert_bool(_combat.challenge_boss()).is_true()
	assert_int(_run.zone).is_equal(BOSS_ZONE)
	assert_int(_run.kills_in_zone).is_equal(9)
	assert_object(_combat.boss()).is_not_null()
	assert_bool(_combat.challenge_boss()).is_false()


func test_challenge_boss_needs_the_zone_unlocked() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 20
	run.highest_zone = 20
	var session: GameSession = SimFixtures.session({}, run)
	assert_int(session.combat.next_boss_zone()).is_equal(50)
	assert_bool(session.combat.can_challenge_boss()).is_false()
	assert_bool(session.combat.challenge_boss()).is_false()


func test_hit_chance_is_about_85_percent_at_expected_level() -> void:
	_at_boss({}, true)
	_run.total_ranks = 74
	assert_float(_combat.boss_hit_chance()).is_between(0.83, 0.87)


func test_exposure_raises_hit_chance_and_expires() -> void:
	_at_boss({&"area_boss_life_mult": 1e9}, true)
	var base: float = _combat.boss_hit_chance()
	for _i: int in 40:
		_combat.click()
	assert_int(_combat.boss().exposure_stacks).is_equal(_params().get_int(&"exposure_max_stacks"))
	assert_float(_combat.boss_hit_chance()).is_greater(base)
	_combat.tick(_params().get_value(&"exposure_duration_sec") + 0.2)
	assert_int(_combat.boss().exposure_stacks).is_equal(0)


func test_clicks_never_miss_the_boss() -> void:
	_at_boss({&"boss_evasion_per_zone": 1e9, &"crit_chance_base": 0.0}, true)
	var before: BigNumber = _run.enemy_life.copy()
	_combat.click()
	var dealt: BigNumber = before.sub(_run.enemy_life)
	var expected: BigNumber = _session.stats.click_damage(_run).add(
		_session.stats.crushing_blow_damage(_run)
	)
	assert_bool(dealt.is_equal_approx(expected)).is_true()


func test_saved_boss_fight_restarts_on_load() -> void:
	_at_boss({}, true)
	_combat.tick(5.0)
	var restored: GameSession = GameSession.from_snapshot(SimFixtures.data(), _session.snapshot())
	assert_object(restored.combat.boss()).is_not_null()
	assert_bool(restored.run.enemy_life.is_equal_approx(restored.run.enemy_max_life)).is_true()
	assert_float(restored.combat.boss().time_left).is_equal(
		_params().get_value(&"area_boss_timer_sec")
	)


func test_boss_fights_are_deterministic() -> void:
	var lives: Array[float] = []
	for _i: int in 2:
		_at_boss({}, true)
		_combat.tick(20.0)
		lives.append(_run.life_fraction)
	assert_float(lives[0]).is_equal(lives[1])


func test_aggregate_jump_resolves_boss_then_farms_previous_zone() -> void:
	_at_boss({}, true)
	_combat.advance_aggregate(600.0)
	assert_array(_defeats).contains_exactly([WaveCombat.DefeatReason.TIMER])
	assert_int(_run.zone).is_equal(BOSS_ZONE - 1)
	assert_bool(_run.xp.is_zero()).is_false()


func test_waves_can_kill_and_retreat_one_zone() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 12
	run.highest_zone = 12
	var session: GameSession = SimFixtures.session({&"enemy_dps_fraction": 50.0}, run)
	session.combat.defeated.connect(_on_defeated)
	session.combat.tick(0.1)
	assert_array(_defeats).contains_exactly([WaveCombat.DefeatReason.DEATH])
	assert_int(session.run.zone).is_equal(11)
	assert_bool(session.run.auto_advance).is_false()


## Aggregate deaths retreat zone by zone; an unsurvivable zone 1 still farms the
## whole jump instead of dropping the remaining time.
func test_unsurvivable_zone_one_still_uses_the_whole_jump() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 3
	run.highest_zone = 3
	var session: GameSession = SimFixtures.session({&"enemy_dps_fraction": 1000.0}, run)
	session.combat.advance_aggregate(600.0)
	assert_int(session.run.zone).is_equal(1)
	var kills: float = session.run.xp.to_float() / session.curve.enemy_xp(1).to_float()
	assert_float(kills).is_greater(350.0)


func test_defeat_in_zone_one_stays_in_zone_one() -> void:
	var session: GameSession = SimFixtures.session({&"enemy_dps_fraction": 1000.0})
	session.combat.tick(0.1)
	assert_int(session.run.zone).is_equal(1)
	assert_float(session.run.life_fraction).is_equal(1.0)


func test_well_geared_character_survives_waves() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 100
	run.highest_zone = 100
	var session: GameSession = SimFixtures.session({}, run)
	assert_float(session.defense.wave_net_loss_fraction(session.run)).is_less(0.0)


func test_challenge_boss_targets_the_pending_boss() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 30
	run.highest_zone = 100
	var session: GameSession = SimFixtures.session({}, run)
	assert_int(session.combat.pending_boss_zone()).is_equal(100)
	assert_bool(session.combat.challenge_boss()).is_true()
	assert_int(session.run.zone).is_equal(100)


func test_no_pending_boss_after_beating_it() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 51
	run.highest_zone = 51
	var session: GameSession = SimFixtures.session({}, run)
	assert_int(session.combat.pending_boss_zone()).is_equal(-1)
	assert_bool(session.combat.can_challenge_boss()).is_false()


func test_barrier_returns_on_retry_until_first_victory() -> void:
	_at_boss({&"weapon_damage_base": 1e12})
	_combat.tick(0.1)
	_combat.tick(_params().get_value(&"boss_phase_time_sec") + 0.2)
	assert_bool(_combat.challenge_boss()).is_true()
	_combat.tick(1.0)  # the next automatic hit lands within one attack interval
	assert_array(_events).contains_exactly(["raised", "raised"])


func test_aggregate_kill_of_boss_advances_and_farms_rest() -> void:
	_at_boss({&"weapon_damage_base": 1e12}, true)
	_combat.advance_aggregate(60.0)
	assert_array(_events).contains_exactly(["defeated"])
	assert_int(_run.zone).is_equal(BOSS_ZONE + 1)
	# The rest of the jump farms zone 51, whose clears unlock zone 52.
	assert_int(_run.highest_zone).is_equal(BOSS_ZONE + 2)
	assert_bool(_run.xp.gt(_session.curve.enemy_xp(BOSS_ZONE).mul_scalar(10.0))).is_true()


func test_passive_farming_of_boss_zone_never_unlocks() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = BOSS_ZONE
	run.highest_zone = BOSS_ZONE
	var session: GameSession = SimFixtures.session({&"weapon_damage_base": 1e12}, run)
	session.combat.advance_aggregate(1000.0)
	assert_int(session.run.highest_zone).is_equal(BOSS_ZONE)
	var kills: float = session.run.xp.to_float() / session.curve.enemy_xp(BOSS_ZONE).to_float()
	assert_float(kills).is_less_equal(1000.0)


func test_block_roll_uses_the_combat_stream() -> void:
	_at_boss({&"life_regen_fraction": 0.0}, true)
	var before: int = _session.rng.stream(RngStreams.COMBAT).state
	var interval: float = _params().get_value(&"boss_attack_interval_sec")
	_combat.tick(interval + 0.05)
	assert_int(_session.rng.stream(RngStreams.COMBAT).state).is_not_equal(before)
	var full: float = _session.defense.boss_hit_fraction(_run, false)
	var blocked: float = _session.defense.boss_hit_fraction(_run, true)
	var lost: float = 1.0 - _run.life_fraction
	assert_bool(is_equal_approx(lost, full) or is_equal_approx(lost, blocked)).is_true()


func test_single_huge_click_clamps_at_barrier() -> void:
	_at_boss({&"weapon_damage_base": 1e15})
	_combat.click()
	assert_bool(_combat.boss().is_barrier_up()).is_true()
	assert_bool(_run.enemy_life.is_equal_approx(_run.enemy_max_life.mul_scalar(0.5))).is_true()


func test_boss_gold_is_ten_times() -> void:
	_at_boss({&"weapon_damage_base": 1e12}, true)
	_combat.tick(0.1)
	var mult: float = _params().get_value(&"area_boss_life_mult")
	var gold: float = _session.curve.enemy_gold(BOSS_ZONE).to_float()
	assert_float(_run.gold.to_float() / gold).is_equal_approx(mult, 1e-6)
