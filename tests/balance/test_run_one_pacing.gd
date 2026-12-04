extends GdUnitTestSuite
## Balance regression: first run with the default tree template.
##
## The run starts click-only (no automatic attack): the simulated player clicks
## CLICKS_PER_SEC until the first passive rank is bought, then plays idle.
## Target from the balance sheet (Run 1): the zone 50 area boss is reached in
## 12–15 minutes. Bosses arrive in M3, so the run stops at zone 50.

const TARGET_ZONE: int = 50
const MIN_MINUTES: float = 12.0
const MAX_MINUTES: float = 15.0
const TIME_LIMIT_SEC: float = 3600.0
const FRAME_SEC: float = 0.2
const CLICKS_PER_SEC: float = 5.0
## The click-only opening should take seconds, not minutes.
const MAX_OPENING_SEC: float = 30.0


func _new_session() -> GameSession:
	var session: GameSession = SimFixtures.session({}, RunState.new())
	session.combat.auto_assign_template = session.default_template()
	return session


## Clicks until the automatic attack is unlocked; returns the seconds it took.
func _play_opening(session: GameSession) -> float:
	while not session.stats.has_auto_attack(session.run):
		if session.run.elapsed_sec >= TIME_LIMIT_SEC:
			break
		session.combat.click()
		session.advance(1.0 / CLICKS_PER_SEC, false)
	return session.run.elapsed_sec


func test_opening_is_click_only_and_short() -> void:
	var session: GameSession = _new_session()
	assert_bool(session.stats.passive_dps(session.run).is_zero()).is_true()
	var opening_sec: float = _play_opening(session)
	print("[balance] run 1: automatic attack unlocked at %.1f s" % opening_sec)
	assert_float(opening_sec).is_less_equal(MAX_OPENING_SEC)


func test_zone_50_is_reached_in_target_time() -> void:
	var session: GameSession = _new_session()
	_play_opening(session)
	while session.run.zone < TARGET_ZONE and session.run.elapsed_sec < TIME_LIMIT_SEC:
		session.advance(FRAME_SEC, false)
	var minutes: float = session.run.elapsed_sec / 60.0
	print(
		(
			"[balance] run 1: zone %d at %.1f min, level %d"
			% [session.run.zone, minutes, session.run.level()]
		)
	)
	assert_float(minutes).is_between(MIN_MINUTES, MAX_MINUTES)
