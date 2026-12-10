class_name WaveCombat
extends RefCounted
## Zone combat: waves, minibosses and Area Bosses (GDD Core Loop §2–5, Survival §5–7).
##
## Active play runs in fixed steps of sim_tick_sec. Every standard enemy lives at
## least min_time_per_enemy_sec (the speed ceiling of the balance model) and the
## waves wear the character down with the aggregate damage model.
##
## The automatic attack lands discrete hits (GDD Classes §2): each hit builds Rage
## towards Frenzy, may crit and crits apply Bleed. The damage left over by the hit
## that kills a wave enemy carries to the next one, so on average discrete hits
## match the continuous model of the aggregate jumps.
##
## The last enemy of every Area Boss zone is the boss: 30 s DPS check, hit-by-hit
## attacks, evasion reduced by Exposure (clicks never miss) and, until the account
## first defeats that boss, a barrier to click down.
##
## Equipped Uniques (GDD Loot §8.7) add timed and per-target effects here:
## shockwaves during Frenzy, Rage back when Frenzy ends, the charge after entering a
## zone, stacks from boss clicks, click explosions and the bonuses against bleeding
## enemies and Area Bosses at low life.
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
## An automatic hit or a click ([param from_click]) dealt [param damage].
signal damage_dealt(damage: BigNumber, critical: bool, from_click: bool)
## Frenzy started for [param duration_sec] seconds.
signal frenzy_started(duration_sec: float)
## Frenzy ended.
signal frenzy_ended
## A Bleed stack was applied; the current enemy now has [param stacks] stacks.
signal bleed_applied(stacks: int)

enum DefeatReason { DEATH, TIMER, BARRIER }

## Tolerance for float accumulation when comparing times.
const TIME_EPSILON: float = 1e-6
## Safety bound on events (hits, kills, expiries) resolved inside one fixed step.
const MAX_EVENTS_PER_STEP: int = 1000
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
var _attack: AttackState = AttackState.new()
## Damage left over by the hit that emptied the current wave enemy, for the next one.
var _overkill: BigNumber = BigNumber.zero()
## Boss life below which the Executioner Talisman applies (set when a boss spawns).
var _executioner_threshold: BigNumber = BigNumber.zero()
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
	_attack.reset()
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


## Automatic attack state (Rage, Frenzy, Bleed). Read only: for the UI and tests.
func attack_state() -> AttackState:
	return _attack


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


## Manual click. Never misses and may crit. On a boss it adds Exposure, adds Crushing
## Blow damage and, while the barrier is up, counts towards breaking it instead of
## dealing damage. Boss clicks also feed the click Uniques (stacks and explosions).
func click() -> void:
	if _boss == null:
		_state.enemy_life.sub_in_place(_click_hit(false))
		_try_kill()
		return
	_boss.add_exposure(
		_params.get_int(&"exposure_max_stacks"), _params.get_value(&"exposure_duration_sec")
	)
	var explodes: bool = _record_boss_click()
	if _boss.is_barrier_up():
		_add_hammer_stack()
		_boss.phase_clicks += 1
		if _boss.phase_clicks >= _params.get_int(&"boss_phase_clicks"):
			_boss.phase = BossFight.Phase.BROKEN
			boss_barrier_broken.emit(_state.zone)
		return
	_damage_boss(_click_hit(true))
	if explodes and _boss != null and not _boss.is_barrier_up():
		_damage_boss(_click_explosion())
	_add_hammer_stack()


