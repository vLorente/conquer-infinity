extends GdUnitTestSuite
## Tests for WaveCombat (src/sim/combat/wave_combat.gd).

var _session: GameSession
var _combat: WaveCombat
var _run: RunState
var _killed: Array[int] = []
var _bosses: Array[int] = []


func before_test() -> void:
	_killed.clear()
	_bosses.clear()


## Builds a seeded session with balance [param overrides] and an optional run.
func _setup(overrides: Dictionary = {}, run: RunState = null) -> void:
	_session = SimFixtures.session(overrides, run)
	_combat = _session.combat
	_run = _session.run
	_combat.enemy_killed.connect(_on_killed)
	_combat.boss_started.connect(_on_boss_started)


func _on_killed(_zone: int, index: int) -> void:
	_killed.append(index)


func _on_boss_started(zone: int) -> void:
	_bosses.append(zone)


func test_new_run_spawns_first_enemy() -> void:
	_setup()
	assert_int(_run.zone).is_equal(1)
	assert_bool(_run.enemy_life.is_equal_approx(_run.enemy_max_life)).is_true()
	assert_bool(_run.enemy_max_life.is_zero()).is_false()


func test_passive_damage_kills_after_enough_time() -> void:
	_setup()
	var dps: float = _session.stats.passive_dps(_run).to_float()
	var needed: float = _run.enemy_max_life.to_float() / dps
	_combat.tick(needed + 0.25)
	assert_int(_killed.size()).is_equal(1)
	assert_bool(_run.xp.is_zero()).is_false()
	assert_bool(_run.gold.is_zero()).is_false()


func test_ticks_are_independent_of_frame_size() -> void:
	_setup()
	for _i: int in 502:
		_combat.tick(0.02)
	var small: RunState = _run
	var big_session: GameSession = SimFixtures.session()
	big_session.combat.tick(10.04)
	assert_int(small.kills_in_zone + small.zone * 100).is_equal(
		big_session.run.kills_in_zone + big_session.run.zone * 100
	)
	assert_bool(small.xp.is_equal_approx(big_session.run.xp)).is_true()


func test_enemy_lives_at_least_minimum_time() -> void:
	_setup({&"weapon_damage_base": 1e9})
	_combat.tick(0.5)
	assert_int(_killed.size()).is_equal(0)
	assert_bool(_run.enemy_life.is_zero()).is_true()
	_combat.tick(0.6)
	assert_int(_killed.size()).is_equal(1)


func test_click_damages_and_respects_minimum_time() -> void:
	_setup({&"weapon_damage_base": 1e9}, RunState.new())
	_combat.click()
	assert_int(_killed.size()).is_equal(0)
	_combat.tick(1.0)
	assert_int(_killed.size()).is_equal(1)


func test_clearing_zone_advances_with_auto_advance() -> void:
	_setup({&"weapon_damage_base": 1e9})
	_combat.tick(10.05)
	assert_int(_run.zone).is_equal(2)
	assert_int(_run.highest_zone).is_equal(2)
	assert_int(_session.account.max_zone_reached).is_equal(2)


func test_without_auto_advance_zone_is_farmed() -> void:
	_setup({&"weapon_damage_base": 1e9})
	_combat.set_auto_advance(false)
	_combat.tick(25.05)
	assert_int(_run.zone).is_equal(1)
	assert_int(_run.highest_zone).is_equal(2)
	assert_int(_killed.size()).is_equal(25)


func test_change_zone_is_limited_to_highest_zone() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 5
	run.highest_zone = 8
	_setup({}, run)
	assert_bool(_combat.change_zone(9)).is_false()
	assert_bool(_combat.change_zone(0)).is_false()
	assert_bool(_combat.change_zone(8)).is_true()
	assert_int(_run.zone).is_equal(8)
	assert_int(_run.kills_in_zone).is_equal(0)


func test_miniboss_is_last_enemy_of_zone_ten() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 10
	run.kills_in_zone = 9
	_setup({}, run)
	assert_bool(_combat.is_miniboss()).is_true()
	var normal: BigNumber = _session.curve.enemy_life(10)
	assert_float(_run.enemy_max_life.div(normal).to_float()).is_equal_approx(5.0, 1e-9)


