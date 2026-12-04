extends Node
## Loads and indexes the generated game data Resources (autoload: DataRegistry).
##
## Data is authored in spreadsheets, exported to data/source/*.csv and turned into
## typed Resources in data/generated/ by tools/import_data.gd.

const GENERATED_DIR: String = "res://data/generated"
const BALANCE_PARAMS_PATH: String = GENERATED_DIR + "/balance_params.tres"

## Numeric balance parameters of the vertical slice.
var balance: BalanceParams


func _ready() -> void:
	balance = load_balance_params(BALANCE_PARAMS_PATH)


## Loads the BalanceParams resource at [param path]. Logs an error when missing.
static func load_balance_params(path: String) -> BalanceParams:
	if not ResourceLoader.exists(path):
		push_error("DataRegistry: %s not found; run tools/import_data.gd" % path)
		return BalanceParams.new()
	var resource: BalanceParams = load(path) as BalanceParams
	if resource == null:
		push_error("DataRegistry: %s is not a BalanceParams resource" % path)
		return BalanceParams.new()
	return resource
