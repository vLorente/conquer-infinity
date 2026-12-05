class_name DefenseModel
extends RefCounted
## Resolves enemy damage against the player's defensive layers (GDD Survival §3–5).
##
## Order: Block (chance, reduces the hit) → Armor (reduction depends on hit size) →
## Life. Evasion and Energy Shield have no source for the Warrior slice yet.
## Waves and minibosses use the aggregate model (expected values per second);
## Area Bosses resolve hit by hit with a block roll from the combat RNG stream.

var _params: BalanceParams
var _curve: ZoneCurve
var _stats: CharacterStats


func _init(params: BalanceParams, curve: ZoneCurve, stats: CharacterStats) -> void:
	_params = params
	_curve = curve
	_stats = stats


## Armor reduction against one hit: armor / (armor + factor · hit), capped.
func armor_reduction(state: RunState, hit: BigNumber) -> float:
	var armor: BigNumber = _stats.armor(state)
	var weighted_hit: BigNumber = hit.mul_scalar(_params.get_value(&"armor_hit_factor"))
	var denominator: BigNumber = armor.add(weighted_hit)
	if denominator.is_zero():
		return 0.0
	return minf(armor.div(denominator).to_float(), _params.get_value(&"armor_max_reduction"))


## Expected damage per second taken from the standard enemies of the current zone.
func wave_incoming_dps(state: RunState) -> BigNumber:
	var hit: BigNumber = _curve.wave_hit(state.zone)
	var block_factor: float = (
		1.0 - _stats.block_chance(state) * _params.get_value(&"block_reduction")
	)
	var factor: float = block_factor * (1.0 - armor_reduction(state, hit))
	return _curve.enemy_dps(state.zone).mul_scalar_in_place(factor)


## log10 of the raw damage per second of the current zone's enemies.
func enemy_dps_log10(state: RunState) -> float:
	return _curve.enemy_dps(state.zone).log10()


## Life fraction lost per second in the current zone after regeneration
## (negative when the character out-heals the waves).
func wave_net_loss_fraction(state: RunState) -> float:
	var max_life: BigNumber = _stats.max_life(state)
	var incoming: float = wave_incoming_dps(state).div(max_life).to_float()
	return incoming - _stats.life_regen_fraction(state)


## Damage of one Area Boss hit after block ([param blocked]) and armor.
func boss_hit_damage(state: RunState, blocked: bool) -> BigNumber:
	var hit: BigNumber = _curve.boss_hit(state.zone)
	var factor: float = 1.0 - armor_reduction(state, hit)
	if blocked:
		factor *= 1.0 - _params.get_value(&"block_reduction")
	return hit.mul_scalar_in_place(factor)


## Same hit as a fraction of the character's maximum life.
func boss_hit_fraction(state: RunState, blocked: bool) -> float:
	return boss_hit_damage(state, blocked).div(_stats.max_life(state)).to_float()
