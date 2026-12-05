extends GdUnitTestSuite
## Balance regression: early pacing of the first run (see [BalanceBot]).
##
## Targets from the balance sheet (Run 1): the click-only opening lasts seconds and
## the zone 50 Area Boss is reached after 12–15 minutes.

const TARGET_ZONE: int = 50
const MIN_MINUTES: float = 12.0
const MAX_MINUTES: float = 15.0
const TIME_LIMIT_SEC: float = 3600.0
## The click-only opening should take seconds, not minutes.
const MAX_OPENING_SEC: float = 30.0


func test_opening_is_click_only_and_short() -> void:
	var bot: BalanceBot = BalanceBot.new()
	assert_bool(bot.session.stats.passive_dps(bot.session.run).is_zero()).is_true()
	while not bot.session.stats.has_auto_attack(bot.session.run):
		if bot.session.run.elapsed_sec >= TIME_LIMIT_SEC:
			break
		bot.play_frame()
	print("[balance] run 1: automatic attack unlocked at %.1f s" % bot.session.run.elapsed_sec)
	assert_float(bot.session.run.elapsed_sec).is_less_equal(MAX_OPENING_SEC)


func test_zone_50_is_reached_in_target_time() -> void:
	var bot: BalanceBot = BalanceBot.new()
	while bot.session.run.zone < TARGET_ZONE and bot.session.run.elapsed_sec < TIME_LIMIT_SEC:
		bot.play_frame()
	print(
		(
			"[balance] run 1: zone %d at %.1f min, level %d, gear lag %.1f, %d gambles"
			% [
				bot.session.run.zone,
				bot.minutes(),
				bot.session.run.level(),
				bot.gear_lag(),
				bot.gambles
			]
		)
	)
	assert_float(bot.minutes()).is_between(MIN_MINUTES, MAX_MINUTES)
