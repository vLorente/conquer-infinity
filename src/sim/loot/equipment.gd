class_name Equipment
extends RefCounted
## Equips items and compares them by their effect on the character.
##
## The comparison score combines offence and defence: log10 of the potential passive
## DPS plus log10 of the effective life against the waves of the current zone (life
## divided by the share of wave damage that gets through block and armor).

## Minimum score gain for an automatic swap (avoids swapping equal items).
const MIN_SCORE_GAIN: float = 1e-6

var _stats: CharacterStats
var _defense: DefenseModel
var _account: AccountState


func _init(stats: CharacterStats, defense: DefenseModel, account: AccountState) -> void:
	_stats = stats
	_defense = defense
	_account = account


## Combined offence/defence score of the current equipment for [param state].
func score(state: RunState) -> float:
	var dps: BigNumber = _stats.potential_dps(state)
	var life: BigNumber = _stats.max_life(state)
	var incoming: BigNumber = _defense.wave_incoming_dps(state)
	var dps_log: float = -100.0 if dps.is_zero() else dps.log10()
	var through_log: float = 0.0
	if not incoming.is_zero():
		through_log = incoming.log10() - state_enemy_dps_log(state)
	return dps_log + life.log10() - through_log


## log10 of the raw enemy DPS of the current zone (normalises the defence term).
func state_enemy_dps_log(state: RunState) -> float:
	return _defense.enemy_dps_log10(state)


## Score change of equipping [param uid] in [param slot] (positive = better).
func score_delta(state: RunState, uid: int, slot: StringName) -> float:
	var inventory: InventoryState = _account.inventory
	var before: float = score(state)
	var previous: int = inventory.equipped.get(slot, 0)
	if not inventory.equip(uid, slot):
		return 0.0
	var after: float = score(state)
	if previous > 0:
		inventory.equip(previous, slot)
	else:
		inventory.equipped.erase(slot)
		inventory.touch()
	return after - before


## Equips [param uid] in [param slot] (manual choice).
func equip(uid: int, slot: StringName) -> bool:
	return _account.inventory.equip(uid, slot)


## Equips [param uid] in its best slot if that improves the score. Returns true when
## it was equipped.
func try_upgrade(state: RunState, uid: int) -> bool:
	var item: Item = _account.inventory.items.get(uid)
	if item == null or _account.inventory.is_equipped(uid):
		return false
	var best_slot: StringName = &""
	var best_gain: float = MIN_SCORE_GAIN
	for slot: StringName in InventoryState.slots_for_type(item.item_type):
		var gain: float = score_delta(state, uid, slot)
		if gain > best_gain:
			best_gain = gain
			best_slot = slot
	if best_slot == &"":
		return false
	return _account.inventory.equip(uid, best_slot)
