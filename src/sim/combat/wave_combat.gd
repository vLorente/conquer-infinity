class_name WaveCombat
extends RefCounted
## Zone combat: waves, minibosses and Area Bosses (GDD Core Loop §2–5, Survival §5–7).
##
## Active play runs in fixed steps of sim_tick_sec. Every standard enemy lives at
## least min_time_per_enemy_sec (the speed ceiling of the balance model) and the
## waves wear the character down with the aggregate damage model.
##
## The last enemy of every Area Boss zone is the boss: 30 s DPS check, hit-by-hit
## attacks, evasion reduced by Exposure (clicks never miss) and, until the account
## first defeats that boss, a barrier to click down.
##
## Any defeat (death, timer, barrier) sends the character to the previous zone with
## full life and turns auto-advance off; [method challenge_boss] retries the boss.
##
## Large time jumps use [method advance_aggregate]: a running boss fight is resolved
## step by step and the rest of the time farms the current zone without advancing,
## the same model the offline calculator will use.

## An enemy died. [param index] is 0-based within the zone.
signal enemy_killed(zone: int, index: int)
## The current zone changed (advance, retreat or manual travel).
signal zone_changed(zone: int)
## An Area Boss fight started.
signal boss_started(zone: int)
## The boss raised its barrier (until the account first defeats that boss).
signal boss_barrier_raised(zone: int)
## The barrier was clicked down in time.
signal boss_barrier_broken(zone: int)
## The Area Boss of [param zone] was defeated.
signal boss_defeated(zone: int)
## The character lost in [param zone] ([enum DefeatReason]) and retreated.
signal defeated(zone: int, reason: DefeatReason)
## Enemies killed by an aggregate jump in [param zone] (no per-kill signal there).
signal enemies_farmed(zone: int, standard_kills: int, miniboss_kills: int)

enum DefeatReason { DEATH, TIMER, BARRIER }

## Tolerance for float accumulation when comparing times.
const TIME_EPSILON: float = 1e-6
## Safety bound on kills resolved inside one fixed step.
const MAX_KILLS_PER_STEP: int = 1000
## Safety bound on deaths resolved inside one aggregate jump.
const MAX_AGGREGATE_DEATHS: int = 100

## Ordered node ids for automatic rank purchase after each kill; empty disables it.
var auto_assign_template: Array[StringName] = []

var _params: BalanceParams
var _curve: ZoneCurve
var _tree: PassiveTree
var _stats: CharacterStats
var _defense: DefenseModel
var _rng: RngStreams
var _state: RunState
var _account: AccountState
var _boss: BossFight
var _step_accumulator: float = 0.0
## Kills counted by the aggregate farming that is in progress.
var _farmed_standard: int = 0
var _farmed_miniboss: int = 0


func _init(
	params: BalanceParams,
	curve: ZoneCurve,
	tree: PassiveTree,
	stats: CharacterStats,
	defense: DefenseModel,
	rng: RngStreams
) -> void:
	_params = params
	_curve = curve
	_tree = tree
	_stats = stats
	_defense = defense
	_rng = rng


## Attaches the run and account to simulate. A saved boss fight restarts from full
## life; an invalid enemy index respawns the zone.
func set_state(state: RunState, account: AccountState) -> void:
	_state = state
	_account = account
	_step_accumulator = 0.0
	_boss = null
	if _state.kills_in_zone < 0 or _state.kills_in_zone >= enemies_to_clear():
		_state.kills_in_zone = 0
		_state.enemy_max_life = BigNumber.zero()
	if _state.enemy_max_life.is_zero() or _is_boss_slot():
		_spawn_enemy()


## Current run state.
func state() -> RunState:
	return _state


## Enemies that must die to clear the current zone (the boss included).
func enemies_to_clear() -> int:
	return _curve.enemies_per_zone()


## True when the current enemy is the zone miniboss.
func is_miniboss() -> bool:
	return (
		_curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.MINIBOSS
		and _state.kills_in_zone == _enemies() - 1
	)


## Current Area Boss fight, or null.
func boss() -> BossFight:
	return _boss


## Chance that passive attacks hit the current boss (1.0 outside boss fights).
func boss_hit_chance() -> float:
	if _boss == null:
		return 1.0
	var reduction: float = _params.get_value(&"exposure_evasion_per_stack") * _boss.exposure_stacks
	var evasion: float = _curve.boss_evasion(_state.zone) * maxf(0.0, 1.0 - reduction)
	return _stats.hit_chance(_state, evasion)


