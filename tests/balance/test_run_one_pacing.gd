extends GdUnitTestSuite
## Balance regression: first run, idle play with the default tree template.
##
## Target from the balance sheet (Run 1): the zone 50 area boss is reached in
## 12–15 minutes of idle play. Bosses arrive in M3, so the run stops at zone 50.

const TARGET_ZONE: int = 50
const MIN_MINUTES: float = 12.0
const MAX_MINUTES: float = 15.0
const TIME_LIMIT_SEC: float = 3600.0
const FRAME_SEC: float = 1.0


func _simulate_minutes_to(zone: int) -> float:
	var session: GameSession = SimFixtures.session()
	session.combat.auto_assign_template = session.default_template()
	while session.run.zone < zone and session.run.elapsed_sec < TIME_LIMIT_SEC:
		session.advance(FRAME_SEC, false)
	print(
		(
			"[balance] run 1 idle: zone %d at %.1f min, level %d"
			% [session.run.zone, session.run.elapsed_sec / 60.0, session.run.level()]
		)
	)
	return session.run.elapsed_sec / 60.0


func test_zone_50_is_reached_in_target_time() -> void:
	assert_float(_simulate_minutes_to(TARGET_ZONE)).is_between(MIN_MINUTES, MAX_MINUTES)
