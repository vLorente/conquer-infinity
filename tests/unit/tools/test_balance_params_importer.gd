extends GdUnitTestSuite
## Tests for CsvTable and BalanceParamsImporter (tools/data_import/).

const TEST_DIR: String = "user://test_data_import"


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)


func after_test() -> void:
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))


func _write_csv(file_name: String, lines: PackedStringArray) -> String:
	var path: String = TEST_DIR.path_join(file_name)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	return path


## A value that satisfies the schema of [param key].
func _valid_value(key: String) -> String:
	var rule: Array = BalanceParams.SCHEMA[key]
	var value: float = minf(maxf(float(rule[0]), 1.0), float(rule[1]))
	return str(int(value)) if rule[2] else str(value)


func _valid_lines() -> PackedStringArray:
	var lines: PackedStringArray = ["group,key,value,description"]
	for key: String in BalanceParams.keys():
		lines.append("g,%s,%s,desc" % [key, _valid_value(key)])
	return lines


func _import(lines: PackedStringArray) -> BalanceParamsImporter:
	var importer: BalanceParamsImporter = BalanceParamsImporter.new()
	importer.import_table(CsvTable.load_file(_write_csv("params.csv", lines)))
	return importer


func test_valid_file_produces_params() -> void:
	var importer: BalanceParamsImporter = BalanceParamsImporter.new()
	var table: CsvTable = CsvTable.load_file(_write_csv("params.csv", _valid_lines()))
	var params: BalanceParams = importer.import_table(table)
	assert_array(Array(importer.errors)).is_empty()
	assert_int(params.values.size()).is_equal(BalanceParams.keys().size())
	assert_float(params.get_value(&"enemy_life_growth_t1")).is_equal(1.0)


func test_quoted_descriptions_with_commas_are_supported() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines[1] = 'g,%s,2,"desc, with comma"' % BalanceParams.keys()[0]
	assert_array(Array(_import(lines).errors)).is_empty()


func test_duplicated_key_is_rejected() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines.append("g,enemy_life_base,2,dup")
	assert_str(" ".join(_import(lines).errors)).contains("duplicated key 'enemy_life_base'")


func test_non_numeric_value_is_rejected() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines[1] = "g,%s,1;5,desc" % BalanceParams.keys()[0]
	assert_str(" ".join(_import(lines).errors)).contains("is not a number")


func test_missing_key_is_rejected() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines.remove_at(lines.size() - 1)
	var missing: String = BalanceParams.keys()[BalanceParams.keys().size() - 1]
	assert_str(" ".join(_import(lines).errors)).contains("missing key '%s'" % missing)


func test_unknown_key_is_rejected() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines.append("g,not_a_param,1,desc")
	assert_str(" ".join(_import(lines).errors)).contains("unknown key 'not_a_param'")


func test_missing_column_is_rejected() -> void:
	var lines: PackedStringArray = ["group,name,amount", "g,x,1"]
	assert_str(" ".join(_import(lines).errors)).contains("missing column 'key'")


func test_wrong_column_count_is_reported_with_line() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines.append("g,only_two")
	assert_str(" ".join(_import(lines).errors)).contains(":%d: expected 4 columns" % lines.size())


func _replace_value(lines: PackedStringArray, key: String, value: String) -> PackedStringArray:
	for i: int in lines.size():
		if lines[i].begins_with("g,%s," % key):
			lines[i] = "g,%s,%s,desc" % [key, value]
	return lines


func test_value_below_minimum_is_rejected() -> void:
	var lines: PackedStringArray = _replace_value(_valid_lines(), "gold_divisor", "0")
	assert_str(" ".join(_import(lines).errors)).contains("'gold_divisor' = 0.0 is outside")


func test_fraction_above_one_is_rejected() -> void:
	var lines: PackedStringArray = _replace_value(_valid_lines(), "offline_efficiency", "1.5")
	assert_str(" ".join(_import(lines).errors)).contains("'offline_efficiency' = 1.5 is outside")


func test_growth_below_one_is_rejected() -> void:
	var lines: PackedStringArray = _replace_value(_valid_lines(), "xp_cost_growth", "0.9")
	assert_str(" ".join(_import(lines).errors)).contains("'xp_cost_growth' = 0.9 is outside")


func test_non_integer_for_integer_key_is_rejected() -> void:
	var lines: PackedStringArray = _replace_value(_valid_lines(), "enemies_per_zone", "9.5")
	assert_str(" ".join(_import(lines).errors)).contains("'enemies_per_zone' must be an integer")


func test_empty_key_is_rejected() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines.append("g,,1,desc")
	assert_str(" ".join(_import(lines).errors)).contains("empty key")


func test_duplicate_of_invalid_row_is_still_reported() -> void:
	var lines: PackedStringArray = _replace_value(_valid_lines(), "gold_divisor", "abc")
	lines.append("g,gold_divisor,2,desc")
	assert_str(" ".join(_import(lines).errors)).contains("duplicated key 'gold_divisor'")


func test_header_with_bom_and_spaces_is_accepted() -> void:
	var lines: PackedStringArray = _valid_lines()
	lines[0] = "\ufeffgroup, key ,value,description"
	assert_array(Array(_import(lines).errors)).is_empty()


func test_crlf_line_endings_are_accepted() -> void:
	var path: String = TEST_DIR.path_join("crlf.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("\r\n".join(_valid_lines()) + "\r\n")
	file.close()
	var importer: BalanceParamsImporter = BalanceParamsImporter.new()
	assert_object(importer.import_table(CsvTable.load_file(path))).is_not_null()
	assert_array(Array(importer.errors)).is_empty()


func test_committed_source_file_is_valid() -> void:
	var importer: BalanceParamsImporter = BalanceParamsImporter.new()
	importer.import_table(CsvTable.load_file("res://data/source/balance_params.csv"))
	assert_array(Array(importer.errors)).is_empty()
