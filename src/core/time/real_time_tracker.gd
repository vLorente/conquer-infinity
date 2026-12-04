class_name RealTimeTracker
extends RefCounted
## Measures elapsed real time between simulation updates (GDD Offline §2.5).
##
## The simulation advances with real time (a monotonic clock fed by GameClock),
## never by counting frames.
## Intervals longer than [member jump_threshold_sec] are reported as time jumps
## (minimised window, sleep, offline) so they can be resolved with the aggregate
## model instead of fixed ticks. Clock rollbacks produce zero elapsed time.

## Intervals longer than this are treated as time jumps. Technical constant (not a
## balance value): well above any frame hitch, well below the 30 s autosave interval.
const DEFAULT_JUMP_THRESHOLD_SEC: float = 2.0

var jump_threshold_sec: float = DEFAULT_JUMP_THRESHOLD_SEC
var _last_unix: float = -1.0


func _init(p_jump_threshold_sec: float = DEFAULT_JUMP_THRESHOLD_SEC) -> void:
	jump_threshold_sec = p_jump_threshold_sec


## Starts (or restarts) tracking from [param now_unix].
func start(now_unix: float) -> void:
	_last_unix = now_unix


## True once [method start] has been called.
func is_started() -> bool:
	return _last_unix >= 0.0


## Returns the elapsed seconds since the previous call and remembers [param now_unix].
## Returns 0 when not started or when the clock went backwards.
func advance(now_unix: float) -> float:
	if not is_started():
		start(now_unix)
		return 0.0
	var elapsed: float = now_unix - _last_unix
	_last_unix = now_unix
	return maxf(elapsed, 0.0)


## True when [param elapsed_sec] must be resolved as a time jump.
func is_jump(elapsed_sec: float) -> bool:
	return elapsed_sec > jump_threshold_sec
