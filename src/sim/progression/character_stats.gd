class_name CharacterStats
extends RefCounted
## Character stats derived from the equipped items and the passive tree.
##
## A run starts with no automatic attack: every hit comes from manual clicks until
## the first rank of the passive tree is assigned (GDD Core Loop §1).
## - Weapon damage = weapon base at its item level + flat damage from affixes.
## - Hit damage = weapon damage · (1 + damage%) · keystone multiplier; the automatic
##   attack lands attacks_per_sec_base · (1 + speed%) hits per second.
## - Rage, Frenzy, crits and Bleed (GDD Classes §2) are resolved hit by hit by
##   [WaveCombat]; this class gives their stats and the expected values used by the
##   aggregate model (GDD Survival §5.1) and by [method potential_dps].
## - Click damage = weapon damage · (1 + click%) · keystone multiplier + passive DPS ·
##   click DPS share.
## - Life, armor and block come only from the base stats of the equipped defensive
##   pieces (GDD Loot §3), scaled by their item level.

var _params: BalanceParams
var _curve: ZoneCurve
var _tree: PassiveTree
var _bases: Dictionary[StringName, ItemBaseDef]
var _account: AccountState
## Cached gear-derived values, valid for [member _gear_revision].
var _gear_revision: int = -1
var _gear_inventory: InventoryState
var _gear_stats: Dictionary[StringName, float] = {}
var _gear_weapon_damage: BigNumber
var _gear_life: BigNumber
var _gear_armor: BigNumber
var _gear_block: float = 0.0


func _init(
	params: BalanceParams,
	curve: ZoneCurve,
	tree: PassiveTree,
	bases: Dictionary[StringName, ItemBaseDef],
	account: AccountState
) -> void:
	_params = params
	_curve = curve
	_tree = tree
	_bases = bases
	_account = account


## True once the automatic attack is active (any passive rank assigned this run).
func has_auto_attack(state: RunState) -> bool:
	return state.total_ranks > 0


## Sum of [param stat] over the affixes of every equipped item.
func gear_stat(stat: StringName) -> float:
	_refresh_gear()
	return _gear_stats.get(stat, 0.0)


## Damage of one weapon hit: weapon base plus flat damage from affixes. Flat damage
## is rolled as a share of the weapon curve at each item's level.
func weapon_damage(_state: RunState) -> BigNumber:
	_refresh_gear()
	return _gear_weapon_damage.copy()


## Expected passive DPS with the automatic attack active, against enemies that live
## long enough for Bleed to run its full duration (steady state). Used to compare
## gear and shown in the UI.
func potential_dps(state: RunState) -> BigNumber:
	var direct: BigNumber = expected_direct_dps(state)
	var bleed_share: float = bleed_growth_ratio(state) * bleed_duration()
	return direct.mul_scalar_in_place(1.0 + bleed_share)


## Passive damage per second; zero before the first passive rank.
func passive_dps(state: RunState) -> BigNumber:
	if not has_auto_attack(state):
		return BigNumber.zero()
	return potential_dps(state)


## Damage of one manual click before crits: a weapon hit boosted by click% and the
## keystone multiplier, plus a share of the passive DPS from click affixes.
func click_damage(state: RunState) -> BigNumber:
	var click_pct: float = _tree.stat_total(state, &"click_pct") + gear_stat(&"click_pct")
	var damage: BigNumber = weapon_damage(state).mul_scalar_in_place(
		(1.0 + click_pct) * more_damage_mult(state)
	)
	var dps_share: float = gear_stat(&"click_dps_pct")
	if dps_share > 0.0:
		damage.add_in_place(passive_dps(state).mul_scalar_in_place(dps_share))
	return damage


## Crushing Blow (partial): flat damage added to each click on a boss.
func crushing_blow_damage(state: RunState) -> BigNumber:
	return armor(state).mul_scalar_in_place(_params.get_value(&"crushing_blow_armor_fraction"))


