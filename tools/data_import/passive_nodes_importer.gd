class_name PassiveNodesImporter
extends RefCounted
## Builds a [PassiveNodeTable] from data/source/passive_nodes.csv.
##
## Validation: required columns, unique non-empty ids, known kind and stat, valid
## rank limits per kind, positive values, existing prerequisites and translation
## keys present in localization/strings.csv.

const SOURCE_FILE: String = "passive_nodes.csv"
const OUTPUT_FILE: String = "passive_nodes.tres"
const REQUIRED_COLUMNS: PackedStringArray = [
	"id", "class_id", "branch", "kind", "max_ranks", "stat", "value_per_rank", "requires"
]
const REQUIRES_SEPARATOR: String = ";"

## Validation errors of the last import. Empty means success.
var errors: PackedStringArray = PackedStringArray()
## Translation keys known to the game; when empty, translations are not checked.
var translation_keys: PackedStringArray = PackedStringArray()


## Converts [param table] into a PassiveNodeTable. Returns null when validation fails.
func import_table(table: CsvTable) -> PassiveNodeTable:
	errors = table.errors.duplicate()
	for column: String in REQUIRED_COLUMNS:
		if not table.has_column(column):
			errors.append("%s: missing column '%s'" % [table.path, column])
	if not errors.is_empty():
		return null
	var result: PassiveNodeTable = PassiveNodeTable.new()
	var ids: Dictionary[String, int] = {}
	for row: Dictionary in table.rows:
		var where: String = "%s:%d" % [table.path, row["_line"]]
		var parsed: Dictionary = _parse_row(row, where)
		if parsed.is_empty():
			continue
		if ids.has(parsed["id"]):
			errors.append("%s: duplicated id '%s'" % [where, parsed["id"]])
			continue
		ids[parsed["id"]] = row["_line"]
		result.rows.append(parsed)
	for parsed: Dictionary in result.rows:
		for required: String in parsed["requires"]:
			if not ids.has(required):
				errors.append(
					"%s: '%s' requires unknown node '%s'" % [table.path, parsed["id"], required]
				)
	return result if errors.is_empty() else null


func _parse_row(row: Dictionary, where: String) -> Dictionary:
	var node_id: String = row["id"]
	var problems: PackedStringArray = PackedStringArray()
	if node_id.is_empty() or node_id != node_id.to_snake_case():
		problems.append("id must be non-empty snake_case, got '%s'" % node_id)
	if String(row["class_id"]).is_empty():
		problems.append("empty class_id")
	if not row["kind"] in PassiveNodeDef.KINDS:
		problems.append("unknown kind '%s'" % row["kind"])
	if not row["stat"] in PassiveNodeDef.STATS:
		problems.append("unknown stat '%s'" % row["stat"])
	var max_ranks_text: String = row["max_ranks"]
	if not max_ranks_text.is_valid_int():
		problems.append("max_ranks must be an integer, got '%s'" % max_ranks_text)
	else:
		var max_ranks: int = max_ranks_text.to_int()
		if row["kind"] == "mastery" and max_ranks != PassiveNodeDef.UNLIMITED_RANKS:
			problems.append("mastery nodes must have max_ranks -1")
		elif row["kind"] != "mastery" and (max_ranks < 1 or max_ranks > 10):
			problems.append("max_ranks must be 1..10, got %d" % max_ranks)
	var value_text: String = row["value_per_rank"]
	if not value_text.is_valid_float() or value_text.to_float() <= 0.0:
		problems.append("value_per_rank must be a positive number, got '%s'" % value_text)
	if not translation_keys.is_empty():
		for key: String in [_key(node_id, "NAME"), _key(node_id, "DESC")]:
			if not key in translation_keys:
				problems.append("missing translation key '%s'" % key)
	if not problems.is_empty():
		for problem: String in problems:
			errors.append("%s: %s" % [where, problem])
		return {}
	var requires: Array[String] = []
	for required: String in String(row["requires"]).split(REQUIRES_SEPARATOR, false):
		requires.append(required.strip_edges())
	return {
		"id": node_id,
		"class_id": row["class_id"],
		"branch": row["branch"],
		"kind": row["kind"],
		"max_ranks": max_ranks_text.to_int(),
		"stat": row["stat"],
		"value_per_rank": value_text.to_float(),
		"requires": requires,
	}


static func _key(node_id: String, suffix: String) -> String:
	return "NODE_%s_%s" % [node_id.to_upper(), suffix]
