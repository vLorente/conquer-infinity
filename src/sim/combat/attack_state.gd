class_name AttackState
extends RefCounted
## Runtime state of the Warrior's automatic attack (GDD Classes §2): Rage, Frenzy,
## the timer to the next hit and the Bleed stacks on the current enemy, plus the
## timers and stacks of the Unique effects (GDD Loot §8.7).
##
## Not saved: a loaded game starts with an empty Rage bar and no Bleed. [WaveCombat]
## owns it and drives it hit by hit.

## Seconds until the next automatic hit.
var attack_timer: float = 0.0
## Rage gathered towards the next Frenzy (0 while Frenzy lasts).
var rage: float = 0.0
## Seconds of Frenzy left (0 when not in Frenzy).
var frenzy_left: float = 0.0
## Duration of the current Frenzy, for the draining bar.
var frenzy_duration: float = 0.0
## Damage per second of each Bleed stack on the current enemy, oldest first.
var bleed_dps: Array[BigNumber] = []
## Seconds left of each Bleed stack, parallel to [member bleed_dps].
var bleed_left: PackedFloat64Array = PackedFloat64Array()
## Blind Fury Helm: seconds until the next shockwave during Frenzy.
var shockwave_timer: float = 0.0
## Relentless Charge Greaves: seconds left of the attack speed bonus.
var charge_left: float = 0.0
## Compulsive Hammer's Edge: damage stacks and the seconds they have left.
var hammer_stacks: int = 0
var hammer_left: float = 0.0
## Frenzied Click Gauntlets: times of the recent boss clicks, oldest first.
var click_times: PackedFloat64Array = PackedFloat64Array()


## True while Frenzy lasts.
func is_frenzied() -> bool:
	return frenzy_left > 0.0


## Rage shown in the bar: the gathered Rage, or the draining full bar during Frenzy.
func displayed_rage(max_rage: float) -> float:
	if is_frenzied() and frenzy_duration > 0.0:
		return max_rage * frenzy_left / frenzy_duration
	return minf(rage, max_rage)


## Adds [param amount] of Rage outside Frenzy. When the bar fills, Frenzy starts for
## [param duration] seconds and the bar empties. Returns true when Frenzy started.
func gain_rage(amount: float, max_rage: float, duration: float) -> bool:
	if is_frenzied() or amount <= 0.0:
		return false
	rage += amount
	if rage < max_rage or duration <= 0.0:
		return false
	rage = 0.0
	frenzy_left = duration
	frenzy_duration = duration
	return true


## Advances Frenzy by [param seconds]. Returns true when Frenzy ended.
func advance_frenzy(seconds: float) -> bool:
	if not is_frenzied():
		return false
	frenzy_left -= seconds
	if frenzy_left > 1e-9:
		return false
	frenzy_left = 0.0
	return true


## Number of Bleed stacks on the current enemy.
func bleed_stacks() -> int:
	return bleed_dps.size()


## Adds a Bleed stack of [param dps] for [param duration] seconds. With
## [param max_stacks] stacks already active, the oldest one is replaced.
func add_bleed(dps: BigNumber, duration: float, max_stacks: int) -> void:
	if max_stacks <= 0 or duration <= 0.0:
		return
	while bleed_dps.size() >= max_stacks:
		bleed_dps.remove_at(0)
		bleed_left.remove_at(0)
	bleed_dps.append(dps.copy())
	bleed_left.append(duration)


## Total Bleed damage per second on the current enemy.
func bleed_total() -> BigNumber:
	var total: BigNumber = BigNumber.zero()
	for dps: BigNumber in bleed_dps:
		total.add_in_place(dps)
	return total


## Seconds until the next Bleed stack expires (INF without stacks).
func next_bleed_expiry() -> float:
	var soonest: float = INF
	for left: float in bleed_left:
		soonest = minf(soonest, left)
	return soonest


## Ages every Bleed stack by [param seconds] and drops the expired ones.
func advance_bleeds(seconds: float) -> void:
	for index: int in range(bleed_left.size() - 1, -1, -1):
		bleed_left[index] -= seconds
		if bleed_left[index] <= 1e-9:
			bleed_dps.remove_at(index)
			bleed_left.remove_at(index)


## Removes every Bleed stack (the enemy died or changed).
func clear_bleeds() -> void:
	bleed_dps.clear()
	bleed_left.clear()


## Adds a Compulsive Hammer's Edge stack (up to [param max_stacks]) and renews every
## stack to [param duration] seconds.
func add_hammer_stack(max_stacks: int, duration: float) -> void:
	hammer_stacks = mini(hammer_stacks + 1, maxi(max_stacks, 0))
	hammer_left = duration if hammer_stacks > 0 else 0.0


## Ages the Compulsive Hammer's Edge stacks by [param seconds]; they all expire together.
func advance_hammer(seconds: float) -> void:
	if hammer_stacks <= 0:
		return
	hammer_left -= seconds
	if hammer_left <= 1e-9:
		hammer_stacks = 0
		hammer_left = 0.0


## Records a boss click at [param time] for the Frenzied Click Gauntlets. Returns true
## when it is the [param needed]-th click within [param window] seconds; the count
## then starts again.
func record_click(time: float, window: float, needed: int) -> bool:
	click_times.append(time)
	while not click_times.is_empty() and time - click_times[0] >= window:
		click_times.remove_at(0)
	if click_times.size() < needed:
		return false
	click_times.clear()
	return true


## Ages the shockwave and charge timers by [param seconds]. Returns true when the
## charge bonus ended during this time.
func advance_unique_timers(seconds: float) -> bool:
	if is_frenzied():
		shockwave_timer = maxf(shockwave_timer - seconds, 0.0)
	if charge_left <= 0.0:
		return false
	charge_left -= seconds
	if charge_left > 1e-9:
		return false
	charge_left = 0.0
	return true


## Clears the Unique timers and stacks (shockwave, charge, hammer, recent clicks).
func clear_unique_timers() -> void:
	shockwave_timer = 0.0
	charge_left = 0.0
	hammer_stacks = 0
	hammer_left = 0.0
	click_times.clear()


## Back to an empty bar, no Frenzy, no Bleed, no Unique stacks and a hit ready.
func reset() -> void:
	attack_timer = 0.0
	rage = 0.0
	frenzy_left = 0.0
	frenzy_duration = 0.0
	clear_bleeds()
	clear_unique_timers()