func test_last_enemy_of_boss_zone_is_the_area_boss() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 50
	run.highest_zone = 50
	_setup({&"weapon_damage_base": 1e12}, run)
	assert_int(_combat.enemies_to_clear()).is_equal(10)
	_combat.tick(9.05)
	assert_array(_bosses).contains_exactly([50])
	assert_object(_combat.boss()).is_not_null()
	assert_int(_run.kills_in_zone).is_equal(9)
	assert_int(_run.highest_zone).is_equal(50)


func test_aggregate_matches_ticks_when_farming() -> void:
	# Same gear on both sides: drops are not auto-equipped during the comparison.
	_setup()
	_combat.set_auto_advance(false)
	_session.account.inventory.auto_equip = false
	var ticked: GameSession = SimFixtures.session()
	ticked.combat.set_auto_advance(false)
	ticked.account.inventory.auto_equip = false
	ticked.combat.tick(3600.0)
	_combat.advance_aggregate(3600.0)
	var ratio: float = _run.xp.div(ticked.run.xp).to_float()
	assert_float(ratio).is_between(0.97, 1.03)
	assert_int(_run.zone).is_equal(1)


func test_aggregate_never_advances_zone() -> void:
	_setup({&"weapon_damage_base": 1e9})
	_combat.advance_aggregate(100000.0)
	assert_int(_run.zone).is_equal(1)
	var xp_per_kill: float = _session.curve.enemy_xp(1).to_float()
	assert_float(_run.xp.to_float() / xp_per_kill).is_between(99990.0, 100000.0)


func test_aggregate_with_negative_time_is_ignored() -> void:
	_setup()
	_combat.advance_aggregate(-5.0)
	assert_bool(_run.xp.is_zero()).is_true()
	assert_float(_run.elapsed_sec).is_equal(0.0)


func test_auto_assign_template_buys_ranks() -> void:
	_setup({&"weapon_damage_base": 1e9})
	_combat.auto_assign_template = _session.default_template()
	_combat.tick(60.0)
	assert_int(_run.total_ranks).is_greater(0)
	assert_bool(_run.xp.lt(_session.tree.next_rank_cost(_run))).is_true()


func test_aggregate_clear_unlocks_next_zone() -> void:
	var run: RunState = SimFixtures.active_run()
	run.kills_in_zone = 8
	_setup({&"weapon_damage_base": 1e9}, run)
	_combat.advance_aggregate(5.0)
	assert_int(_run.zone).is_equal(1)
	assert_int(_run.highest_zone).is_equal(2)


func test_aggregate_in_area_boss_zone_keeps_zone_locked() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 50
	run.highest_zone = 50
	_setup({&"weapon_damage_base": 1e12}, run)
	_combat.advance_aggregate(95.0)
	assert_int(_run.highest_zone).is_equal(50)
	var xp_per_enemy: float = _session.curve.enemy_xp(50).to_float()
	assert_float(_run.xp.to_float() / xp_per_enemy).is_equal_approx(95.0, 0.5)


func test_aggregate_in_miniboss_zone_pays_miniboss_rewards() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 10
	_setup({&"weapon_damage_base": 1e12}, run)
	_combat.advance_aggregate(10.0)
	var xp_per_enemy: float = _session.curve.enemy_xp(10).to_float()
	assert_float(_run.xp.to_float() / xp_per_enemy).is_equal_approx(14.0, 1e-6)


func test_aggregate_starting_mid_enemy_keeps_partial_progress() -> void:
	_setup()
	var dps: float = _session.stats.expected_direct_dps(_run).to_float()
	var life: float = _run.enemy_max_life.to_float()
	_combat.advance_aggregate(0.5)
	assert_float(_run.enemy_life.to_float()).is_equal_approx(life - dps * 0.5, 1e-6)
	assert_float(_run.enemy_alive_sec).is_equal_approx(0.5, 1e-9)
	_combat.advance_aggregate(_session.stats.expected_kill_time(_run, _run.enemy_max_life) + 0.01)
	assert_int(_run.kills_in_zone).is_equal(1)


