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
## - Equipped Uniques (GDD Loot §8.7) change these stats; their timed and per-target
##   effects are resolved by [WaveCombat], and the permanent ones also enter the
##   expected values of the aggregate model.

## Item types that count as jewellery for the Ascetic Mantle.
const JEWELLERY_TYPES: Array[StringName] = [&"amulet", &"ring"]

var _params: BalanceParams
var _curve: ZoneCurve
var _tree: PassiveTree
var _bases: Dictionary[StringName, ItemBaseDef]
var _uniques: Dictionary[StringName, UniqueDef]
var _account: AccountState
## Cached gear-derived values, valid for [member _gear_revision].
var _gear_revision: int = -1
var _gear_inventory: InventoryState
var _gear_stats: Dictionary[StringName, float] = {}
var _gear_weapon_damage: BigNumber
var _gear_life: BigNumber
var _gear_armor: BigNumber
var _gear_block: float = 0.0
## Equipped Unique item of each effect id.
var _gear_effects: Dictionary[StringName, Item] = {}
## True when an equipped amulet or ring has an attack speed affix.
var _gear_jewel_speed: bool = false


func _init(
	params: BalanceParams,
	curve: ZoneCurve,
	tree: PassiveTree,
	bases: Dictionary[StringName, ItemBaseDef],
	account: AccountState,
	uniques: Dictionary[StringName, UniqueDef] = {}
) -> void:
	_params = params
	_curve = curve
	_tree = tree
	_bases = bases
	_account = account
	_uniques = uniques


## True once the automatic attack is active (any passive rank assigned this run).
func has_auto_attack(state: RunState) -> bool:
	return state.total_ranks > 0


## Sum of [param stat] over the affixes of every equipped item.
func gear_stat(stat: StringName) -> float:
	_refresh_gear()
	return _gear_stats.get(stat, 0.0)


## True when an equipped Unique has the effect [param effect_id].
func has_unique_effect(effect_id: StringName) -> bool:
	_refresh_gear()
	return _gear_effects.has(effect_id)


## Damage of one weapon hit: weapon base plus flat damage from affixes (rolled as a
## share of the weapon curve at each item's level) and from the Black Thorn Aegis.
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


## True when attack speed turns into damage (Titan's Skullbreaker): the attack rate
## stays fixed and every speed bonus, Frenzy included, multiplies the damage instead.
func converts_speed_to_damage() -> bool:
	return has_unique_effect(&"titan_skullbreaker")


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


## Multiplicative damage bonus of hits and clicks: keystones, the Ascetic Mantle and
## the attack speed that Titan's Skullbreaker turns into damage (1.0 without them).
func more_damage_mult(state: RunState) -> float:
	var mult: float = 1.0 + _tree.stat_total(state, &"resolute_technique")
	if has_unique_effect(&"ascetic_mantle") and not _gear_jewel_speed:
		mult *= _params.get_value(&"unique_ascetic_damage_mult")
	if converts_speed_to_damage():
		mult *= _speed_rate(state) / _params.get_value(&"unique_titan_attacks_per_sec")
	return mult


## Damage of one automatic hit before Frenzy and crits.
func hit_damage(state: RunState) -> BigNumber:
	var damage_pct: float = _tree.stat_total(state, &"damage_pct") + gear_stat(&"damage_pct")
	return weapon_damage(state).mul_scalar_in_place((1.0 + damage_pct) * more_damage_mult(state))


## Automatic hits per second outside Frenzy (fixed with Titan's Skullbreaker).
func attack_rate(state: RunState) -> float:
	if converts_speed_to_damage():
		return _params.get_value(&"unique_titan_attacks_per_sec")
	return _speed_rate(state)


## Hits per second from the base rate and the attack speed bonuses.
func _speed_rate(state: RunState) -> float:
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
	var rage: float = _params.get_value(&"rage_max_base") + gear_stat(&"max_rage")
	if has_unique_effect(&"blind_fury_helm"):
		rage += _params.get_value(&"unique_fury_max_rage")
	return rage