## True with the Resolute Technique keystone: never misses bosses, no crits.
func has_resolute_technique(state: RunState) -> bool:
	return _tree.has_effect(state, &"resolute_technique")


## Multiplicative damage bonus of keystones (1.0 without them).
func more_damage_mult(state: RunState) -> float:
	return 1.0 + _tree.stat_total(state, &"resolute_technique")


## Damage of one automatic hit before Frenzy and crits.
func hit_damage(state: RunState) -> BigNumber:
	var damage_pct: float = _tree.stat_total(state, &"damage_pct") + gear_stat(&"damage_pct")
	return weapon_damage(state).mul_scalar_in_place((1.0 + damage_pct) * more_damage_mult(state))


## Automatic hits per second outside Frenzy.
func attack_rate(state: RunState) -> float:
	var speed_pct: float = (
		_tree.stat_total(state, &"attack_speed_pct") + gear_stat(&"attack_speed_pct")
	)
	return _params.get_value(&"attacks_per_sec_base") * maxf(1.0 + speed_pct, 0.0)


## Critical strike chance (0 with Resolute Technique).
func crit_chance(state: RunState) -> float:
	if has_resolute_technique(state):
		return 0.0
	var chance: float = (
		_params.get_value(&"crit_chance_base")
		+ _tree.stat_total(state, &"crit_chance")
		+ gear_stat(&"crit_chance")
	)
	return clampf(chance, 0.0, 1.0)


## Damage multiplier of a critical strike.
func crit_multiplier(state: RunState) -> float:
	return (
		_params.get_value(&"crit_multiplier_base")
		+ _tree.stat_total(state, &"crit_multiplier")
		+ gear_stat(&"crit_multiplier")
	)


## Maximum Rage.
func max_rage(_state: RunState) -> float:
	return _params.get_value(&"rage_max_base") + gear_stat(&"max_rage")


## Rage gained per automatic hit dealt.
func rage_per_hit_dealt(state: RunState) -> float:
	return _params.get_value(&"rage_per_hit_dealt") * _rage_gain_mult(state)


## Rage gained per enemy hit received.
func rage_per_hit_received(state: RunState) -> float:
	return _params.get_value(&"rage_per_hit_received") * _rage_gain_mult(state)


## Frenzy duration: frenzy_sec_per_100_rage per 100 maximum Rage.
func frenzy_duration(state: RunState) -> float:
	return _params.get_value(&"frenzy_sec_per_100_rage") * max_rage(state) / 100.0


## Attack speed multiplier during Frenzy.
func frenzy_speed_mult() -> float:
	return _params.get_value(&"frenzy_attack_speed_mult")


## Damage multiplier during Frenzy from maximum Rage above 100.
func frenzy_damage_mult(state: RunState) -> float:
	var extra: float = maxf(max_rage(state) - 100.0, 0.0) / 100.0
	return 1.0 + _params.get_value(&"frenzy_damage_per_100_extra_rage") * extra


## Bleed damage per second of one stack, as a fraction of the hit that applied it.
func bleed_fraction(state: RunState) -> float:
	var bonus: float = _tree.stat_total(state, &"bleed_damage_pct") + gear_stat(&"bleed_damage_pct")
	return _params.get_value(&"bleed_fraction_per_sec") * (1.0 + bonus)


## Duration of one Bleed stack in seconds.
func bleed_duration() -> float:
	return _params.get_value(&"bleed_duration_sec")


## Maximum Bleed stacks per enemy.
func bleed_max_stacks() -> int:
	return _params.get_int(&"bleed_max_stacks")


## Chance of Seismic Impact to apply Bleed on a boss click (0 without the notable).
func seismic_impact_chance(state: RunState) -> float:
	return clampf(_tree.stat_total(state, &"seismic_impact"), 0.0, 1.0)


## Rage gained when Seismic Impact procs.
func seismic_impact_rage() -> float:
	return _params.get_value(&"seismic_impact_rage")


