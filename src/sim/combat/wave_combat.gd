class_name WaveCombat
extends RefCounted
## Wave combat against standard enemies and minibosses (GDD Core Loop §2–3).
##
## Active play runs in fixed steps of sim_tick_sec. Every enemy lives at least
## min_time_per_enemy_sec (the speed ceiling of the balance model). Large time jumps
## use [method advance_aggregate]: the character farms the current zone without
## advancing, the same model the offline calculator will use (GDD Survival §5.1).
##
## Area bosses arrive in M3: in an area-boss zone the boss is not spawned yet, so the
## zone is farmed in a loop and [signal boss_locked] is emitted on every clear.

## An enemy died. [param index] is 0-based within the zone.
signal enemy_killed(zone: int, index: int)
## The current zone changed (advance or manual travel).
signal zone_changed(zone: int)
## Every enemy of an area-boss zone was defeated but the boss is not available yet.
signal boss_locked(zone: int)

## Tolerance for float accumulation when comparing times against the minimum time.
const TIME_EPSILON: float = 1e-6
## Safety bound on kills resolved inside one fixed step.
const MAX_KILLS_PER_STEP: int = 1000

## Ordered node ids for automatic rank purchase after each kill; empty disables it.
var auto_assign_template: Array[StringName] = []

var _params: BalanceParams
var _curve: ZoneCurve
var _tree: PassiveTree
var _stats: CharacterStats
var _state: RunState
var _step_accumulator: float = 0.0


func _init(
	params: BalanceParams, curve: ZoneCurve, tree: PassiveTree, stats: CharacterStats
) -> void:
	_params = params
	_curve = curve
	_tree = tree
	_stats = stats


## Attaches the run to simulate and spawns an enemy if none is alive.
func set_state(state: RunState) -> void:
	_state = state
	_step_accumulator = 0.0
	if _state.kills_in_zone < 0 or _state.kills_in_zone >= enemies_to_clear():
		_state.kills_in_zone = 0
		_state.enemy_max_life = BigNumber.zero()
	if _state.enemy_max_life.is_zero():
		_spawn_enemy()


## Current run state.
func state() -> RunState:
	return _state


## Enemies that must die to clear the current zone (area boss excluded until M3).
func enemies_to_clear() -> int:
	var count: int = _curve.enemies_per_zone()
	if _curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.AREA_BOSS:
		return count - 1
	return count


## True when the current enemy is the zone miniboss.
func is_miniboss() -> bool:
	return (
		_curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.MINIBOSS
		and _state.kills_in_zone == _curve.enemies_per_zone() - 1
	)


## Advances active combat by [param delta_sec] real seconds in fixed steps.
func tick(delta_sec: float) -> void:
	var step: float = _params.get_value(&"sim_tick_sec")
	_step_accumulator += maxf(delta_sec, 0.0)
	_state.elapsed_sec += maxf(delta_sec, 0.0)
	while _step_accumulator >= step:
		_step_accumulator -= step
		_step(step)


## Manual click: deals click damage to the current enemy immediately.
func click() -> void:
	_state.enemy_life.sub_in_place(_stats.click_damage(_state))
	_try_kill()


## Enables or disables automatic advance to the next zone after a clear.
func set_auto_advance(enabled: bool) -> void:
	_state.auto_advance = enabled


## Travels to [param zone] (1..highest_zone). Returns false when not allowed.
func change_zone(zone: int) -> bool:
	if zone < 1 or zone > _state.highest_zone or zone == _state.zone:
		return false
	_enter_zone(zone)
	return true


## Simulates [param elapsed_sec] seconds at once farming the current zone.
## Full zone cycles are aggregated; the remainder is resolved enemy by enemy.
func advance_aggregate(elapsed_sec: float) -> void:
	var remaining: float = maxf(elapsed_sec, 0.0)
	_state.elapsed_sec += remaining
	remaining += _step_accumulator
	_step_accumulator = 0.0
	var dps: BigNumber = _stats.passive_dps(_state)
	if dps.is_zero():
		return
	remaining = _resolve_enemies(remaining, dps, enemies_to_clear() - _state.kills_in_zone)
	var cycle_sec: float = 0.0
	var cycle_xp: BigNumber = BigNumber.zero()
	var cycle_gold: BigNumber = BigNumber.zero()
	var count: int = enemies_to_clear()
	var reward_mult: float = 0.0
	for index: int in count:
		cycle_sec += _kill_time(_curve.enemy_life_at(_state.zone, index, _enemies()), dps)
		reward_mult += _curve.reward_multiplier(_state.zone, index, _enemies())
	cycle_xp.add_in_place(_curve.enemy_xp(_state.zone).mul_scalar_in_place(reward_mult))
	cycle_gold.add_in_place(_curve.enemy_gold(_state.zone).mul_scalar_in_place(reward_mult))
	var cycles: float = floorf(remaining / cycle_sec)
	if cycles > 0.0:
		_state.xp.add_in_place(cycle_xp.mul_scalar(cycles))
		_state.gold.add_in_place(cycle_gold.mul_scalar(cycles))
		remaining -= cycles * cycle_sec
	remaining = _resolve_enemies(remaining, dps, count)
	_state.enemy_alive_sec += remaining
	_state.enemy_life.sub_in_place(dps.mul_scalar(remaining))
	if _state.enemy_life.is_negative():
		_state.enemy_life = BigNumber.zero()
	_auto_assign()


