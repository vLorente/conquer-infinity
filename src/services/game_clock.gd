extends Node
## Real-time clock for the simulation (autoload: GameClock).
##
## Emits [signal ticked] every frame with the real elapsed time (GDD Offline §2.5).
## In-session intervals use the monotonic engine clock, so changing the system clock
## cannot grant free progress. Unix time ([method now_unix]) is only used for save
## timestamps and the offline interval between sessions.

## Emitted every frame. [param is_jump] is true for long intervals (see RealTimeTracker).
signal ticked(elapsed_sec: float, is_jump: bool)

var _tracker: RealTimeTracker = RealTimeTracker.new()


func _ready() -> void:
	# Keep measuring while the game is paused or minimised.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tracker.start(monotonic_seconds())


func _process(_delta: float) -> void:
	var elapsed: float = _tracker.advance(monotonic_seconds())
	if elapsed > 0.0:
		ticked.emit(elapsed, _tracker.is_jump(elapsed))


## Current Unix time in seconds, from the system clock (save timestamps, offline Δt).
func now_unix() -> float:
	return Time.get_unix_time_from_system()


## Monotonic seconds since the engine started (in-session deltas).
func monotonic_seconds() -> float:
	return Time.get_ticks_usec() / 1_000_000.0
