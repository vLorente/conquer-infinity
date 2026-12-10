extends GdUnitTestSuite
## Tests for UniquesImporter (tools/data_import/uniques_importer.gd).

const TEST_DIR: String = "user://test_uniques_import"
const HEADER: String = "id,item_type,base_id,effect_id,prefix_1,prefix_2,suffix_1,suffix_2"
const VALID: String = (
	"titan_skullbreaker,weapon,sword,titan_skullbreaker,"
	+ "added_physical,increased_physical,attack_speed,critical_multiplier"
)


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)


func after_test() -> void:
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))


func _import(rows: PackedStringArray, keys: PackedStringArray = []) -> UniquesImporter:
	var path: String = TEST_DIR.path_join("uniques.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(HEADER + "\n" + "\n".join(rows) + "\n")
	file.close()
	var importer: UniquesImporter = UniquesImporter.new()
	importer.translation_keys = keys
	importer.base_types = {"sword": "weapon", "band": "ring"}
	importer.affix_kinds = {
		"added_physical": "prefix",
		"increased_physical": "prefix",
		"attack_speed": "suffix",
		"critical_multiplier": "suffix",
	}
	importer.import_table(CsvTable.load_file(path))
	return importer


func _errors(rows: PackedStringArray) -> String:
	return " ".join(_import(rows).errors)


func test_valid_row_imports() -> void:
	var path: String = TEST_DIR.path_join("ok.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(HEADER + "\n" + VALID + "\n")
	file.close()
	var importer: UniquesImporter = UniquesImporter.new()
	var table: UniqueTable = importer.import_table(CsvTable.load_file(path))
	assert_array(importer.errors).is_empty()
	var unique: UniqueDef = table.build_uniques()[&"titan_skullbreaker"]
	assert_str(String(unique.base_id)).is_equal("sword")
	assert_array(unique.affix_ids).contains_exactly(
		[&"added_physical", &"increased_physical", &"attack_speed", &"critical_multiplier"]
	)
	assert_str(unique.name_key()).is_equal("ITEM_UNIQUE_TITAN_SKULLBREAKER_NAME")


func test_base_of_another_type_fails() -> void:
	assert_str(_errors([VALID.replace(",sword,", ",band,")])).contains("is not of item_type")


func test_unknown_base_fails() -> void:
	assert_str(_errors([VALID.replace(",sword,", ",axe,")])).contains("unknown base_id 'axe'")


func test_unknown_effect_fails() -> void:
	var row: String = VALID.replace(",titan_skullbreaker,", ",boom,")
	assert_str(_errors([row])).contains("unknown effect_id 'boom'")


func test_suffix_in_a_prefix_column_fails() -> void:
	var row: String = VALID.replace("added_physical", "attack_speed").replace(
		",attack_speed,critical", ",critical_multiplier,critical"
	)
	assert_str(_errors([row])).contains("'attack_speed' is not a prefix")


func test_repeated_affix_fails() -> void:
	var row: String = VALID.replace("increased_physical", "added_physical")
	assert_str(_errors([row])).contains("repeats affix 'added_physical'")


func test_duplicated_id_fails() -> void:
	assert_str(_errors([VALID, VALID])).contains("duplicated id 'titan_skullbreaker'")


func test_missing_translation_fails() -> void:
	var importer: UniquesImporter = _import([VALID], ["ITEM_UNIQUE_TITAN_SKULLBREAKER_NAME"])
	assert_str(" ".join(importer.errors)).contains("ITEM_UNIQUE_TITAN_SKULLBREAKER_DESC")


func test_generated_table_matches_the_source() -> void:
	var uniques: Dictionary[StringName, UniqueDef] = SimFixtures.uniques()
	assert_int(uniques.size()).is_equal(10)
	for unique: UniqueDef in uniques.values():
		assert_int(unique.affix_ids.size()).is_equal(4)
		assert_bool(String(unique.effect_id) in UniqueDef.EFFECTS).is_true()


func test_every_effect_has_description_values() -> void:
	var params: BalanceParams = SimFixtures.params()
	for unique: UniqueDef in SimFixtures.uniques().values():
		assert_dict(unique.description_values(params)).is_not_empty()