## Expected share of time spent in Frenzy while fighting waves (enemy hits arrive
## every wave_hit_interval_sec). No Rage is gained during Frenzy.
func frenzy_uptime(state: RunState) -> float:
	var received_per_sec: float = 1.0 / _params.get_value(&"wave_hit_interval_sec")
	var gain_per_sec: float = (
		rage_per_hit_dealt(state) * attack_rate(state)
		+ rage_per_hit_received(state) * received_per_sec
	)
	var duration: float = frenzy_duration(state)
	if gain_per_sec <= 0.0 or duration <= 0.0:
		return 0.0
	var fill_sec: float = max_rage(state) / gain_per_sec
	return duration / (fill_sec + duration)


## Expected direct damage per second against waves: hits with Frenzy and crits, no
## Bleed.
func expected_direct_dps(state: RunState) -> BigNumber:
	var uptime: float = frenzy_uptime(state)
	var frenzy_factor: float = (
		1.0 - uptime + uptime * frenzy_speed_mult() * frenzy_damage_mult(state)
	)
	var chance: float = crit_chance(state)
	var crit_factor: float = 1.0 + chance * (crit_multiplier(state) - 1.0)
	return hit_damage(state).mul_scalar_in_place(attack_rate(state) * frenzy_factor * crit_factor)


## Growth of the Bleed damage per second on a fresh enemy, per second and relative to
## the direct DPS (GDD Classes §2), averaged over Frenzy. Stacks arrive with the
## crits and are capped at bleed_max_stacks over their duration.
func bleed_growth_ratio(state: RunState) -> float:
	var uptime: float = frenzy_uptime(state)
	return _bleed_ratio(state, 1.0 - uptime + uptime * frenzy_speed_mult())


## Expected seconds to kill an enemy with [param life], never less than
## [param min_time]: direct hits plus the Bleed that builds up on it (stacks die with
## the enemy). Normal and Frenzy periods are resolved apart and their kill rates are
## averaged by uptime, so the minimum time caps each one on its own. INF without
## damage.
func expected_kill_time(state: RunState, life: BigNumber, min_time: float = 0.0) -> float:
	var normal: float = maxf(_regime_kill_time(state, life, false), min_time)
	var uptime: float = frenzy_uptime(state)
	if uptime <= 0.0:
		return normal
	var frenzied: float = maxf(_regime_kill_time(state, life, true), min_time)
	var kills_per_sec: float = 0.0
	if normal > 0.0 and normal < INF:
		kills_per_sec += (1.0 - uptime) / normal
	if frenzied > 0.0 and frenzied < INF:
		kills_per_sec += uptime / frenzied
	if normal <= 0.0 or frenzied <= 0.0:
		return 0.0
	return INF if kills_per_sec <= 0.0 else 1.0 / kills_per_sec


## Kill time of [param life] when the whole fight is in (or out of) Frenzy.
func _regime_kill_time(state: RunState, life: BigNumber, frenzied: bool) -> float:
	if life.is_zero() or life.is_negative():
		return 0.0
	var speed: float = frenzy_speed_mult() if frenzied else 1.0
	var damage: float = frenzy_damage_mult(state) if frenzied else 1.0
	var chance: float = crit_chance(state)
	var crit_factor: float = 1.0 + chance * (crit_multiplier(state) - 1.0)
	var direct: BigNumber = hit_damage(state).mul_scalar_in_place(
		attack_rate(state) * speed * damage * crit_factor
	)
	if direct.is_zero():
		return INF
	var seconds: float = life.div(direct).to_float()
	var growth: float = _bleed_ratio(state, speed)
	if growth <= 0.0:
		return seconds
	var duration: float = bleed_duration()
	# Damage after t <= duration, in seconds of direct damage: t + growth * t^2 / 2.
	var with_bleed: float = 2.0 * seconds / (1.0 + sqrt(1.0 + 2.0 * growth * seconds))
	if with_bleed <= duration:
		return with_bleed
	var at_duration: float = duration + growth * duration * duration / 2.0
	return duration + (seconds - at_duration) / (1.0 + growth * duration)


