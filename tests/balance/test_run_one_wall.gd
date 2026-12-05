extends GdUnitTestSuite
## Balance regression (M3 exit criterion): the first run hits a reproducible wall on
## an Area Boss (see [BalanceBot]).
##
## A boss is a wall when beating it takes longer than WALL_SEC since first reaching
## its zone (the balance sheet threshold). Targets (balance sheet, Run 1): wall at
## zone 100–150 after 30–45 minutes.

const MIN_WALL_ZONE: int = 100
const MAX_WALL_ZONE: int = 150
const MIN_MINUTES: float = 30.0
const MAX_MINUTES: float = 45.0
const WALL_SEC: float = 180.0
const TIME_LIMIT_SEC: float = 5400.0


func test_first_run_walls_on_an_area_boss_in_target_time() -> void:
	var bot: BalanceBot = BalanceBot.new()
	var wall_zone: int = -1
	while bot.session.run.elapsed_sec < TIME_LIMIT_SEC and wall_zone < 0:
		bot.play_frame()
		var boss_zone: int = bot.session.combat.next_boss_zone()
		if bot.boss_zone_reached_at.has(boss_zone) and boss_zone >= bot.session.run.highest_zone:
			if bot.session.run.elapsed_sec - bot.boss_zone_reached_at[boss_zone] > WALL_SEC:
				wall_zone = boss_zone
	var minutes: float = bot.boss_zone_reached_at.get(wall_zone, INF) / 60.0
	print(
		(
			"[balance] run 1 wall: zone %d reached at %.1f min, level %d, gear lag %.1f, %d gambles"
			% [wall_zone, minutes, bot.session.run.level(), bot.gear_lag(), bot.gambles]
		)
	)
	assert_int(wall_zone).is_between(MIN_WALL_ZONE, MAX_WALL_ZONE)
	assert_int(wall_zone % 50).is_equal(0)
	assert_float(minutes).is_between(MIN_MINUTES, MAX_MINUTES)
