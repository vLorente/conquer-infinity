extends Node
## Loads and indexes the generated game data Resources (autoload: DataRegistry).
##
## Data is authored in spreadsheets, exported to data/source/*.csv and turned into
## typed Resources in data/generated/ by tools/import_data.gd.

const GENERATED_DIR: String = "res://data/generated"
const BALANCE_PARAMS_PATH: String = GENERATED_DIR + "/balance_params.tres"
const PASSIVE_NODES_PATH: String = GENERATED_DIR + "/passive_nodes.tres"

## Numeric balance parameters of the vertical slice.
var balance: BalanceParams
## Passive tree nodes of every class, keyed by id.
var passive_nodes: Dictionary[StringName, PassiveNodeDef] = {}


func _ready() -> void:
	balance = load_balance_params(BALANCE_PARAMS_PATH)
	passive_nodes = load_passive_nodes(PASSIVE_NODES_PATH)


## Loads the BalanceParams resource at [param path]. Logs an error when missing.
static func load_balance_params(path: String) -> BalanceParams:
	var resource: Resource = _load_generated(path)
	if resource is BalanceParams:
		return resource
	if resource != null:
		push_error("DataRegistry: %s is not a BalanceParams resource" % path)
	return BalanceParams.new()


## Loads the passive node table at [param path] and builds the node definitions.
static func load_passive_nodes(path: String) -> Dictionary[StringName, PassiveNodeDef]:
	var resource: Resource = _load_generated(path)
	if resource is PassiveNodeTable:
		return (resource as PassiveNodeTable).build_nodes()
	if resource != null:
		push_error("DataRegistry: %s is not a PassiveNodeTable resource" % path)
	return {}


static func _load_generated(path: String) -> Resource:
	if not ResourceLoader.exists(path):
		push_error("DataRegistry: %s not found; run tools/import_data.gd" % path)
		return null
	var resource: Resource = load(path)
	if resource == null:
		push_error("DataRegistry: %s could not be loaded" % path)
	return resource