## Rage gained per automatic hit dealt.
func rage_per_hit_dealt(state: RunState) -> float:
	return _params.get_value(&"rage_per_hit_dealt") * _rage_gain_mult(state)


## Rage gained per enemy hit received.
func rage_per_hit_received(state: RunState) -> float:
	return _params.get_value(&"rage_per_hit_received") * _rage_gain_mult(state)


## Frenzy duration: frenzy_sec_per_100_rage per 100 maximum Rage.
func frenzy_duration(state: RunState) -> float:
	return _params.get_value(&"frenzy_sec_per_100_rage") * max_rage(state) / 100.0


## Attack speed multiplier during Frenzy (1 when speed turns into damage).
func frenzy_speed_mult(_state: RunState) -> float:
	if converts_speed_to_damage():
		return 1.0
	return _params.get_value(&"frenzy_attack_speed_mult")


## Damage multiplier during Frenzy from maximum Rage above 100 (and the Frenzy speed
## when it turns into damage).
func frenzy_damage_mult(state: RunState) -> float:
	var extra: float = maxf(max_rage(state) - 100.0, 0.0) / 100.0
	var mult: float = 1.0 + _params.get_value(&"frenzy_damage_per_100_extra_rage") * extra
	if converts_speed_to_damage():
		mult *= _params.get_value(&"frenzy_attack_speed_mult")
	return mult


## Share of maximum Rage recovered when Frenzy ends (Eternal Loop Seal; 0 without it).
func frenzy_rage_refund(_state: RunState) -> float:
	if not has_unique_effect(&"eternal_loop_seal"):
		return 0.0
	return _params.get_value(&"unique_loop_rage_refund")


## Shockwave damage during Frenzy as a share of the hit damage (Blind Fury Helm; 0
## without it).
func shockwave_damage_share(_state: RunState) -> float:
	if not has_unique_effect(&"blind_fury_helm"):
		return 0.0
	return _params.get_value(&"unique_fury_shockwave_damage")


## Seconds between shockwaves during Frenzy.
func shockwave_interval() -> float:
	return _params.get_value(&"unique_fury_shockwave_interval_sec")


## More damage of hits and clicks against bleeding enemies (Dried Blood Claws; 0
## without them).
func bleeding_damage_bonus(_state: RunState) -> float:
	if not has_unique_effect(&"dried_blood_claws"):
		return 0.0
	return _params.get_value(&"unique_claws_damage_vs_bleeding")


## Bleed damage per second of one stack, as a fraction of the hit that applied it.
func bleed_fraction(state: RunState) -> float:
	var bonus: float = _tree.stat_total(state, &"bleed_damage_pct") + gear_stat(&"bleed_damage_pct")
	return _params.get_value(&"bleed_fraction_per_sec") * (1.0 + bonus)


## Duration of one Bleed stack in seconds.
func bleed_duration() -> float:
	return _params.get_value(&"bleed_duration_sec")


## Maximum Bleed stacks per enemy.
func bleed_max_stacks(_state: RunState) -> int:
	var stacks: int = _params.get_int(&"bleed_max_stacks")
	if has_unique_effect(&"dried_blood_claws"):
		stacks += _params.get_int(&"unique_claws_bleed_stacks")
	return stacks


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
	var fill_sec: float = max_rage(state) * (1.0 - frenzy_rage_refund(state)) / gain_per_sec
	return duration / (fill_sec + duration)


## Expected direct damage per second against waves: hits with Frenzy, crits and the
## steady-state Unique bonuses (shockwaves, damage against bleeding enemies), no
## Bleed.
func expected_direct_dps(state: RunState) -> BigNumber:
	var uptime: float = frenzy_uptime(state)
	var normal: float = _direct_mult(state, false, INF)
	var frenzied: float = _direct_mult(state, true, INF) if uptime > 0.0 else 0.0
	return hit_damage(state).mul_scalar_in_place((1.0 - uptime) * normal + uptime * frenzied)