func test_aggregate_with_zero_dps_changes_nothing() -> void:
	_setup({&"weapon_damage_base": 0.0})
	_combat.advance_aggregate(1000.0)
	assert_bool(_run.xp.is_zero()).is_true()
	assert_int(_run.kills_in_zone).is_equal(0)


func test_leftover_time_carries_inside_one_step() -> void:
	_setup({&"weapon_damage_base": 1e9, &"min_time_per_enemy_sec": 0.04})
	_combat.tick(0.1)
	assert_int(_killed.size()).is_equal(2)
	assert_float(_run.enemy_alive_sec).is_equal_approx(0.02, 1e-9)


func test_click_after_minimum_time_kills_immediately() -> void:
	_setup({&"weapon_damage_base": 1e9}, RunState.new())
	_combat.tick(1.0)
	_combat.click()
	assert_int(_killed.size()).is_equal(1)


func test_miniboss_kill_pays_multiplied_rewards() -> void:
	var run: RunState = SimFixtures.active_run()
	run.zone = 10
	run.kills_in_zone = 9
	_setup({&"weapon_damage_base": 1e12}, run)
	_combat.tick(1.0)
	var mult: float = SimFixtures.params().get_value(&"miniboss_life_mult")
	assert_float(_run.xp.div(_session.curve.enemy_xp(10)).to_float()).is_equal_approx(mult, 1e-9)
	assert_float(_run.gold.div(_session.curve.enemy_gold(10)).to_float()).is_equal_approx(
		mult, 1e-9
	)


func test_change_to_current_zone_is_rejected() -> void:
	_setup()
	assert_bool(_combat.change_zone(1)).is_false()


func test_saved_live_enemy_is_not_respawned() -> void:
	var run: RunState = SimFixtures.active_run()
	run.kills_in_zone = 3
	run.enemy_max_life = BigNumber.from_float(100.0)
	run.enemy_life = BigNumber.from_float(40.0)
	_setup({}, run)
	assert_float(_run.enemy_life.to_float()).is_equal(40.0)
	assert_int(_run.kills_in_zone).is_equal(3)


func test_invalid_saved_kills_are_reset() -> void:
	var run: RunState = SimFixtures.active_run()
	run.kills_in_zone = 99
	run.enemy_max_life = BigNumber.from_float(100.0)
	run.enemy_life = BigNumber.from_float(40.0)
	_setup({}, run)
	assert_int(_run.kills_in_zone).is_equal(0)
	assert_bool(_run.enemy_life.is_equal_approx(_session.curve.enemy_life(1))).is_true()


func test_zero_or_negative_tick_does_nothing() -> void:
	_setup()
	var life: float = _run.enemy_life.to_float()
	_combat.tick(0.0)
	_combat.tick(-3.0)
	assert_float(_run.enemy_life.to_float()).is_equal(life)
	assert_float(_run.elapsed_sec).is_equal(0.0)


func test_jump_keeps_pending_step_time() -> void:
	_setup({&"weapon_damage_base": 1e9})
	_combat.tick(0.95)
	_combat.advance_aggregate(0.06)
	assert_int(_killed.size() + _run.kills_in_zone).is_greater_equal(1)


func test_fresh_run_deals_no_passive_damage() -> void:
	_setup({}, RunState.new())
	var life: BigNumber = _run.enemy_life.copy()
	_combat.tick(30.0)
	assert_bool(_run.enemy_life.is_equal_approx(life)).is_true()
	assert_int(_killed.size()).is_equal(0)


func test_clicks_alone_kill_the_first_enemies() -> void:
	_setup({}, RunState.new())
	for _i: int in 20:
		_combat.click()
		_combat.tick(0.5)
	assert_int(_killed.size()).is_greater_equal(5)


func test_first_rank_turns_on_automatic_attack() -> void:
	_setup({}, RunState.new())
	_run.xp = BigNumber.from_float(100.0)
	assert_bool(_session.tree.assign(_run, &"warrior_brute_force")).is_true()
	assert_bool(_session.stats.passive_dps(_run).is_zero()).is_false()
	_combat.tick(5.0)
	assert_int(_killed.size()).is_greater_equal(1)
