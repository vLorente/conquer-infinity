class_name SimFixtures
extends RefCounted
## Shared builders for simulation tests: real generated data plus small overrides.

const BALANCE_PATH: String = "res://data/generated/balance_params.tres"
const NODES_PATH: String = "res://data/generated/passive_nodes.tres"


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


## A run with one rank of Battle Rhythm, so the automatic attack is active.
static func active_run() -> RunState:
	var run: RunState = RunState.new()
	run.ranks[&"warrior_battle_rhythm"] = 1
	run.total_ranks = 1
	return run


## A session with fixed seed built from [param overrides]. Without [param run] it
## uses [method active_run]; pass RunState.new() for a fresh click-only run.
static func session(overrides: Dictionary = {}, run: RunState = null) -> GameSession:
	var state: RunState = run if run != null else active_run()
	return GameSession.new(
		params(overrides), nodes(), AccountState.new(), state, RngStreams.new(42)
	)
