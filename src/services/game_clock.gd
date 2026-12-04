extends Node
## Real-time clock for the simulation (autoload: GameClock).
##
## The simulation advances with system time, never by counting frames
## (GDD Offline §2.5). Milestone M1 adds time-jump detection.


## Current Unix time in seconds, from the system clock.
func now_unix() -> float:
	return Time.get_unix_time_from_system()