## Compulsive Hammer's Edge: a boss click adds a stack and renews them all.
func _add_hammer_stack() -> void:
	if _stats.has_unique_effect(&"compulsive_hammer_edge"):
		_attack.add_hammer_stack(
			_params.get_int(&"unique_hammer_max_stacks"),
			_params.get_value(&"unique_hammer_duration_sec")
		)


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
	_start_charge()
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
	_attack.clear_bleeds()
	for _i: int in MAX_AGGREGATE_DEATHS:
		if remaining <= 0.0:
			break
		if _state.zone == 1 and _defense.wave_net_loss_fraction(_state) > 0.0:
			break
		remaining = _aggregate_farm(remaining)
	# Zone 1 cannot be survived (or the death bound was hit): the character keeps
	# respawning and fighting, so the rest of the time farms without further deaths.
	if remaining > 0.0:
		_farm_rewards(remaining)
	# The jump outlasts every Unique timer, including a charge started by a death.
	_attack.clear_unique_timers()
	_auto_assign()


## Farms for up to [param available_sec]; returns the time left after a death, or 0.
func _aggregate_farm(available_sec: float) -> float:
	var loss: float = _defense.wave_net_loss_fraction(_state)
	var survive_sec: float = INF if loss <= 0.0 else _state.life_fraction / loss
	var farm_sec: float = minf(available_sec, survive_sec)
	_farm_rewards(farm_sec)
	_state.life_fraction = clampf(_state.life_fraction - loss * farm_sec, 0.0, 1.0)
	if farm_sec >= available_sec:
		return 0.0
	_defeat(DefeatReason.DEATH)
	return available_sec - farm_sec


## Aggregated kills of the current zone: partial cycle, whole cycles, remainder.
## Kill times use the expected value of Frenzy, crits and Bleed.
func _farm_rewards(seconds: float) -> void:
	if seconds <= 0.0 or _stats.passive_dps(_state).is_zero():
		return
	_farmed_standard = 0
	_farmed_miniboss = 0
	var zone: int = _state.zone
	var cycle_size: int = _farm_cycle_size()
	var remaining: float = _resolve_enemies(seconds, cycle_size - _state.kills_in_zone)
	var cycle_sec: float = 0.0
	var reward_mult: float = 0.0
	for index: int in cycle_size:
		cycle_sec += _kill_time(_curve.enemy_life_at(_state.zone, index, _enemies()))
		reward_mult += _curve.reward_multiplier(_state.zone, index, _enemies())
	var cycles: float = floorf(remaining / cycle_sec)
	if cycles > 0.0:
		var mult: float = reward_mult * cycles
		_state.xp.add_in_place(_curve.enemy_xp(_state.zone).mul_scalar_in_place(mult))
		_state.gold.add_in_place(_curve.enemy_gold(_state.zone).mul_scalar_in_place(mult))
		remaining -= cycles * cycle_sec
		for index: int in cycle_size:
			_count_farmed_kill(index, int(cycles))
	remaining = _resolve_enemies(remaining, cycle_size)
	if _farmed_standard + _farmed_miniboss > 0:
		enemies_farmed.emit(zone, _farmed_standard, _farmed_miniboss)
	_state.enemy_alive_sec += remaining
	_state.enemy_life.sub_in_place(
		_stats.expected_direct_dps(_state).mul_scalar_in_place(remaining)
	)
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
	var received: float = step / _params.get_value(&"wave_hit_interval_sec")
	_gain_rage(_stats.rage_per_hit_received(_state) * received)
	var remaining: float = step
	for _i: int in MAX_EVENTS_PER_STEP:
		if remaining <= TIME_EPSILON:
			return
		remaining = maxf(remaining - _wave_event(remaining), 0.0)
		if _boss != null:
			_boss_step(remaining)
			return
	_step_accumulator += remaining