## Advances active combat by [param delta_sec] real seconds in fixed steps.
func tick(delta_sec: float) -> void:
	var step: float = _params.get_value(&"sim_tick_sec")
	_step_accumulator += maxf(delta_sec, 0.0)
	_state.elapsed_sec += maxf(delta_sec, 0.0)
	while _step_accumulator >= step:
		_step_accumulator -= step
		_step(step)


## Manual click. Never misses. On a boss it adds Exposure and, while the barrier is
## up, counts towards breaking it instead of dealing damage.
func click() -> void:
	if _boss == null:
		_state.enemy_life.sub_in_place(_stats.click_damage(_state))
		_try_kill()
		return
	_boss.add_exposure(
		_params.get_int(&"exposure_max_stacks"), _params.get_value(&"exposure_duration_sec")
	)
	if _boss.is_barrier_up():
		_boss.phase_clicks += 1
		if _boss.phase_clicks >= _params.get_int(&"boss_phase_clicks"):
			_boss.phase = BossFight.Phase.BROKEN
			boss_barrier_broken.emit(_state.zone)
		return
	_damage_boss(_stats.click_damage(_state))


## Enables or disables automatic advance to the next zone after a clear.
func set_auto_advance(enabled: bool) -> void:
	_state.auto_advance = enabled


## Travels to [param zone] (1..highest_zone). Returns false when not allowed.
func change_zone(zone: int) -> bool:
	if zone < 1 or zone > _state.highest_zone or zone == _state.zone:
		return false
	_enter_zone(zone)
	return true


## Zone of the next Area Boss from the current zone (the current one if it has one).
func next_boss_zone() -> int:
	var every: int = _params.get_int(&"area_boss_every_zones")
	return ceili(float(_state.zone) / every) * every


## Zone of the Area Boss blocking the run (the furthest zone reached is a boss zone
## whose boss has not been beaten in this run), or -1 when none is pending.
func pending_boss_zone() -> int:
	var zone: int = _state.highest_zone
	if _curve.zone_encounter(zone) == ZoneCurve.EncounterType.AREA_BOSS:
		return zone
	return -1


## True when [method challenge_boss] would start a fight.
func can_challenge_boss() -> bool:
	return _boss == null and pending_boss_zone() > 0


## "Challenge Boss": jumps straight to the fight against the pending Area Boss. The
## character keeps its current life.
func challenge_boss() -> bool:
	if not can_challenge_boss():
		return false
	_step_accumulator = 0.0
	_state.zone = pending_boss_zone()
	_state.kills_in_zone = _enemies() - 1
	_spawn_enemy()
	zone_changed.emit(_state.zone)
	return true


## Simulates [param elapsed_sec] seconds at once. A running boss fight is resolved in
## fixed steps; the rest farms the current zone (boss excluded) without advancing.
## Deaths during the jump retreat one zone and farming continues there.
func advance_aggregate(elapsed_sec: float) -> void:
	var remaining: float = maxf(elapsed_sec, 0.0)
	_state.elapsed_sec += remaining
	remaining += _step_accumulator
	_step_accumulator = 0.0
	var step: float = _params.get_value(&"sim_tick_sec")
	while _boss != null and remaining >= step:
		remaining -= step
		_step(step)
	if _boss != null:
		_step_accumulator = remaining
		return
	for _i: int in MAX_AGGREGATE_DEATHS:
		if remaining <= 0.0:
			break
		if _state.zone == 1 and _defense.wave_net_loss_fraction(_state) > 0.0:
			break
		remaining = _aggregate_farm(remaining)
	# Zone 1 cannot be survived (or the death bound was hit): the character keeps
	# respawning and fighting, so the rest of the time farms without further deaths.
	if remaining > 0.0:
		_farm_rewards(remaining, _stats.passive_dps(_state))
	_auto_assign()


## Farms for up to [param available_sec]; returns the time left after a death, or 0.
func _aggregate_farm(available_sec: float) -> float:
	var loss: float = _defense.wave_net_loss_fraction(_state)
	var survive_sec: float = INF if loss <= 0.0 else _state.life_fraction / loss
	var farm_sec: float = minf(available_sec, survive_sec)
	_farm_rewards(farm_sec, _stats.passive_dps(_state))
	_state.life_fraction = clampf(_state.life_fraction - loss * farm_sec, 0.0, 1.0)
	if farm_sec >= available_sec:
		return 0.0
	_defeat(DefeatReason.DEATH)
	return available_sec - farm_sec


