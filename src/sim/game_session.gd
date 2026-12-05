class_name GameSession
extends RefCounted
## Wires the simulation systems of one game (account + current run).
##
## Pure logic: the Game autoload owns one session, forwards real time and UI commands
## to it and exposes it read-only to the UI. Tests build sessions directly.

## Class of the vertical slice.
const DEFAULT_CLASS: StringName = &"warrior"

var account: AccountState
var run: RunState
var rng: RngStreams
var curve: ZoneCurve
var tree: PassiveTree
var stats: CharacterStats
var defense: DefenseModel
var combat: WaveCombat


func _init(
	params: BalanceParams,
	nodes: Dictionary[StringName, PassiveNodeDef],
	p_account: AccountState = AccountState.new(),
	p_run: RunState = RunState.new(),
	p_rng: RngStreams = RngStreams.new()
) -> void:
	account = p_account
	run = p_run
	rng = p_rng
	curve = ZoneCurve.new(params)
	tree = PassiveTree.new(params, nodes)
	stats = CharacterStats.new(params, curve, tree)
	defense = DefenseModel.new(params, curve, stats)
	combat = WaveCombat.new(params, curve, tree, stats, defense, rng)
	combat.set_state(run, account)
	combat.zone_changed.connect(_on_zone_changed)
	_on_zone_changed(run.zone)


## Builds a session from a save snapshot ({"account", "run", "rng"}).
## A snapshot without RNG data gets the tolerant defaults of [method RngStreams.from_dict].
static func from_snapshot(
	params: BalanceParams, nodes: Dictionary[StringName, PassiveNodeDef], data: Dictionary
) -> GameSession:
	return GameSession.new(
		params,
		nodes,
		AccountState.from_dict(data.get("account", {})),
		RunState.from_dict(data.get("run", {})),
		RngStreams.from_dict(data.get("rng", {}))
	)


## Save snapshot consumed by SaveService.
func snapshot() -> Dictionary:
	return {"account": account.to_dict(), "run": run.to_dict(), "rng": rng.to_dict()}


## Advances real time. Jumps (sleep, hitches) use the aggregate model.
func advance(elapsed_sec: float, is_jump: bool) -> void:
	if is_jump:
		combat.advance_aggregate(elapsed_sec)
	else:
		combat.tick(elapsed_sec)


## Ordered node ids of the default build for [param class_id]: minor nodes first,
## then the Mastery node (used by automation and the balance tests).
func default_template(class_id: StringName = DEFAULT_CLASS) -> Array[StringName]:
	var minors: Array[StringName] = []
	var rest: Array[StringName] = []
	for node: PassiveNodeDef in tree.nodes_of_class(class_id):
		if node.is_unlimited():
			rest.append(node.id)
		else:
			minors.append(node.id)
	minors.append_array(rest)
	return minors


func _on_zone_changed(zone: int) -> void:
	account.max_zone_reached = maxi(account.max_zone_reached, zone)