## Bleed growth ratio when hits land at [param speed_factor] times the attack rate.
func _bleed_ratio(state: RunState, speed_factor: float) -> float:
	var chance: float = crit_chance(state)
	if chance <= 0.0:
		return 0.0
	var multiplier: float = crit_multiplier(state)
	var ratio: float = (
		chance * multiplier * bleed_fraction(state) / (1.0 + chance * (multiplier - 1.0))
	)
	var stacks_per_sec: float = attack_rate(state) * speed_factor * chance
	var cap_per_sec: float = bleed_max_stacks() / bleed_duration()
	if stacks_per_sec > cap_per_sec:
		ratio *= cap_per_sec / stacks_per_sec
	return ratio


## Maximum life of the character (at least 1).
func max_life(_state: RunState) -> BigNumber:
	_refresh_gear()
	return _gear_life.copy()


## Armor of the character.
func armor(_state: RunState) -> BigNumber:
	_refresh_gear()
	return _gear_armor.copy()


## Block chance from equipped bases (shields), capped (GDD Survival §3).
func block_chance(_state: RunState) -> float:
	_refresh_gear()
	return _gear_block


func _rage_gain_mult(state: RunState) -> float:
	return 1.0 + _tree.stat_total(state, &"rage_gain_pct")


## Recomputes the gear-derived values when the inventory changed.
func _refresh_gear() -> void:
	var inventory: InventoryState = _account.inventory
	if inventory == _gear_inventory and inventory.revision == _gear_revision:
		return
	_gear_inventory = inventory
	_gear_revision = inventory.revision
	_gear_stats.clear()
	_gear_weapon_damage = BigNumber.zero()
	_gear_life = BigNumber.zero()
	_gear_armor = BigNumber.zero()
	var block: float = 0.0
	for item: Item in inventory.equipped_items():
		for affix: Dictionary in item.affixes:
			var stat: StringName = StringName(affix["stat"])
			_gear_stats[stat] = _gear_stats.get(stat, 0.0) + float(affix["value"])
		var base: ItemBaseDef = _bases.get(item.base_id)
		var damage_share: float = item.stat_total(&"added_damage")
		if base != null:
			damage_share += base.damage_mult
			block += base.block_chance
			if base.life_share > 0.0:
				_gear_life.add_in_place(
					_curve.defense_life(item.ilvl).mul_scalar_in_place(base.life_share)
				)
			if base.armor_share > 0.0:
				_gear_armor.add_in_place(
					_curve.defense_armor(item.ilvl).mul_scalar_in_place(base.armor_share)
				)
		if damage_share > 0.0:
			_gear_weapon_damage.add_in_place(
				_curve.weapon_damage(item.ilvl).mul_scalar_in_place(damage_share)
			)
	_gear_life = BigNumber.max_of(_gear_life, BigNumber.one())
	_gear_block = minf(block, _params.get_value(&"block_max_chance"))


## Life regenerated per second as a fraction of maximum life.
func life_regen_fraction(_state: RunState) -> float:
	return _params.get_value(&"life_regen_fraction")


## Life regenerated per second.
func life_regen(state: RunState) -> BigNumber:
	return max_life(state).mul_scalar_in_place(life_regen_fraction(state))


## Accuracy of the character (GDD Survival §7: grows with the level).
func accuracy(state: RunState) -> float:
	return _params.get_value(&"accuracy_per_level") * maxi(state.level(), 1)


## Chance that passive attacks hit a boss with [param evasion] (clicks never miss,
## and nothing misses with Resolute Technique).
func hit_chance(state: RunState, evasion: float) -> float:
	if has_resolute_technique(state):
		return 1.0
	var acc: float = accuracy(state)
	var denominator: float = acc + _params.get_value(&"accuracy_k") * maxf(evasion, 0.0)
	var chance: float = 1.0 if denominator <= 0.0 else acc / denominator
	return clampf(chance, _params.get_value(&"min_hit_chance"), 1.0)