## Advances one fixed step. Time left over after a kill carries to the next enemy, so
## the step size never slows the kill rate down.
func _step(step: float) -> void:
	var remaining: float = step
	for _i: int in MAX_KILLS_PER_STEP:
		var dps: BigNumber = _stats.passive_dps(_state)
		var needed: float = _time_to_kill(dps)
		if needed > remaining + TIME_EPSILON:
			_state.enemy_alive_sec += remaining
			_state.enemy_life.sub_in_place(dps.mul_scalar(remaining))
			if _state.enemy_life.is_negative():
				_state.enemy_life = BigNumber.zero()
			return
		remaining = maxf(remaining - needed, 0.0)
		_state.enemy_alive_sec += needed
		_state.enemy_life = BigNumber.zero()
		_on_enemy_killed()
	_step_accumulator += remaining


## Seconds until the current enemy dies at [param dps], honouring the minimum time.
func _time_to_kill(dps: BigNumber) -> float:
	var min_time: float = _params.get_value(&"min_time_per_enemy_sec") - _state.enemy_alive_sec
	var damage_time: float = 0.0
	if not _state.enemy_life.is_zero():
		damage_time = INF if dps.is_zero() else _state.enemy_life.div(dps).to_float()
	return maxf(maxf(min_time, damage_time), 0.0)


func _try_kill() -> void:
	if _state.enemy_life.is_negative():
		_state.enemy_life = BigNumber.zero()
	if not _state.enemy_life.is_zero():
		return
	if _state.enemy_alive_sec + TIME_EPSILON < _params.get_value(&"min_time_per_enemy_sec"):
		return
	_on_enemy_killed()


## Kills up to [param max_kills] enemies in order while time allows; returns time left.
## Enemies killed here farm the current zone (no zone advance).
func _resolve_enemies(available_sec: float, dps: BigNumber, max_kills: int) -> float:
	var remaining: float = available_sec
	for _i: int in max_kills:
		var needed: float = _time_to_kill(dps)
		if needed > remaining + TIME_EPSILON:
			break
		remaining = maxf(remaining - needed, 0.0)
		_grant_rewards()
		_state.kills_in_zone += 1
		if _state.kills_in_zone >= enemies_to_clear():
			_state.kills_in_zone = 0
			_record_clear()
		_spawn_enemy()
	return remaining


func _kill_time(life: BigNumber, dps: BigNumber) -> float:
	return maxf(_params.get_value(&"min_time_per_enemy_sec"), life.div(dps).to_float())


func _on_enemy_killed() -> void:
	var index: int = _state.kills_in_zone
	_grant_rewards()
	_state.kills_in_zone += 1
	enemy_killed.emit(_state.zone, index)
	_auto_assign()
	if _state.kills_in_zone < enemies_to_clear():
		_spawn_enemy()
		return
	if _curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.AREA_BOSS:
		_state.kills_in_zone = 0
		_spawn_enemy()
		boss_locked.emit(_state.zone)
		return
	_record_clear()
	if _state.auto_advance:
		_enter_zone(_state.zone + 1)
	else:
		_state.kills_in_zone = 0
		_spawn_enemy()


## Unlocks the next zone after a clear (area-boss zones need the boss, from M3).
func _record_clear() -> void:
	if _curve.zone_encounter(_state.zone) != ZoneCurve.EncounterType.AREA_BOSS:
		_state.highest_zone = maxi(_state.highest_zone, _state.zone + 1)


func _grant_rewards() -> void:
	var mult: float = _curve.reward_multiplier(_state.zone, _state.kills_in_zone, _enemies())
	_state.xp.add_in_place(_curve.enemy_xp(_state.zone).mul_scalar_in_place(mult))
	_state.gold.add_in_place(_curve.enemy_gold(_state.zone).mul_scalar_in_place(mult))


func _auto_assign() -> void:
	if not auto_assign_template.is_empty():
		_tree.assign_from_template(_state, auto_assign_template)


func _enter_zone(zone: int) -> void:
	_state.zone = zone
	_state.kills_in_zone = 0
	_spawn_enemy()
	zone_changed.emit(zone)


func _spawn_enemy() -> void:
	_state.enemy_max_life = _curve.enemy_life_at(_state.zone, _state.kills_in_zone, _enemies())
	_state.enemy_life = _state.enemy_max_life.copy()
	_state.enemy_alive_sec = 0.0


func _enemies() -> int:
	return _curve.enemies_per_zone()
