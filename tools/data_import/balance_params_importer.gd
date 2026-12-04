class_name BalanceParamsImporter
extends RefCounted
## Builds a [BalanceParams] Resource from data/source/balance_params.csv.
##
## Validation: required columns, non-empty unique keys, numeric values, exactly the
## keys of [constant BalanceParams.SCHEMA] and each value within its schema range
## (and integral where the schema says so).

const SOURCE_FILE: String = "balance_params.csv"
const OUTPUT_FILE: String = "balance_params.tres"
const REQUIRED_COLUMNS: PackedStringArray = ["key", "value"]

## Validation errors of the last import. Empty means success.
var errors: PackedStringArray = PackedStringArray()


## Converts [param table] into BalanceParams. Returns null when validation fails.
func import_table(table: CsvTable) -> BalanceParams:
	errors = table.errors.duplicate()
	for column: String in REQUIRED_COLUMNS:
		if not table.has_column(column):
			errors.append("%s: missing column '%s'" % [table.path, column])
	if not errors.is_empty():
		return null
	var params: BalanceParams = BalanceParams.new()
	var seen_keys: Dictionary[String, int] = {}
	for row: Dictionary in table.rows:
		var key: String = row["key"]
		var raw_value: String = row["value"]
		var where: String = "%s:%d" % [table.path, row["_line"]]
		if key.is_empty():
			errors.append("%s: empty key" % where)
			continue
		if seen_keys.has(key):
			errors.append(
				"%s: duplicated key '%s' (first at line %d)" % [where, key, seen_keys[key]]
			)
			continue
		seen_keys[key] = row["_line"]
		if not raw_value.is_valid_float():
			errors.append("%s: value of '%s' is not a number: '%s'" % [where, key, raw_value])
			continue
		var value: float = raw_value.to_float()
		var problem: String = BalanceParams.validate(key, value)
		if not problem.is_empty():
			errors.append("%s: %s" % [where, problem])
			continue
		params.values[StringName(key)] = value
	for required: String in BalanceParams.keys():
		if not seen_keys.has(required):
			errors.append("%s: missing key '%s'" % [table.path, required])
	return params if errors.is_empty() else null
