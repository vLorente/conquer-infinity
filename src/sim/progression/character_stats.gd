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