## Advances the wave fight to its next event (hit, end of Frenzy, Bleed expiry or
## kill) within [param available] seconds. Returns the seconds used.
func _wave_event(available: float) -> float:
	var auto: bool = _stats.has_auto_attack(_state)
	var dt: float = _time_to_next_event(available, auto)
	var bleed: BigNumber = _attack.bleed_total().mul_scalar_in_place(_target_mult(false))
	var alive: bool = _is_alive()
	var bleed_kills: bool = false
	if not alive:
		var wait: float = _params.get_value(&"min_time_per_enemy_sec") - _state.enemy_alive_sec
		dt = minf(dt, maxf(wait, 0.0))
	elif not bleed.is_zero():
		var bleed_sec: float = _state.enemy_life.div(bleed).to_float()
		if bleed_sec <= dt:
			dt = maxf(bleed_sec, 0.0)
			bleed_kills = true
	_state.enemy_alive_sec += dt
	if bleed_kills:
		_state.enemy_life = BigNumber.zero()
	elif alive and not bleed.is_zero():
		_state.enemy_life.sub_in_place(bleed.mul_scalar(dt))
	_age_attack(dt)
	var was_frenzied: bool = _attack.is_frenzied()
	if _shockwave_due():
		_attack.shockwave_timer += _stats.shockwave_interval()
		_damage_wave(_shockwave_damage(false))
	if auto and _attack.attack_timer <= TIME_EPSILON:
		_attack.attack_timer += _attack_interval()
		_wave_hit()
	if was_frenzied:
		_advance_frenzy(dt)
	_finish_wave_enemy()
	return dt


## One automatic hit on a wave enemy.
func _wave_hit() -> void:
	if _is_alive():
		_damage_wave(_roll_hit(false))
	_gain_rage(_stats.rage_per_hit_dealt(_state))


## Damages the wave enemy. Damage that lands while an emptied enemy waits for the
## minimum time is lost, like the continuous model's damage in that wait.
func _damage_wave(damage: BigNumber) -> void:
	if not _is_alive():
		return
	_state.enemy_life.sub_in_place(damage)
	if _state.enemy_life.is_negative():
		_overkill = _state.enemy_life.negated()
		_state.enemy_life = BigNumber.zero()


## Kills the wave enemy once its life is gone and it lived the minimum time. The
## overkill of the hit that emptied it damages the next enemy (up to its life).
func _finish_wave_enemy() -> void:
	if _is_alive():
		return
	_state.enemy_life = BigNumber.zero()
	var min_time: float = _params.get_value(&"min_time_per_enemy_sec")
	if _state.enemy_alive_sec + TIME_EPSILON < min_time:
		return
	var overkill: BigNumber = _overkill
	_overkill = BigNumber.zero()
	_on_enemy_killed()
	if _boss == null and not overkill.is_zero():
		_state.enemy_life.sub_in_place(overkill)
		if _state.enemy_life.is_negative():
			_state.enemy_life = BigNumber.zero()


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
		_gain_rage(_stats.rage_per_hit_received(_state))
	_state.life_fraction = minf(
		_state.life_fraction + _stats.life_regen_fraction(_state) * seconds, 1.0
	)
	if _boss.is_barrier_up():
		_advance_attack(seconds)
		_boss.phase_time_left -= seconds
		if _boss.phase_time_left <= TIME_EPSILON:
			_defeat(DefeatReason.BARRIER)
		return
	var remaining: float = seconds
	for _i: int in MAX_EVENTS_PER_STEP:
		if remaining <= TIME_EPSILON:
			break
		remaining = maxf(remaining - _boss_event(remaining), 0.0)
		if _boss == null:
			_step_accumulator += remaining
			return
		if _boss.is_barrier_up():
			return
		if _boss.time_left <= TIME_EPSILON:
			_defeat(DefeatReason.TIMER)
			return


## Advances the boss fight to its next event within [param available] seconds and
## returns the seconds used. Passive hits use the expected value of the hit chance
## (deterministic); Bleed stops exactly at the barrier threshold or the kill.
func _boss_event(available: float) -> float:
	var auto: bool = _stats.has_auto_attack(_state)
	var dt: float = minf(_time_to_next_event(available, auto), maxf(_boss.time_left, 0.0))
	var bleed: BigNumber = _attack.bleed_total().mul_scalar_in_place(_target_mult(true))
	var to_breakpoint: BigNumber = _state.enemy_life.sub(_boss_breakpoint())
	var bleed_breaks: bool = false
	if not bleed.is_zero():
		var bleed_sec: float = to_breakpoint.div(bleed).to_float()
		if bleed_sec <= dt:
			dt = maxf(bleed_sec, 0.0)
			bleed_breaks = true
	_boss.time_left -= dt
	_age_attack(dt)
	var was_frenzied: bool = _attack.is_frenzied()
	_boss_event_damage(auto, bleed, to_breakpoint, bleed_breaks, dt)
	if was_frenzied:
		_advance_frenzy(dt)
	return dt