## Aggregated kills of the current zone: partial cycle, whole cycles, remainder.
func _farm_rewards(seconds: float, dps: BigNumber) -> void:
	if dps.is_zero() or seconds <= 0.0:
		return
	_farmed_standard = 0
	_farmed_miniboss = 0
	var zone: int = _state.zone
	var cycle_size: int = _farm_cycle_size()
	var remaining: float = _resolve_enemies(seconds, dps, cycle_size - _state.kills_in_zone)
	var cycle_sec: float = 0.0
	var reward_mult: float = 0.0
	for index: int in cycle_size:
		cycle_sec += _kill_time(_curve.enemy_life_at(_state.zone, index, _enemies()), dps)
		reward_mult += _curve.reward_multiplier(_state.zone, index, _enemies())
	var cycles: float = floorf(remaining / cycle_sec)
	if cycles > 0.0:
		var mult: float = reward_mult * cycles
		_state.xp.add_in_place(_curve.enemy_xp(_state.zone).mul_scalar_in_place(mult))
		_state.gold.add_in_place(_curve.enemy_gold(_state.zone).mul_scalar_in_place(mult))
		remaining -= cycles * cycle_sec
		for index: int in cycle_size:
			_count_farmed_kill(index, int(cycles))
	remaining = _resolve_enemies(remaining, dps, cycle_size)
	if _farmed_standard + _farmed_miniboss > 0:
		enemies_farmed.emit(zone, _farmed_standard, _farmed_miniboss)
	_state.enemy_alive_sec += remaining
	_state.enemy_life.sub_in_place(dps.mul_scalar(remaining))
	if _state.enemy_life.is_negative():
		_state.enemy_life = BigNumber.zero()


## Enemies farmed per cycle without player input: the boss is never fought passively.
func _farm_cycle_size() -> int:
	if _curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.AREA_BOSS:
		return _enemies() - 1
	return _enemies()


## Advances one fixed step. Time left over after a kill carries to the next enemy, so
## the step size never slows the kill rate down.
func _step(step: float) -> void:
	if _boss != null:
		_boss_step(step)
		return
	if not _apply_wave_damage(step):
		return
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
		if _boss != null:
			_boss_step(remaining)
			return
	_step_accumulator += remaining


## Waves wear the character down (aggregate model). Returns false on death.
func _apply_wave_damage(seconds: float) -> bool:
	var loss: float = _defense.wave_net_loss_fraction(_state) * seconds
	_state.life_fraction = minf(_state.life_fraction - loss, 1.0)
	if _state.life_fraction > 0.0:
		return true
	_defeat(DefeatReason.DEATH)
	return false


func _boss_step(seconds: float) -> void:
	_boss.decay_exposure(seconds)
	_boss.attack_timer -= seconds
	while _boss.attack_timer <= TIME_EPSILON:
		_boss.attack_timer += _params.get_value(&"boss_attack_interval_sec")
		var blocked: bool = _rng.stream(RngStreams.COMBAT).randf() < _stats.block_chance(_state)
		_state.life_fraction -= _defense.boss_hit_fraction(_state, blocked)
		if _state.life_fraction <= 0.0:
			_defeat(DefeatReason.DEATH)
			return
	_state.life_fraction = minf(
		_state.life_fraction + _stats.life_regen_fraction(_state) * seconds, 1.0
	)
	if _boss.is_barrier_up():
		_boss.phase_time_left -= seconds
		if _boss.phase_time_left <= TIME_EPSILON:
			_defeat(DefeatReason.BARRIER)
		return
	# Passive attacks use the expected value of the hit chance (deterministic).
	var dps: BigNumber = _stats.passive_dps(_state).mul_scalar_in_place(boss_hit_chance())
	var kill_sec: float = INF if dps.is_zero() else _state.enemy_life.div(dps).to_float()
	var fight_sec: float = minf(seconds, kill_sec)
	_boss.time_left -= fight_sec
	var damage: BigNumber = dps.mul_scalar(fight_sec)
	if kill_sec <= seconds:
		damage = _state.enemy_life.copy()  # exact kill, no float residue
	_damage_boss(damage)
	if _boss == null:
		_step_accumulator += seconds - fight_sec
	elif _boss.time_left <= TIME_EPSILON:
		_defeat(DefeatReason.TIMER)


