class_name CharacterStats
extends RefCounted
## Character stats derived from the equipped items and the passive tree.
##
## A run starts with no automatic attack: every hit comes from manual clicks until
## the first rank of the passive tree is assigned (GDD Core Loop §1).
## - Weapon damage = weapon base at its item level + flat damage from affixes.
## - Click damage = weapon damage · (1 + click%) + passive DPS · click DPS share.
## - Passive DPS = weapon damage · Rage/Frenzy multiplier · (1 + damage%) · (1 + speed%),
##   or 0 while no rank has been assigned in the run.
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


## Passive DPS the character would have with the automatic attack active.
func potential_dps(state: RunState) -> BigNumber:
	var multiplier: float = (
		_params.get_value(&"rage_frenzy_mult")
		* (1.0 + _tree.stat_total(state, &"damage_pct") + gear_stat(&"damage_pct"))
		* (1.0 + _tree.stat_total(state, &"attack_speed_pct") + gear_stat(&"attack_speed_pct"))
	)
	return weapon_damage(state).mul_scalar_in_place(multiplier)


## Passive damage per second; zero before the first passive rank.
func passive_dps(state: RunState) -> BigNumber:
	if not has_auto_attack(state):
		return BigNumber.zero()
	return potential_dps(state)


## Damage of one manual click: a weapon hit boosted by click%, plus a share of the
## passive DPS from click affixes.
func click_damage(state: RunState) -> BigNumber:
	var click_pct: float = _tree.stat_total(state, &"click_pct") + gear_stat(&"click_pct")
	var damage: BigNumber = weapon_damage(state).mul_scalar_in_place(1.0 + click_pct)
	var dps_share: float = gear_stat(&"click_dps_pct")
	if dps_share > 0.0:
		damage.add_in_place(passive_dps(state).mul_scalar_in_place(dps_share))
	return damage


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


## Chance that passive attacks hit a boss with [param evasion] (clicks never miss).
func hit_chance(state: RunState, evasion: float) -> float:
	var acc: float = accuracy(state)
	var denominator: float = acc + _params.get_value(&"accuracy_k") * maxf(evasion, 0.0)
	var chance: float = 1.0 if denominator <= 0.0 else acc / denominator
	return clampf(chance, _params.get_value(&"min_hit_chance"), 1.0)