## Damage of one boss event: Bleed, then a due shockwave, then a due automatic hit;
## stops when the fight ends or the barrier rises.
func _boss_event_damage(
	auto: bool, bleed: BigNumber, to_breakpoint: BigNumber, bleed_breaks: bool, dt: float
) -> void:
	if not bleed.is_zero():
		_damage_boss(to_breakpoint if bleed_breaks else bleed.mul_scalar(dt))
		if _boss == null or _boss.is_barrier_up():
			return
	if _shockwave_due():
		_attack.shockwave_timer += _stats.shockwave_interval()
		_damage_boss(_shockwave_damage(true))
		if _boss == null or _boss.is_barrier_up():
			return
	if auto and _attack.attack_timer <= TIME_EPSILON:
		_attack.attack_timer += _attack_interval()
		var damage: BigNumber = _roll_hit(true)
		_gain_rage(_stats.rage_per_hit_dealt(_state))
		_damage_boss(damage)


## Life at which the boss stops taking damage next: the barrier threshold before the
## account's first victory, otherwise zero.
func _boss_breakpoint() -> BigNumber:
	if _boss.phase != BossFight.Phase.PENDING:
		return BigNumber.zero()
	return _state.enemy_max_life.mul_scalar(_params.get_value(&"boss_phase_life_fraction"))


## Seconds to the next attack event within [param available]: the next hit, the end
## of Frenzy or the next Bleed expiry.
func _time_to_next_event(available: float, auto: bool) -> float:
	var dt: float = available
	if auto:
		dt = minf(dt, maxf(_attack.attack_timer, 0.0))
	if _attack.is_frenzied():
		dt = minf(dt, _attack.frenzy_left)
		if _stats.shockwave_damage_share(_state) > 0.0:
			dt = minf(dt, maxf(_attack.shockwave_timer, 0.0))
	if _attack.charge_left > 0.0:
		dt = minf(dt, _attack.charge_left)
	if _attack.hammer_stacks > 0:
		dt = minf(dt, _attack.hammer_left)
	return minf(dt, _attack.next_bleed_expiry())


## Ages the attack, Frenzy, the Unique timers and Bleed by [param seconds].
func _advance_attack(seconds: float) -> void:
	_age_attack(seconds)
	_advance_frenzy(seconds)


## Ages the attack timer, the Unique timers and Bleed by [param seconds] (not Frenzy:
## a hit due at the very end of Frenzy still lands in it, and a Frenzy that this hit
## starts is not aged). When the charge ends, the swing in progress slows back down.
func _age_attack(seconds: float) -> void:
	_attack.attack_timer = maxf(_attack.attack_timer - seconds, 0.0)
	if _attack.advance_unique_timers(seconds) and not _stats.converts_speed_to_damage():
		_attack.attack_timer *= _charge_mult()
	_attack.advance_hammer(seconds)
	_attack.advance_bleeds(seconds)


## Ages Frenzy by [param seconds]. When it ends, the swing in progress slows back down
## and the Eternal Loop Seal gives Rage back.
func _advance_frenzy(seconds: float) -> void:
	if _attack.advance_frenzy(seconds):
		_attack.attack_timer *= _stats.frenzy_speed_mult(_state)
		var refund: float = _stats.frenzy_rage_refund(_state)
		if refund > 0.0:
			_gain_rage(refund * _stats.max_rage(_state))
		frenzy_ended.emit()


