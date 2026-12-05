extends GdUnitTestSuite
## Balance regression (M3 exit criterion): the first run hits a reproducible wall on
## an Area Boss.
##
## Simulated player: clicks until the automatic attack is unlocked, then idles with
## the default tree template. When a boss barrier is raised it clicks it down. After
## a defeat it farms the previous zone for RETRY_SEC and challenges the boss again.
## A boss is a wall when beating it takes longer than WALL_SEC since first reaching
## its zone (the balance sheet threshold). Targets (balance sheet, Run 1): wall at
## zone 100–150 after 30–45 minutes.

const MIN_WALL_ZONE: int = 100
const MAX_WALL_ZONE: int = 150
const MIN_MINUTES: float = 30.0
const MAX_MINUTES: float = 45.0
const WALL_SEC: float = 180.0
const RETRY_SEC: float = 30.0
const FRAME_SEC: float = 0.25
const CLICKS_PER_SEC: float = 4.0
const TIME_LIMIT_SEC: float = 5400.0

var _session: GameSession
var _boss_zone_reached_at: Dictionary[int, float] = {}


func _arrive(zone: int) -> void:
	if not _boss_zone_reached_at.has(zone):
		_boss_zone_reached_at[zone] = _session.run.elapsed_sec


## Plays until a boss resists longer than WALL_SEC. Returns [wall zone, minutes].
func _play_until_wall() -> Array[float]:
	_session = SimFixtures.session({}, RunState.new())
	_session.combat.auto_assign_template = _session.default_template()
	_session.combat.boss_started.connect(_arrive)
	var retry_at: float = -1.0
	var click_budget: float = 0.0
	while _session.run.elapsed_sec < TIME_LIMIT_SEC:
		var combat: WaveCombat = _session.combat
		var clicking: bool = (
			not _session.stats.has_auto_attack(_session.run)
			or (combat.boss() != null and combat.boss().is_barrier_up())
		)
		if clicking:
			click_budget += CLICKS_PER_SEC * FRAME_SEC
			while click_budget >= 1.0:
				click_budget -= 1.0
				combat.click()
		_session.advance(FRAME_SEC, false)
		if combat.boss() == null and not _session.run.auto_advance:
			if retry_at < 0.0:
				retry_at = _session.run.elapsed_sec + RETRY_SEC
			elif _session.run.elapsed_sec >= retry_at:
				retry_at = -1.0
				combat.challenge_boss()
				_session.run.auto_advance = true
		var boss_zone: int = combat.next_boss_zone()
		if _boss_zone_reached_at.has(boss_zone) and boss_zone >= _session.run.highest_zone:
			var since: float = _session.run.elapsed_sec - _boss_zone_reached_at[boss_zone]
			if since > WALL_SEC:
				return [float(boss_zone), _boss_zone_reached_at[boss_zone] / 60.0]
	return [float(_session.run.highest_zone), INF]


func test_first_run_walls_on_an_area_boss_in_target_time() -> void:
	var result: Array[float] = _play_until_wall()
	print(
		(
			"[balance] run 1 wall: zone %d reached at %.1f min, level %d"
			% [int(result[0]), result[1], _session.run.level()]
		)
	)
	assert_int(int(result[0])).is_between(MIN_WALL_ZONE, MAX_WALL_ZONE)
	assert_int(int(result[0]) % 50).is_equal(0)
	assert_float(result[1]).is_between(MIN_MINUTES, MAX_MINUTES)