## Applies [param damage] to the boss: raises the barrier at its threshold on the
## fights before the account's first victory and finishes the fight at zero life.
func _damage_boss(damage: BigNumber) -> void:
	_state.enemy_life.sub_in_place(damage)
	if _boss.phase == BossFight.Phase.PENDING:
		var threshold: BigNumber = _state.enemy_max_life.mul_scalar(
			_params.get_value(&"boss_phase_life_fraction")
		)
		if _state.enemy_life.lte(threshold):
			_state.enemy_life = threshold
			_boss.phase = BossFight.Phase.ACTIVE
			_boss.phase_time_left = _params.get_value(&"boss_phase_time_sec")
			_boss.phase_clicks = 0
			boss_barrier_raised.emit(_state.zone)
			return
	if _state.enemy_life.is_negative() or _state.enemy_life.is_zero():
		_state.enemy_life = BigNumber.zero()
		_on_enemy_killed()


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
## Enemies killed here farm the current zone (no zone advance, no boss).
func _resolve_enemies(available_sec: float, dps: BigNumber, max_kills: int) -> float:
	var remaining: float = available_sec
	for _i: int in max_kills:
		var needed: float = _time_to_kill(dps)
		if needed > remaining + TIME_EPSILON:
			break
		remaining = maxf(remaining - needed, 0.0)
		_grant_rewards()
		_count_farmed_kill(_state.kills_in_zone, 1)
		_state.kills_in_zone += 1
		if _state.kills_in_zone >= _farm_cycle_size():
			_state.kills_in_zone = 0
			_record_clear(false)
		_spawn_enemy()
	return remaining


func _count_farmed_kill(index: int, count: int) -> void:
	var is_miniboss_zone: bool = (
		_curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.MINIBOSS
	)
	if is_miniboss_zone and index == _enemies() - 1:
		_farmed_miniboss += count
	else:
		_farmed_standard += count


func _kill_time(life: BigNumber, dps: BigNumber) -> float:
	return maxf(_params.get_value(&"min_time_per_enemy_sec"), life.div(dps).to_float())


func _on_enemy_killed() -> void:
	var index: int = _state.kills_in_zone
	var was_boss: bool = _boss != null
	_boss = null
	_grant_rewards()
	_state.kills_in_zone += 1
	enemy_killed.emit(_state.zone, index)
	if was_boss:
		if not _state.zone in _account.defeated_boss_zones:
			_account.defeated_boss_zones.append(_state.zone)
		boss_defeated.emit(_state.zone)
	_auto_assign()
	if _state.kills_in_zone < enemies_to_clear():
		_spawn_enemy()
		return
	_record_clear(was_boss)
	if _state.auto_advance:
		_enter_zone(_state.zone + 1)
	else:
		_state.kills_in_zone = 0
		_spawn_enemy()


## Unlocks the next zone. An Area Boss zone is only cleared by defeating its boss
## ([param boss_killed]).
func _record_clear(boss_killed: bool) -> void:
	var is_boss_zone: bool = _curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.AREA_BOSS
	if not is_boss_zone or boss_killed:
		_state.highest_zone = maxi(_state.highest_zone, _state.zone + 1)


## Retreats one zone with full life and auto-advance off (GDD Survival §6).
func _defeat(reason: DefeatReason) -> void:
	var zone: int = _state.zone
	_boss = null
	_state.life_fraction = 1.0
	_state.auto_advance = false
	defeated.emit(zone, reason)
	_enter_zone(maxi(1, zone - 1))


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


func _is_boss_slot() -> bool:
	return (
		_curve.zone_encounter(_state.zone) == ZoneCurve.EncounterType.AREA_BOSS
		and _state.kills_in_zone == _enemies() - 1
	)


func _spawn_enemy() -> void:
	_state.enemy_max_life = _curve.enemy_life_at(_state.zone, _state.kills_in_zone, _enemies())
	_state.enemy_life = _state.enemy_max_life.copy()
	_state.enemy_alive_sec = 0.0
	_boss = null
	if _is_boss_slot():
		_boss = BossFight.start(
			_params.get_value(&"area_boss_timer_sec"),
			_params.get_value(&"boss_attack_interval_sec"),
			not _state.zone in _account.defeated_boss_zones
		)
		boss_started.emit(_state.zone)


func _enemies() -> int:
	return _curve.enemies_per_zone()
