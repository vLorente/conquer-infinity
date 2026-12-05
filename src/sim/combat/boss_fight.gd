class_name BossFight
extends RefCounted
## Runtime state of an Area Boss fight (GDD Core Loop §4, Survival §5.2 and §7).
##
## Not saved: a fight interrupted by closing the game restarts from full life.

enum Phase { NONE, PENDING, ACTIVE, BROKEN }

## Seconds left on the DPS check timer (paused while the barrier is up).
var time_left: float = 0.0
## Barrier state: PENDING until the account first defeats this boss, NONE after.
var phase: Phase = Phase.NONE
var phase_time_left: float = 0.0
var phase_clicks: int = 0
## Seconds until the next boss hit.
var attack_timer: float = 0.0
var exposure_stacks: int = 0
var exposure_time_left: float = 0.0


## Starts a fight with [param timer_sec] on the clock. [param with_barrier] enables
## the click phase; the first hit lands after [param attack_interval_sec].
static func start(timer_sec: float, attack_interval_sec: float, with_barrier: bool) -> BossFight:
	var fight: BossFight = BossFight.new()
	fight.time_left = timer_sec
	fight.attack_timer = attack_interval_sec
	fight.phase = Phase.PENDING if with_barrier else Phase.NONE
	return fight


## True while the barrier blocks damage and pauses the timer.
func is_barrier_up() -> bool:
	return phase == Phase.ACTIVE


## Adds one Exposure stack (up to [param max_stacks]) and renews its duration.
func add_exposure(max_stacks: int, duration_sec: float) -> void:
	exposure_stacks = mini(exposure_stacks + 1, max_stacks)
	exposure_time_left = duration_sec


## Lets Exposure expire over [param delta_sec].
func decay_exposure(delta_sec: float) -> void:
	if exposure_stacks == 0:
		return
	exposure_time_left -= delta_sec
	if exposure_time_left <= 0.0:
		exposure_stacks = 0
		exposure_time_left = 0.0