## Seconds between automatic hits (Frenzy and the charge multiply the attack speed).
func _attack_interval() -> float:
	var rate: float = _stats.attack_rate(_state)
	if _attack.is_frenzied():
		rate *= _stats.frenzy_speed_mult(_state)
	if _attack.charge_left > 0.0 and not _stats.converts_speed_to_damage():
		rate *= _charge_mult()
	return INF if rate <= 0.0 else 1.0 / rate


## Attack speed multiplier of the Relentless Charge Greaves while the charge lasts.
func _charge_mult() -> float:
	return 1.0 + _params.get_value(&"unique_charge_attack_speed")


## Relentless Charge Greaves: entering a zone starts (or renews) the charge.
func _start_charge() -> void:
	var duration: float = _params.get_value(&"unique_charge_duration_sec")
	if not _stats.has_unique_effect(&"relentless_charge_greaves") or duration <= 0.0:
		return
	if _attack.charge_left <= 0.0 and not _stats.converts_speed_to_damage():
		_attack.attack_timer /= _charge_mult()
	_attack.charge_left = duration


## Damage multiplier of the current target from Uniques: Compulsive Hammer's Edge
## stacks and, on an Area Boss at low life, the Executioner Talisman.
func _target_mult(on_boss: bool) -> float:
	var mult: float = 1.0
	if _attack.hammer_stacks > 0:
		mult += _attack.hammer_stacks * _params.get_value(&"unique_hammer_damage_per_stack")
	if on_boss and _stats.has_unique_effect(&"executioner_talisman"):
		if _state.enemy_life.lt(_executioner_threshold):
			mult *= 1.0 + _params.get_value(&"unique_executioner_damage")
	return mult


## Damage multiplier against a bleeding target (Dried Blood Claws).
func _bleeding_mult() -> float:
	if _attack.bleed_stacks() <= 0:
		return 1.0
	return 1.0 + _stats.bleeding_damage_bonus(_state)


## True when a Blind Fury Helm shockwave is due.
func _shockwave_due() -> bool:
	return (
		_attack.is_frenzied()
		and _attack.shockwave_timer <= TIME_EPSILON
		and _stats.shockwave_damage_share(_state) > 0.0
	)


## Damage of one shockwave: a share of the Frenzy hit, no crit and no Bleed.
func _shockwave_damage(on_boss: bool) -> BigNumber:
	var damage: BigNumber = _stats.hit_damage(_state).mul_scalar_in_place(
		_stats.frenzy_damage_mult(_state) * _stats.shockwave_damage_share(_state)
	)
	if on_boss:
		damage.mul_scalar_in_place(boss_hit_chance())
	damage.mul_scalar_in_place(_target_mult(on_boss))
	damage_dealt.emit(damage, false, false)
	return damage


## Frenzied Click Gauntlets: records a boss click; true when it sets off an explosion.
func _record_boss_click() -> bool:
	if not _stats.has_unique_effect(&"frenzied_click_gauntlets"):
		return false
	return _attack.record_click(
		_state.elapsed_sec,
		_params.get_value(&"unique_frenzied_window_sec"),
		_params.get_int(&"unique_frenzied_clicks")
	)


## Damage of a Frenzied Click Gauntlets explosion: a multiple of the passive DPS, with
## the target bonuses of Uniques ("total damage").
func _click_explosion() -> BigNumber:
	var damage: BigNumber = _stats.passive_dps(_state).mul_scalar_in_place(
		_params.get_value(&"unique_frenzied_dps_mult") * _target_mult(true)
	)
	damage_dealt.emit(damage, false, true)
	return damage


