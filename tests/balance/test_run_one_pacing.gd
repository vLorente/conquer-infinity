extends GdUnitTestSuite
## Balance regression for the first run, played by [BalanceBot] with several seeds.
##
## Loot makes single runs vary a lot (rarity and affix luck), so the targets are
## checked on the median of SEEDS runs, with wide margins until the playtest
## recalibration of M8. A run hits its wall when its highest zone does not grow for
## WALL_SEC (the balance sheet rule); a run that never stalls before TIME_LIMIT_SEC
## counts its highest zone as the wall.
## Targets: click-only opening of seconds, zone 50 after 12–18 min (median) and
## the wall in zones 100–150 (median).

const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 42]
const MAX_OPENING_SEC: float = 30.0
const MIN_ZONE_50_MINUTES: float = 12.0
const MAX_ZONE_50_MINUTES: float = 18.0
const MIN_WALL_ZONE: int = 100
const MAX_WALL_ZONE: int = 150
const WALL_SEC: float = 180.0
const TIME_LIMIT_SEC: float = 5400.0

## Per seed: [opening sec, minutes to zone 50 (INF if never), wall zone, wall minutes].
var _results: Array[PackedFloat64Array] = []


func before() -> void:
	for seed: int in SEEDS:
		_results.append(_play(seed))
		var r: PackedFloat64Array = _results.back()
		print(
			(
				"[balance] seed %d: opening %.1f s, zone 50 at %.1f min, wall zone %d at %.1f min"
				% [seed, r[0], r[1], int(r[2]), r[3]]
			)
		)


func _play(seed: int) -> PackedFloat64Array:
	var bot: BalanceBot = BalanceBot.new({}, seed)
	var opening: float = -1.0
	var zone_50: float = INF
	var reached: int = 1
	var reached_at: float = 0.0
	while bot.session.run.elapsed_sec < TIME_LIMIT_SEC:
		bot.play_frame()
		var run: RunState = bot.session.run
		if opening < 0.0 and bot.session.stats.has_auto_attack(run):
			opening = run.elapsed_sec
		if zone_50 == INF and run.zone >= 50:
			zone_50 = bot.minutes()
		if run.highest_zone > reached:
			reached = run.highest_zone
			reached_at = run.elapsed_sec
		elif run.elapsed_sec - reached_at > WALL_SEC:
			break
	return PackedFloat64Array([opening, zone_50, reached, reached_at / 60.0])


func _median(column: int) -> float:
	var values: Array[float] = []
	for result: PackedFloat64Array in _results:
		values.append(result[column])
	values.sort()
	var middle: int = values.size() / 2
	return (values[middle - 1] + values[middle]) / 2.0


func test_opening_is_click_only_and_short() -> void:
	for result: PackedFloat64Array in _results:
		assert_float(result[0]).is_between(0.0, MAX_OPENING_SEC)


func test_zone_50_median_is_in_target() -> void:
	assert_float(_median(1)).is_between(MIN_ZONE_50_MINUTES, MAX_ZONE_50_MINUTES)


func test_wall_median_is_in_target_zones() -> void:
	assert_float(_median(2)).is_between(float(MIN_WALL_ZONE), float(MAX_WALL_ZONE))
