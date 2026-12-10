extends Node
## Loads and indexes the generated game data Resources (autoload: DataRegistry).
##
## Data is authored in spreadsheets, exported to data/source/*.csv and turned into
## typed Resources in data/generated/ by tools/import_data.gd.

const GENERATED_DIR: String = "res://data/generated"
const BALANCE_PARAMS_PATH: String = GENERATED_DIR + "/balance_params.tres"
const PASSIVE_NODES_PATH: String = GENERATED_DIR + "/passive_nodes.tres"
const ITEM_BASES_PATH: String = GENERATED_DIR + "/item_bases.tres"
const AFFIXES_PATH: String = GENERATED_DIR + "/affixes.tres"
const UNIQUES_PATH: String = GENERATED_DIR + "/uniques.tres"

## Numeric balance parameters of the vertical slice.
var balance: BalanceParams
## Passive tree nodes of every class, keyed by id.
var passive_nodes: Dictionary[StringName, PassiveNodeDef] = {}
## Item bases keyed by id.
var item_bases: Dictionary[StringName, ItemBaseDef] = {}
## Every affix Tier.
var affixes: Array[AffixDef] = []
## Unique items keyed by id.
var uniques: Dictionary[StringName, UniqueDef] = {}


func _ready() -> void:
	balance = load_balance_params(BALANCE_PARAMS_PATH)
	passive_nodes = load_passive_nodes(PASSIVE_NODES_PATH)
	item_bases = load_item_bases(ITEM_BASES_PATH)
	affixes = load_affixes(AFFIXES_PATH)
	uniques = load_uniques(UNIQUES_PATH)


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


## Loads the item base table at [param path].
static func load_item_bases(path: String) -> Dictionary[StringName, ItemBaseDef]:
	var resource: Resource = _load_generated(path)
	if resource is ItemBaseTable:
		return (resource as ItemBaseTable).build_bases()
	if resource != null:
		push_error("DataRegistry: %s is not an ItemBaseTable resource" % path)
	return {}


## Loads the affix table at [param path].
static func load_affixes(path: String) -> Array[AffixDef]:
	var resource: Resource = _load_generated(path)
	if resource is AffixTable:
		return (resource as AffixTable).build_affixes()
	if resource != null:
		push_error("DataRegistry: %s is not an AffixTable resource" % path)
	return []


## Loads the Unique table at [param path].
static func load_uniques(path: String) -> Dictionary[StringName, UniqueDef]:
	var resource: Resource = _load_generated(path)
	if resource is UniqueTable:
		return (resource as UniqueTable).build_uniques()
	if resource != null:
		push_error("DataRegistry: %s is not a UniqueTable resource" % path)
	return {}


static func _load_generated(path: String) -> Resource:
	if not ResourceLoader.exists(path):
		push_error("DataRegistry: %s not found; run tools/import_data.gd" % path)
		return null
	var resource: Resource = load(path)
	if resource == null:
		push_error("DataRegistry: %s could not be loaded" % path)
	return resource
