class_name ItemBasesImporter
extends RefCounted
## Builds an [ItemBaseTable] from data/source/item_bases.csv.
##
## Validation: required columns, unique snake_case ids, known item types, numeric
## non-negative stats, translation keys present.

const SOURCE_FILE: String = "item_bases.csv"
const OUTPUT_FILE: String = "item_bases.tres"
const REQUIRED_COLUMNS: PackedStringArray = [
	"id", "item_type", "damage_mult", "armor_share", "life_share", "block_chance"
]
const NUMERIC_COLUMNS: PackedStringArray = [
	"damage_mult", "armor_share", "life_share", "block_chance"
]

## Validation errors of the last import. Empty means success.
var errors: PackedStringArray = PackedStringArray()
## Translation keys known to the game; when empty, translations are not checked.
var translation_keys: PackedStringArray = PackedStringArray()


## Converts [param table] into an ItemBaseTable. Returns null when validation fails.
func import_table(table: CsvTable) -> ItemBaseTable:
	errors = table.errors.duplicate()
	for column: String in REQUIRED_COLUMNS:
		if not table.has_column(column):
			errors.append("%s: missing column '%s'" % [table.path, column])
	if not errors.is_empty():
		return null
	var result: ItemBaseTable = ItemBaseTable.new()
	var ids: Dictionary[String, bool] = {}
	for row: Dictionary in table.rows:
		var where: String = "%s:%d" % [table.path, row["_line"]]
		var base_id: String = row["id"]
		var problems: PackedStringArray = PackedStringArray()
		if base_id.is_empty() or base_id != base_id.to_snake_case():
			problems.append("id must be non-empty snake_case, got '%s'" % base_id)
		elif ids.has(base_id):
			problems.append("duplicated id '%s'" % base_id)
		if not row["item_type"] in ItemBaseDef.ITEM_TYPES:
			problems.append("unknown item_type '%s'" % row["item_type"])
		for column: String in NUMERIC_COLUMNS:
			var text: String = row[column]
			if not text.is_valid_float() or text.to_float() < 0.0:
				problems.append("%s must be a non-negative number, got '%s'" % [column, text])
		var key: String = "ITEM_BASE_%s" % base_id.to_upper()
		if not translation_keys.is_empty() and not key in translation_keys:
			problems.append("missing translation key '%s'" % key)
		if not problems.is_empty():
			for problem: String in problems:
				errors.append("%s: %s" % [where, problem])
			continue
		ids[base_id] = true
		var parsed: Dictionary = {"id": base_id, "item_type": row["item_type"]}
		for column: String in NUMERIC_COLUMNS:
			parsed[column] = String(row[column]).to_float()
		result.rows.append(parsed)
	return result if errors.is_empty() else null
