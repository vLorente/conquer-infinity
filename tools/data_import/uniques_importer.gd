class_name UniquesImporter
extends RefCounted
## Builds a [UniqueTable] from data/source/uniques.csv.
##
## Validation: required columns, unique snake_case ids, known item type, a base of
## that item type, a known effect, two known prefixes and two known suffixes without
## repeats, translation keys present. Needs the item bases and affixes already
## imported ([member base_types] and [member affix_kinds]); when they are empty those
## references are not checked.

const SOURCE_FILE: String = "uniques.csv"
const OUTPUT_FILE: String = "uniques.tres"
const PREFIX_COLUMNS: PackedStringArray = ["prefix_1", "prefix_2"]
const SUFFIX_COLUMNS: PackedStringArray = ["suffix_1", "suffix_2"]
const REQUIRED_COLUMNS: PackedStringArray = [
	"id", "item_type", "base_id", "effect_id", "prefix_1", "prefix_2", "suffix_1", "suffix_2"
]

## Validation errors of the last import. Empty means success.
var errors: PackedStringArray = PackedStringArray()
## Translation keys known to the game; when empty, translations are not checked.
var translation_keys: PackedStringArray = PackedStringArray()
## Item type of every known base id; when empty, bases are not checked.
var base_types: Dictionary[String, String] = {}
## Kind ("prefix"/"suffix") of every known affix id; when empty, affixes are not checked.
var affix_kinds: Dictionary[String, String] = {}


## Converts [param table] into a UniqueTable. Returns null when validation fails.
func import_table(table: CsvTable) -> UniqueTable:
	errors = table.errors.duplicate()
	for column: String in REQUIRED_COLUMNS:
		if not table.has_column(column):
			errors.append("%s: missing column '%s'" % [table.path, column])
	if not errors.is_empty():
		return null
	var result: UniqueTable = UniqueTable.new()
	var ids: Dictionary[String, bool] = {}
	for row: Dictionary in table.rows:
		var where: String = "%s:%d" % [table.path, row["_line"]]
		var unique_id: String = row["id"]
		var problems: PackedStringArray = _check_row(row)
		if ids.has(unique_id):
			problems.append("duplicated id '%s'" % unique_id)
		if not problems.is_empty():
			for problem: String in problems:
				errors.append("%s: %s" % [where, problem])
			continue
		ids[unique_id] = true
		var affix_ids: Array[String] = []
		for column: String in PREFIX_COLUMNS + SUFFIX_COLUMNS:
			affix_ids.append(String(row[column]))
		(
			result
			. rows
			. append(
				{
					"id": unique_id,
					"item_type": row["item_type"],
					"base_id": row["base_id"],
					"effect_id": row["effect_id"],
					"affix_ids": affix_ids,
				}
			)
		)
	return result if errors.is_empty() else null


func _check_row(row: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var unique_id: String = row["id"]
	if unique_id.is_empty() or unique_id != unique_id.to_snake_case():
		problems.append("id must be non-empty snake_case, got '%s'" % unique_id)
	var item_type: String = row["item_type"]
	if not item_type in ItemBaseDef.ITEM_TYPES:
		problems.append("unknown item_type '%s'" % item_type)
	var base_id: String = row["base_id"]
	if not base_types.is_empty():
		if not base_types.has(base_id):
			problems.append("unknown base_id '%s'" % base_id)
		elif base_types[base_id] != item_type:
			problems.append("base '%s' is not of item_type '%s'" % [base_id, item_type])
	if not row["effect_id"] in UniqueDef.EFFECTS:
		problems.append("unknown effect_id '%s'" % row["effect_id"])
	problems.append_array(_check_affixes(row, PREFIX_COLUMNS, "prefix"))
	problems.append_array(_check_affixes(row, SUFFIX_COLUMNS, "suffix"))
	if not translation_keys.is_empty():
		for suffix: String in ["NAME", "DESC"]:
			var key: String = "ITEM_UNIQUE_%s_%s" % [unique_id.to_upper(), suffix]
			if not key in translation_keys:
				problems.append("missing translation key '%s'" % key)
	return problems


func _check_affixes(row: Dictionary, columns: PackedStringArray, kind: String) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var seen: Array[String] = []
	for column: String in columns:
		var affix_id: String = row[column]
		if affix_id in seen:
			problems.append("%s repeats affix '%s'" % [column, affix_id])
		seen.append(affix_id)
		if affix_kinds.is_empty():
			continue
		if not affix_kinds.has(affix_id):
			problems.append("%s: unknown affix '%s'" % [column, affix_id])
		elif affix_kinds[affix_id] != kind:
			problems.append("%s: '%s' is not a %s" % [column, affix_id, kind])
	return problems
