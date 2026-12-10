class_name SimFixtures
extends RefCounted
## Shared builders for simulation tests: real generated data plus small overrides.

const BALANCE_PATH: String = "res://data/generated/balance_params.tres"
const NODES_PATH: String = "res://data/generated/passive_nodes.tres"
const BASES_PATH: String = "res://data/generated/item_bases.tres"
const AFFIXES_PATH: String = "res://data/generated/affixes.tres"
const UNIQUES_PATH: String = "res://data/generated/uniques.tres"
## Gear lag of the M2/M3 placeholder model, used by [method session] so tests in
## deep zones start with gear that matches them.
const GEAR_LAG_ZONES: int = 3


## Copy of the generated balance params with [param overrides] applied.
static func params(overrides: Dictionary = {}) -> BalanceParams:
	var source: BalanceParams = DataRegistry.load_balance_params(BALANCE_PATH)
	var copy: BalanceParams = BalanceParams.new()
	copy.values = source.values.duplicate()
	for key: StringName in overrides:
		copy.values[key] = float(overrides[key])
	return copy


## Passive node definitions from the generated table.
static func nodes() -> Dictionary[StringName, PassiveNodeDef]:
	return DataRegistry.load_passive_nodes(NODES_PATH)


## Item bases from the generated table.
static func bases() -> Dictionary[StringName, ItemBaseDef]:
	return DataRegistry.load_item_bases(BASES_PATH)


## Affix Tiers from the generated table.
static func affixes() -> Array[AffixDef]:
	return DataRegistry.load_affixes(AFFIXES_PATH)


## Unique items from the generated table.
static func uniques() -> Dictionary[StringName, UniqueDef]:
	return DataRegistry.load_uniques(UNIQUES_PATH)


## Game data with [param overrides] applied to the balance params.
static func data(overrides: Dictionary = {}) -> GameData:
	return GameData.new(params(overrides), nodes(), bases(), affixes(), uniques())


## A run with one rank of Battle Rhythm, so the automatic attack is active.
static func active_run() -> RunState:
	var run: RunState = RunState.new()
	run.ranks[&"warrior_battle_rhythm"] = 1
	run.total_ranks = 1
	return run


## A session with fixed seed built from [param overrides]. Without [param run] it
## uses [method active_run]; pass RunState.new() for a fresh click-only run.
static func session(
	overrides: Dictionary = {}, run: RunState = null, seed: int = 42
) -> GameSession:
	var state: RunState = run if run != null else active_run()
	var result: GameSession = GameSession.new(
		data(overrides), AccountState.new(), state, RngStreams.new(seed)
	)
	set_gear_level(result, state.zone - GEAR_LAG_ZONES)
	return result


## Sets the item level of every equipped item (at least 1).
static func set_gear_level(target: GameSession, ilvl: int) -> void:
	for item: Item in target.account.inventory.equipped_items():
		item.ilvl = maxi(1, ilvl)
	target.account.inventory.touch()