## Growth of the Bleed damage per second on a fresh enemy, per second and relative to
## the direct DPS (GDD Classes §2), averaged over Frenzy. Stacks arrive with the
## crits and are capped at bleed_max_stacks over their duration. Only automatic hits
## apply Bleed, so shockwaves and bonuses against bleeding enemies dilute the ratio.
func bleed_growth_ratio(state: RunState) -> float:
	var uptime: float = frenzy_uptime(state)
	var ratio: float = _bleed_ratio(state, 1.0 - uptime + uptime * frenzy_speed_mult(state))
	var hits: float = (1.0 - uptime) * _hits_mult(state, false)
	var direct: float = (1.0 - uptime) * _direct_mult(state, false, INF)
	if uptime > 0.0:
		hits += uptime * _hits_mult(state, true)
		direct += uptime * _direct_mult(state, true, INF)
	return 0.0 if direct <= 0.0 else ratio * hits / direct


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
	var hit: BigNumber = hit_damage(state)
	var plain: float = _direct_mult(state, frenzied, 0.0)
	if hit.is_zero() or plain <= 0.0:
		return INF
	# The share of time the enemy bleeds depends on the kill time: estimate it from the
	# kill time without that bonus.
	var estimate: float = life.div(hit.mul_scalar(plain)).to_float()
	var direct_mult: float = _direct_mult(state, frenzied, estimate)
	var seconds: float = life.div(hit.mul_scalar(direct_mult)).to_float()
	var speed: float = frenzy_speed_mult(state) if frenzied else 1.0
	var growth: float = _bleed_ratio(state, speed) * _hits_mult(state, frenzied) / direct_mult
	if growth <= 0.0:
		return seconds
	var duration: float = bleed_duration()
	# Damage after t <= duration, in seconds of direct damage: t + growth * t^2 / 2.
	var with_bleed: float = 2.0 * seconds / (1.0 + sqrt(1.0 + 2.0 * growth * seconds))
	if with_bleed <= duration:
		return with_bleed
	var at_duration: float = duration + growth * duration * duration / 2.0
	return duration + (seconds - at_duration) / (1.0 + growth * duration)


## Direct damage per second in hit damages, in (or out of) Frenzy: automatic hits
## with crits, the bonus against bleeding enemies over a fight of [param seconds]
## (INF: steady state) and shockwaves.
func _direct_mult(state: RunState, frenzied: bool, seconds: float) -> float:
	var hits: float = _hits_mult(state, frenzied)
	var bonus: float = bleeding_damage_bonus(state)
	if bonus > 0.0:
		var speed: float = frenzy_speed_mult(state) if frenzied else 1.0
		hits *= 1.0 + bonus * _bleeding_share(state, attack_rate(state) * speed, seconds)
	var shock: float = 0.0
	var duration: float = frenzy_duration(state)
	if frenzied and shockwave_interval() > 0.0 and duration > 0.0:
		# The shockwave timer restarts with each Frenzy: only whole intervals fire.
		var waves: float = floorf(duration / shockwave_interval() + 1e-9)
		shock = frenzy_damage_mult(state) * shockwave_damage_share(state) * waves / duration
	return hits + shock


## Automatic hit damage per second with crits, in hit damages.
func _hits_mult(state: RunState, frenzied: bool) -> float:
	var speed: float = frenzy_speed_mult(state) if frenzied else 1.0
	var damage: float = frenzy_damage_mult(state) if frenzied else 1.0
	var chance: float = crit_chance(state)
	var crit_factor: float = 1.0 + chance * (crit_multiplier(state) - 1.0)
	return attack_rate(state) * speed * damage * crit_factor