## Damage of one automatic hit: Frenzy bonus (and the charge, when speed turns into
## damage), expected boss hit chance and a crit roll; crits apply Bleed. The target
## bonuses of Uniques apply to the hit, not to the Bleed it applies (Bleed gets them
## as it ticks).
func _roll_hit(on_boss: bool) -> BigNumber:
	var damage: BigNumber = _stats.hit_damage(_state)
	if _attack.is_frenzied():
		damage.mul_scalar_in_place(_stats.frenzy_damage_mult(_state))
	if _attack.charge_left > 0.0 and _stats.converts_speed_to_damage():
		damage.mul_scalar_in_place(_charge_mult())
	if on_boss:
		damage.mul_scalar_in_place(boss_hit_chance())
	var bonus: float = _target_mult(on_boss) * _bleeding_mult()
	var critical: bool = _roll_crit()
	if critical:
		damage.mul_scalar_in_place(_stats.crit_multiplier(_state))
		_apply_bleed(damage)
	damage.mul_scalar_in_place(bonus)
	damage_dealt.emit(damage, critical, false)
	return damage


## Damage of one click: Crushing Blow on bosses, a crit roll (crits apply Bleed) and
## Seismic Impact (Bleed and Rage on boss clicks).
func _click_hit(on_boss: bool) -> BigNumber:
	var damage: BigNumber = _stats.click_damage(_state)
	if on_boss:
		damage.add_in_place(_stats.crushing_blow_damage(_state))
	var bonus: float = _target_mult(on_boss) * _bleeding_mult()
	var critical: bool = _roll_crit()
	if critical:
		damage.mul_scalar_in_place(_stats.crit_multiplier(_state))
		_apply_bleed(damage)
	var seismic: float = _stats.seismic_impact_chance(_state)
	if on_boss and seismic > 0.0 and _rng.stream(RngStreams.COMBAT).randf() < seismic:
		_apply_bleed(damage)
		_gain_rage(_stats.seismic_impact_rage())
	damage.mul_scalar_in_place(bonus)
	damage_dealt.emit(damage, critical, true)
	return damage


func _roll_crit() -> bool:
	var chance: float = _stats.crit_chance(_state)
	return chance > 0.0 and _rng.stream(RngStreams.COMBAT).randf() < chance


## Adds a Bleed stack worth bleed_fraction of [param hit] per second.
func _apply_bleed(hit: BigNumber) -> void:
	_attack.add_bleed(
		hit.mul_scalar(_stats.bleed_fraction(_state)),
		_stats.bleed_duration(),
		_stats.bleed_max_stacks(_state)
	)
	bleed_applied.emit(_attack.bleed_stacks())


## Adds Rage. When Frenzy starts, the swing in progress speeds up with it.
func _gain_rage(amount: float) -> void:
	if _attack.gain_rage(amount, _stats.max_rage(_state), _stats.frenzy_duration(_state)):
		_attack.attack_timer /= _stats.frenzy_speed_mult(_state)
		_attack.shockwave_timer = _stats.shockwave_interval()
		frenzy_started.emit(_attack.frenzy_duration)


func _is_alive() -> bool:
	return not (_state.enemy_life.is_zero() or _state.enemy_life.is_negative())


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


## Expected seconds until the current enemy dies, honouring the minimum time.
func _expected_time_to_kill() -> float:
	var min_time: float = _params.get_value(&"min_time_per_enemy_sec") - _state.enemy_alive_sec
	return maxf(_stats.expected_kill_time(_state, _state.enemy_life, min_time), 0.0)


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
func _resolve_enemies(available_sec: float, max_kills: int) -> float:
	var remaining: float = available_sec
	for _i: int in max_kills:
		var needed: float = _expected_time_to_kill()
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


func _kill_time(life: BigNumber) -> float:
	return _stats.expected_kill_time(_state, life, _params.get_value(&"min_time_per_enemy_sec"))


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
	_start_charge()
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
	_overkill = BigNumber.zero()
	_attack.clear_bleeds()
	if _is_boss_slot():
		_executioner_threshold = _state.enemy_max_life.mul_scalar(
			_params.get_value(&"unique_executioner_life_fraction")
		)
		_boss = BossFight.start(
			_params.get_value(&"area_boss_timer_sec"),
			_params.get_value(&"boss_attack_interval_sec"),
			not _state.zone in _account.defeated_boss_zones
		)
		boss_started.emit(_state.zone)


func _enemies() -> int:
	return _curve.enemies_per_zone()
