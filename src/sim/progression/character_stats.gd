class_name CharacterStats
extends RefCounted
## Offensive stats of the character derived from gear and passive tree.
##
## Passive DPS = weapon damage · Rage/Frenzy multiplier · (1 + damage%) · (1 + speed%).
## Click damage = click_base_damage + click_dps_fraction · DPS, times (1 + click%)
## (GDD Core Loop §1: the click dominates early, passive DPS takes over later).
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


## Passive damage per second.
func passive_dps(state: RunState) -> BigNumber:
	var dps: BigNumber = _curve.weapon_damage(placeholder_weapon_level(state))
	var multiplier: float = (
		_params.get_value(&"rage_frenzy_mult")
		* (1.0 + _tree.stat_total(state, &"damage_pct"))
		* (1.0 + _tree.stat_total(state, &"attack_speed_pct"))
	)
	return dps.mul_scalar_in_place(multiplier)


## Damage of one manual click.
func click_damage(state: RunState) -> BigNumber:
	var damage: BigNumber = passive_dps(state).mul_scalar_in_place(
		_params.get_value(&"click_dps_fraction")
	)
	damage.add_in_place(BigNumber.from_float(_params.get_value(&"click_base_damage")))
	return damage.mul_scalar_in_place(1.0 + _tree.stat_total(state, &"click_pct"))