## Expected share of the hits of a fight of [param seconds] that land on a bleeding
## enemy, with hits at [param hits_per_sec]: a stack comes with each crit and lasts
## bleed_duration. INF gives the steady state; 0 a fresh enemy.
func _bleeding_share(state: RunState, hits_per_sec: float, seconds: float) -> float:
	var stacks_per_sec: float = hits_per_sec * crit_chance(state)
	if stacks_per_sec <= 0.0 or seconds <= 0.0:
		return 0.0
	var steady: float = 1.0 - exp(-stacks_per_sec * bleed_duration())
	if is_inf(seconds):
		return steady
	var crits: float = stacks_per_sec * seconds
	if crits < 1e-6:
		return steady * crits / 2.0  # 1 - (1 - e^-x) / x ~ x / 2 for small x
	return steady * (1.0 - (1.0 - exp(-crits)) / crits)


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
	var cap_per_sec: float = bleed_max_stacks(state) / bleed_duration()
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
	_gear_effects.clear()
	_gear_jewel_speed = false
	var block: float = 0.0
	for item: Item in inventory.equipped_items():
		_note_unique(item)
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
	_add_aegis_damage()
	_gear_life = BigNumber.max_of(_gear_life, BigNumber.one())
	_gear_block = minf(block, _params.get_value(&"block_max_chance"))


## Records the effect of an equipped Unique and attack speed on jewellery.
func _note_unique(item: Item) -> void:
	if item.item_type in JEWELLERY_TYPES and item.stat_total(&"attack_speed_pct") > 0.0:
		_gear_jewel_speed = true
	if not item.is_unique():
		return
	var unique: UniqueDef = _uniques.get(item.unique_id)
	if unique != null:
		_gear_effects[unique.effect_id] = item


## Black Thorn Aegis: flat damage worth a share of the weapon curve at the shield's
## item level, scaled by the armour against a full set at the mean item level of the
## equipped armour pieces (weighted by their armour share). A normal set gives the
## plain share; empty defensive slots lower it.
func _add_aegis_damage() -> void:
	var aegis: Item = _gear_effects.get(&"black_thorn_aegis")
	if aegis == null:
		return
	var weight: float = 0.0
	var weighted_ilvl: float = 0.0
	for item: Item in _gear_inventory.equipped_items():
		var base: ItemBaseDef = _bases.get(item.base_id)
		if base != null and base.armor_share > 0.0:
			weight += base.armor_share
			weighted_ilvl += base.armor_share * item.ilvl
	if weight <= 0.0:
		return
	var reference: BigNumber = _curve.defense_armor(roundi(weighted_ilvl / weight))
	if reference.is_zero():
		return
	var share: float = (
		_params.get_value(&"unique_aegis_damage_share") * _gear_armor.div(reference).to_float()
	)
	_gear_weapon_damage.add_in_place(_curve.weapon_damage(aegis.ilvl).mul_scalar_in_place(share))


## Life regenerated per second as a fraction of maximum life.
func life_regen_fraction(_state: RunState) -> float:
	return _params.get_value(&"life_regen_fraction")


## Life regenerated per second.
func life_regen(state: RunState) -> BigNumber:
	return max_life(state).mul_scalar_in_place(life_regen_fraction(state))


## Accuracy of the character (GDD Survival §7: grows with the level).
func _accuracy(state: RunState) -> float:
	return _params.get_value(&"accuracy_per_level") * maxi(state.level(), 1)


## Chance that passive attacks hit a boss with [param evasion] (clicks never miss,
## and nothing misses with Resolute Technique).
func hit_chance(state: RunState, evasion: float) -> float:
	if has_resolute_technique(state):
		return 1.0
	var acc: float = _accuracy(state)
	var denominator: float = acc + _params.get_value(&"accuracy_k") * maxf(evasion, 0.0)
	var chance: float = 1.0 if denominator <= 0.0 else acc / denominator
	return clampf(chance, _params.get_value(&"min_hit_chance"), 1.0)
