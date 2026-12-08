extends GdUnitTestSuite
## WaveCombat.enemies_farmed: kills reported by aggregate jumps (drives the loot).

var _reports: Array[Vector3i] = []


func before_test() -> void:
	_reports.clear()


func _on_farmed(zone: int, standard: int, miniboss: int) -> void:
	_reports.append(Vector3i(zone, standard, miniboss))


func _session_at(zone: int, overrides: Dictionary = {}) -> GameSession:
	var run: RunState = SimFixtures.active_run()
	run.zone = zone
	run.highest_zone = zone
	var session: GameSession = SimFixtures.session(overrides, run)
	session.account.inventory.auto_equip = false
	session.combat.enemies_farmed.connect(_on_farmed)
	return session


func test_standard_zone_reports_every_kill_once() -> void:
	var session: GameSession = _session_at(3, {&"weapon_damage_base": 1e9})
	session.combat.advance_aggregate(100.05)
	assert_int(_reports.size()).is_equal(1)
	assert_int(_reports[0].x).is_equal(3)
	assert_int(_reports[0].y).is_equal(100)
	assert_int(_reports[0].z).is_equal(0)


func test_miniboss_zone_counts_one_miniboss_per_cycle() -> void:
	var session: GameSession = _session_at(10, {&"weapon_damage_base": 1e12})
	session.combat.advance_aggregate(50.05)
	assert_int(_reports[0].z).is_equal(5)
	assert_int(_reports[0].y).is_equal(45)


func test_area_boss_is_never_counted() -> void:
	var session: GameSession = _session_at(50, {&"weapon_damage_base": 1e12})
	session.combat.advance_aggregate(90.05)
	assert_int(_reports[0].y).is_equal(90)
	assert_int(_reports[0].z).is_equal(0)


func test_zero_dps_reports_nothing() -> void:
	var session: GameSession = _session_at(3, {&"weapon_damage_base": 0.0})
	session.combat.advance_aggregate(100.0)
	assert_array(_reports).is_empty()


func test_deaths_split_reports_without_double_counting() -> void:
	var session: GameSession = _session_at(4, {&"enemy_dps_fraction": 1000.0})
	session.combat.advance_aggregate(300.0)
	var total: int = 0
	for report: Vector3i in _reports:
		total += report.y + report.z
	var xp_kills: float = session.run.xp.to_float() / session.curve.enemy_xp(1).to_float()
	assert_int(session.run.zone).is_equal(1)
	assert_float(float(total)).is_less_equal(xp_kills + 1.0)
