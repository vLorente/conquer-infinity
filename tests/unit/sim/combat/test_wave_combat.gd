extends GdUnitTestSuite
## Tests for WaveCombat (src/sim/combat/wave_combat.gd).

var _session: GameSession
var _combat: WaveCombat
var _run: RunState
var _killed: Array[int] = []
var _locked: Array[int] = []


func before_test() -> void:
	_killed.clear()
	_locked.clear()


## Builds a seeded session with balance [param overrides] and an optional run.
func _setup(overrides: Dictionary = {}, run: RunState = RunState.new()) -> void:
	_session = SimFixtures.session(overrides, run)
	_combat = _session.combat
	_run = _session.run
	_combat.enemy_killed.connect(_on_killed)
	_combat.boss_locked.connect(_on_locked)


func _on_killed(_zone: int, index: int) -> void:
	_killed.append(index)


func _on_locked(zone: int) -> void:
	_locked.append(zone)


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
	_setup({&"click_base_damage": 1e9})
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
	var run: RunState = RunState.new()
	run.zone = 5
	run.highest_zone = 8
	_setup({}, run)
	assert_bool(_combat.change_zone(9)).is_false()
	assert_bool(_combat.change_zone(0)).is_false()
	assert_bool(_combat.change_zone(8)).is_true()
	assert_int(_run.zone).is_equal(8)
	assert_int(_run.kills_in_zone).is_equal(0)


func test_miniboss_is_last_enemy_of_zone_ten() -> void:
	var run: RunState = RunState.new()
	run.zone = 10
	run.kills_in_zone = 9
	_setup({}, run)
	assert_bool(_combat.is_miniboss()).is_true()
	var normal: BigNumber = _session.curve.enemy_life(10)
	assert_float(_run.enemy_max_life.div(normal).to_float()).is_equal_approx(5.0, 1e-9)


func test_area_boss_zone_loops_without_boss() -> void:
	var run: RunState = RunState.new()
	run.zone = 50
	run.highest_zone = 50
	_setup({&"weapon_damage_base": 1e12}, run)
	assert_int(_combat.enemies_to_clear()).is_equal(9)
	_combat.tick(9.05)
	assert_array(_locked).contains_exactly([50])
	assert_int(_run.zone).is_equal(50)
	assert_int(_run.highest_zone).is_equal(50)
	assert_int(_run.kills_in_zone).is_equal(0)


func test_aggregate_matches_ticks_when_farming() -> void:
	_setup()
	_combat.set_auto_advance(false)
	var ticked: GameSession = SimFixtures.session()
	ticked.combat.set_auto_advance(false)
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
