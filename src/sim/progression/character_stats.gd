class_name CharacterStats
extends RefCounted
## Offensive stats of the character derived from gear and passive tree.
##
## A run starts with no automatic attack: every hit comes from manual clicks until
## the first rank of the passive tree is assigned (GDD Core Loop §2.1).
## - Click damage = weapon damage · (1 + click%).
## - Passive DPS = weapon damage · Rage/Frenzy multiplier · (1 + damage%) · (1 + speed%),
##   or 0 while no rank has been assigned in the run.
##
## Until loot exists (M4) the weapon is a placeholder whose iLvl trails the current
## zone by placeholder_gear_lag_zones, as in the balance sheet model.

var _params: BalanceParams
var _curve: ZoneCurve
var _tree: PassiveTree


func _init(params: BalanceParams, curve: ZoneCurve, tree: PassiveTree) -> void:
	_params = params
	_curve = curve
	_tree = tree


## iLvl of the placeholder weapon for the current zone.
func placeholder_weapon_level(state: RunState) -> int:
	return maxi(1, state.zone - _params.get_int(&"placeholder_gear_lag_zones"))


## True once the automatic attack is active (any passive rank assigned this run).
func has_auto_attack(state: RunState) -> bool:
	return state.total_ranks > 0


## Damage of the equipped (placeholder) weapon.
func weapon_damage(state: RunState) -> BigNumber:
	return _curve.weapon_damage(placeholder_weapon_level(state))


## Passive damage per second; zero before the first passive rank.
func passive_dps(state: RunState) -> BigNumber:
	if not has_auto_attack(state):
		return BigNumber.zero()
	var multiplier: float = (
		_params.get_value(&"rage_frenzy_mult")
		* (1.0 + _tree.stat_total(state, &"damage_pct"))
		* (1.0 + _tree.stat_total(state, &"attack_speed_pct"))
	)
	return weapon_damage(state).mul_scalar_in_place(multiplier)


## Damage of one manual click: a weapon hit boosted by click%.
func click_damage(state: RunState) -> BigNumber:
	return weapon_damage(state).mul_scalar_in_place(1.0 + _tree.stat_total(state, &"click_pct"))


## iLvl of the placeholder defensive bases for the current zone (until M4).
func placeholder_defense_level(state: RunState) -> int:
	return maxi(1, state.zone - _params.get_int(&"placeholder_defense_lag_zones"))


## Maximum life of the character.
func max_life(state: RunState) -> BigNumber:
	return _curve.defense_life(placeholder_defense_level(state))


## Armor of the character.
func armor(state: RunState) -> BigNumber:
	return _curve.defense_armor(placeholder_defense_level(state))


## Block chance, capped (GDD Survival §3).
func block_chance(_state: RunState) -> float:
	return minf(_params.get_value(&"block_chance"), _params.get_value(&"block_max_chance"))


## Life regenerated per second as a fraction of maximum life.
func life_regen_fraction(_state: RunState) -> float:
	return _params.get_value(&"life_regen_fraction")


## Life regenerated per second.
func life_regen(state: RunState) -> BigNumber:
	return max_life(state).mul_scalar_in_place(life_regen_fraction(state))


## Accuracy of the character (GDD Survival §7: grows with the level).
func accuracy(state: RunState) -> float:
	return _params.get_value(&"accuracy_per_level") * maxi(state.level(), 1)


## Chance that passive attacks hit a boss with [param evasion] (clicks never miss).
func hit_chance(state: RunState, evasion: float) -> float:
	var acc: float = accuracy(state)
	var denominator: float = acc + _params.get_value(&"accuracy_k") * maxf(evasion, 0.0)
	var chance: float = 1.0 if denominator <= 0.0 else acc / denominator
	return clampf(chance, _params.get_value(&"min_hit_chance"), 1.0)
