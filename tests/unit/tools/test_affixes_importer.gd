extends GdUnitTestSuite
## Tests for AffixesImporter (tools/data_import/affixes_importer.gd).

const TEST_DIR: String = "user://test_affixes_import"
const HEADER: String = "id,kind,stat,tier,min_ilvl,min_value,max_value"


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)


func after_test() -> void:
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))


func _write(text: String) -> String:
	var path: String = TEST_DIR.path_join("affixes.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	return path


func _import(rows: PackedStringArray, keys: PackedStringArray = []) -> AffixesImporter:
	var path: String = _write(HEADER + "\n" + "\n".join(rows) + "\n")
	var importer: AffixesImporter = AffixesImporter.new()
	importer.translation_keys = keys
	importer.import_table(CsvTable.load_file(path))
	return importer


func _errors(rows: PackedStringArray) -> String:
	return " ".join(_import(rows).errors)


func test_valid_rows_import() -> void:
	var path: String = _write(
		(
			HEADER
			+ "\nphys,prefix,added_damage,10,1,0.04,0.08"
			+ "\nphys,prefix,added_damage,1,90,0.5,0.6"
			+ "\nspeed,suffix,attack_speed_pct,10,1,0.02,0.02\n"
		)
	)
	var importer: AffixesImporter = AffixesImporter.new()
	var table: AffixTable = importer.import_table(CsvTable.load_file(path))
	assert_array(importer.errors).is_empty()
	var affixes: Array[AffixDef] = table.build_affixes()
	assert_int(affixes.size()).is_equal(3)
	assert_int(affixes[1].tier).is_equal(1)
	assert_int(affixes[1].min_ilvl).is_equal(90)
	assert_float(affixes[1].max_value).is_equal_approx(0.6, 1e-9)
	assert_str(String(affixes[2].kind)).is_equal("suffix")
	assert_str(affixes[0].text_key()).is_equal("AFFIX_PHYS")


func test_duplicated_tier_fails() -> void:
	var text: String = _errors(
		["a,prefix,damage_pct,10,1,0.1,0.2", "a,prefix,damage_pct,10,1,0.2,0.3"]
	)
	assert_str(text).contains("duplicated Tier 10 for 'a'")


func test_same_tier_of_different_affixes_is_valid() -> void:
	var importer: AffixesImporter = _import(
		["a,prefix,damage_pct,10,1,0.1,0.2", "b,suffix,click_pct,10,1,0.1,0.2"]
	)
	assert_array(importer.errors).is_empty()


func test_unknown_kind_fails() -> void:
	assert_str(_errors(["a,implicit,damage_pct,10,1,0.1,0.2"])).contains("unknown kind")


func test_unknown_stat_fails() -> void:
	assert_str(_errors(["a,prefix,luck,10,1,0.1,0.2"])).contains("unknown stat 'luck'")


func test_tier_out_of_range_fails() -> void:
	assert_str(_errors(["a,prefix,damage_pct,0,1,0.1,0.2"])).contains("tier must be 1..10")
	assert_str(_errors(["a,prefix,damage_pct,11,1,0.1,0.2"])).contains("tier must be 1..10")


func test_non_integer_tier_fails() -> void:
	assert_str(_errors(["a,prefix,damage_pct,x,1,0.1,0.2"])).contains("tier must be 1..10")


func test_tier_limits_are_valid() -> void:
	var importer: AffixesImporter = _import(
		["a,prefix,damage_pct,1,1,0.1,0.2", "a,prefix,damage_pct,10,1,0.1,0.2"]
	)
	assert_array(importer.errors).is_empty()


func test_bad_min_ilvl_fails() -> void:
	assert_str(_errors(["a,prefix,damage_pct,10,0,0.1,0.2"])).contains("min_ilvl")
	assert_str(_errors(["a,prefix,damage_pct,10,1.5,0.1,0.2"])).contains("min_ilvl")


func test_non_numeric_values_fail() -> void:
	assert_str(_errors(["a,prefix,damage_pct,10,1,low,0.2"])).contains(
		"min_value and max_value must be positive numbers"
	)
	assert_str(_errors(["a,prefix,damage_pct,10,1,0.1,high"])).contains(
		"min_value and max_value must be positive numbers"
	)


func test_non_positive_min_value_fails() -> void:
	assert_str(_errors(["a,prefix,damage_pct,10,1,0,0.2"])).contains("must be positive numbers")


func test_min_above_max_fails() -> void:
	assert_str(_errors(["a,prefix,damage_pct,10,1,0.3,0.2"])).contains(
		"min_value must not exceed max_value"
	)


func test_kind_change_between_tiers_fails() -> void:
	var text: String = _errors(
		["a,prefix,damage_pct,10,1,0.1,0.2", "a,suffix,damage_pct,9,1,0.2,0.3"]
	)
	assert_str(text).contains("'a' changes kind or stat between Tiers")


func test_stat_change_between_tiers_fails() -> void:
	var text: String = _errors(
		["a,prefix,damage_pct,10,1,0.1,0.2", "a,prefix,added_damage,9,1,0.2,0.3"]
	)
	assert_str(text).contains("changes kind or stat between Tiers")


func test_bad_id_fails() -> void:
	assert_str(_errors(["Bad Id,prefix,damage_pct,10,1,0.1,0.2"])).contains("snake_case")


func test_missing_translation_key_fails() -> void:
	var importer: AffixesImporter = _import(
		["a,prefix,damage_pct,10,1,0.1,0.2", "b,suffix,click_pct,10,1,0.1,0.2"], ["AFFIX_A"]
	)
	var text: String = " ".join(importer.errors)
	assert_str(text).contains("missing translation key 'AFFIX_B'")
	assert_str(text).not_contains("'AFFIX_A'")


func test_missing_column_fails() -> void:
	var path: String = _write("id,kind,stat,tier\na,prefix,damage_pct,10\n")
	var importer: AffixesImporter = AffixesImporter.new()
	assert_object(importer.import_table(CsvTable.load_file(path))).is_null()
	assert_str(" ".join(importer.errors)).contains("missing column 'min_ilvl'")


func test_errors_return_null_table() -> void:
	var path: String = _write(HEADER + "\na,prefix,damage_pct,10,1,0.1,0.2\nb,x,y,0,0,0,0\n")
	var importer: AffixesImporter = AffixesImporter.new()
	assert_object(importer.import_table(CsvTable.load_file(path))).is_null()


func test_generated_table_loads_through_registry() -> void:
	var affixes: Array[AffixDef] = DataRegistry.load_affixes("res://data/generated/affixes.tres")
	assert_array(affixes).is_not_empty()
	var kinds: Dictionary = {}
	for affix: AffixDef in affixes:
		assert_bool(String(affix.stat) in AffixDef.STATS).is_true()
		assert_int(affix.tier).is_between(1, 10)
		assert_float(affix.min_value).is_less_equal(affix.max_value)
		kinds[String(affix.kind)] = true
	assert_array(kinds.keys()).contains_exactly_in_any_order(Array(AffixDef.KINDS))


func test_generated_table_matches_source() -> void:
	var importer: AffixesImporter = AffixesImporter.new()
	var table: AffixTable = importer.import_table(
		CsvTable.load_file("res://data/source/affixes.csv")
	)
	assert_array(importer.errors).is_empty()
	var generated: Array[AffixDef] = DataRegistry.load_affixes("res://data/generated/affixes.tres")
	var source: Array[AffixDef] = table.build_affixes()
	assert_int(generated.size()).is_equal(source.size())
	for index: int in source.size():
		assert_str(String(generated[index].id)).is_equal(String(source[index].id))
		assert_int(generated[index].tier).is_equal(source[index].tier)
		assert_float(generated[index].min_value).is_equal(source[index].min_value)
