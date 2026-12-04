class_name ZoneCurve
extends RefCounted
## Per-zone enemy scaling (GDD Progression §2.1–2.3).
##
## Life, XP and gold grow exponentially per zone with a different growth rate in each
## tier: value(z) = base · g_t1^(min(z, T1) − 1) · g_t2^(max(0, z − T1)).

enum EncounterType { STANDARD, MINIBOSS, AREA_BOSS }

const MINIBOSS_EVERY: int = 10
const AREA_BOSS_EVERY: int = 50

var _params: BalanceParams


func _init(params: BalanceParams) -> void:
	_params = params


## Encounter type of the last enemy of [param zone].
static func zone_encounter(zone: int) -> EncounterType:
	if zone % AREA_BOSS_EVERY == 0:
		return EncounterType.AREA_BOSS
	if zone % MINIBOSS_EVERY == 0:
		return EncounterType.MINIBOSS
	return EncounterType.STANDARD


## Life of a standard enemy in [param zone].
func enemy_life(zone: int) -> BigNumber:
	return _tiered(zone, &"enemy_life_base", &"enemy_life_growth_t1", &"enemy_life_growth_t2")


## Life of the enemy number [param index] (0-based) of [param zone], including the
## miniboss multiplier for the last enemy of every 10th zone.
func enemy_life_at(zone: int, index: int, enemies_in_zone: int) -> BigNumber:
	var life: BigNumber = enemy_life(zone)
	if index == enemies_in_zone - 1 and zone_encounter(zone) == EncounterType.MINIBOSS:
		life.mul_scalar_in_place(_params.get_value(&"miniboss_life_mult"))
	return life


## XP granted by a standard enemy of [param zone].
func enemy_xp(zone: int) -> BigNumber:
	return _tiered(zone, &"xp_base", &"xp_growth_t1", &"xp_growth_t2")


## Gold granted by a standard enemy of [param zone] (life / gold_divisor).
func enemy_gold(zone: int) -> BigNumber:
	return enemy_life(zone).mul_scalar(1.0 / _params.get_value(&"gold_divisor"))


## Reward multiplier of enemy [param index]: minibosses give their life multiplier.
func reward_multiplier(zone: int, index: int, enemies_in_zone: int) -> float:
	if index == enemies_in_zone - 1 and zone_encounter(zone) == EncounterType.MINIBOSS:
		return _params.get_value(&"miniboss_life_mult")
	return 1.0


## Weapon damage of an item of [param item_level] (same tiered growth, weapon rates).
func weapon_damage(item_level: int) -> BigNumber:
	return _tiered(item_level, &"weapon_damage_base", &"weapon_growth_t1", &"weapon_growth_t2")


## Number of enemies to defeat in a zone (Embestida arrives in M6).
func enemies_per_zone() -> int:
	return _params.get_int(&"enemies_per_zone")


func _tiered(level: int, base_key: StringName, t1_key: StringName, t2_key: StringName) -> BigNumber:
	var tier1_end: int = _params.get_int(&"tier1_end_zone")
	var clamped: int = maxi(level, 1)
	var t1_steps: int = mini(clamped, tier1_end) - 1
	var t2_steps: int = maxi(0, clamped - tier1_end)
	var value: BigNumber = BigNumber.from_float(_params.get_value(base_key))
	value.mul_in_place(BigNumber.from_float(_params.get_value(t1_key)).pow_float(t1_steps))
	if t2_steps > 0:
		value.mul_in_place(BigNumber.from_float(_params.get_value(t2_key)).pow_float(t2_steps))
	return value
