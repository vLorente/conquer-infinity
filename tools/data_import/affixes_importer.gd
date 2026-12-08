class_name AffixesImporter
extends RefCounted
## Builds an [AffixTable] from data/source/affixes.csv.
##
## Validation: required columns, known kind and stat, Tier 1..10, unique (id, tier),
## one kind and stat per affix id, min_value <= max_value, positive values,
## translation keys present.

const SOURCE_FILE: String = "affixes.csv"
const OUTPUT_FILE: String = "affixes.tres"
const REQUIRED_COLUMNS: PackedStringArray = [
	"id", "kind", "stat", "tier", "min_ilvl", "min_value", "max_value"
]
const MIN_TIER: int = 1
const MAX_TIER: int = 10

## Validation errors of the last import. Empty means success.
var errors: PackedStringArray = PackedStringArray()
## Translation keys known to the game; when empty, translations are not checked.
var translation_keys: PackedStringArray = PackedStringArray()


## Converts [param table] into an AffixTable. Returns null when validation fails.
func import_table(table: CsvTable) -> AffixTable:
	errors = table.errors.duplicate()
	for column: String in REQUIRED_COLUMNS:
		if not table.has_column(column):
			errors.append("%s: missing column '%s'" % [table.path, column])
	if not errors.is_empty():
		return null
	var result: AffixTable = AffixTable.new()
	var seen: Dictionary[String, bool] = {}
	var shape: Dictionary[String, String] = {}
	for row: Dictionary in table.rows:
		var where: String = "%s:%d" % [table.path, row["_line"]]
		var problems: PackedStringArray = _check_row(row)
		var affix_id: String = row["id"]
		var tier_key: String = "%s#%s" % [affix_id, row["tier"]]
		if seen.has(tier_key):
			problems.append("duplicated Tier %s for '%s'" % [row["tier"], affix_id])
		var kind_stat: String = "%s/%s" % [row["kind"], row["stat"]]
		if shape.has(affix_id) and shape[affix_id] != kind_stat:
			problems.append("'%s' changes kind or stat between Tiers" % affix_id)
		if not problems.is_empty():
			for problem: String in problems:
				errors.append("%s: %s" % [where, problem])
			continue
		seen[tier_key] = true
		shape[affix_id] = kind_stat
		(
			result
			. rows
			. append(
				{
					"id": affix_id,
					"kind": row["kind"],
					"stat": row["stat"],
					"tier": String(row["tier"]).to_int(),
					"min_ilvl": String(row["min_ilvl"]).to_int(),
					"min_value": String(row["min_value"]).to_float(),
					"max_value": String(row["max_value"]).to_float(),
				}
			)
		)
	return result if errors.is_empty() else null


func _check_row(row: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var affix_id: String = row["id"]
	if affix_id.is_empty() or affix_id != affix_id.to_snake_case():
		problems.append("id must be non-empty snake_case, got '%s'" % affix_id)
	if not row["kind"] in AffixDef.KINDS:
		problems.append("unknown kind '%s'" % row["kind"])
	if not row["stat"] in AffixDef.STATS:
		problems.append("unknown stat '%s'" % row["stat"])
	var tier_text: String = row["tier"]
	if not tier_text.is_valid_int() or tier_text.to_int() < MIN_TIER:
		problems.append("tier must be %d..%d, got '%s'" % [MIN_TIER, MAX_TIER, tier_text])
	elif tier_text.to_int() > MAX_TIER:
		problems.append("tier must be %d..%d, got '%s'" % [MIN_TIER, MAX_TIER, tier_text])
	var ilvl_text: String = row["min_ilvl"]
	if not ilvl_text.is_valid_int() or ilvl_text.to_int() < 1:
		problems.append("min_ilvl must be a positive integer, got '%s'" % ilvl_text)
	var low: String = row["min_value"]
	var high: String = row["max_value"]
	if not low.is_valid_float() or not high.is_valid_float() or low.to_float() <= 0.0:
		problems.append("min_value and max_value must be positive numbers")
	elif low.to_float() > high.to_float():
		problems.append("min_value must not exceed max_value")
	var key: String = "AFFIX_%s" % affix_id.to_upper()
	if not translation_keys.is_empty() and not key in translation_keys:
		problems.append("missing translation key '%s'" % key)
	return problems
