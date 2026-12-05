extends GdUnitTestSuite
## Tests for ItemBasesImporter (tools/data_import/item_bases_importer.gd).

const TEST_DIR: String = "user://test_item_bases_import"
const HEADER: String = "id,item_type,damage_mult,armor_share,life_share,block_chance"


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)


func after_test() -> void:
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))


func _write(text: String) -> String:
	var path: String = TEST_DIR.path_join("bases.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	return path


func _import(rows: PackedStringArray, keys: PackedStringArray = []) -> ItemBasesImporter:
	var path: String = _write(HEADER + "\n" + "\n".join(rows) + "\n")
	var importer: ItemBasesImporter = ItemBasesImporter.new()
	importer.translation_keys = keys
	importer.import_table(CsvTable.load_file(path))
	return importer


func test_valid_rows_import() -> void:
	var path: String = _write(
		HEADER + "\nsword,weapon,1,0,0,0\nshield,offhand,0,0.2,0,0.25\nband,ring,0,0,0,0\n"
	)
	var importer: ItemBasesImporter = ItemBasesImporter.new()
	var table: ItemBaseTable = importer.import_table(CsvTable.load_file(path))
	assert_array(importer.errors).is_empty()
	var bases: Dictionary[StringName, ItemBaseDef] = table.build_bases()
	assert_int(bases.size()).is_equal(3)
	assert_str(String(bases[&"shield"].item_type)).is_equal("offhand")
	assert_float(bases[&"shield"].block_chance).is_equal_approx(0.25, 1e-9)
	assert_float(bases[&"sword"].damage_mult).is_equal_approx(1.0, 1e-9)
	assert_str(bases[&"sword"].name_key()).is_equal("ITEM_BASE_SWORD")


func test_duplicated_id_fails() -> void:
	var importer: ItemBasesImporter = _import(["a,weapon,1,0,0,0", "a,helmet,0,0.2,0.2,0"])
	assert_str(" ".join(importer.errors)).contains("duplicated id 'a'")


func test_non_snake_case_id_fails() -> void:
	var importer: ItemBasesImporter = _import(["BigSword,weapon,1,0,0,0"])
	assert_str(" ".join(importer.errors)).contains("snake_case")


func test_empty_id_fails() -> void:
	var importer: ItemBasesImporter = _import([",weapon,1,0,0,0"])
	assert_str(" ".join(importer.errors)).contains("snake_case")


func test_unknown_item_type_fails() -> void:
	var importer: ItemBasesImporter = _import(["a,belt,0,0,0,0"])
	assert_str(" ".join(importer.errors)).contains("unknown item_type 'belt'")


func test_ring_slot_is_not_an_item_type() -> void:
	var importer: ItemBasesImporter = _import(["a,ring_1,0,0,0,0"])
	assert_str(" ".join(importer.errors)).contains("unknown item_type")


func test_non_numeric_stat_fails() -> void:
	var importer: ItemBasesImporter = _import(["a,weapon,lots,0,0,0"])
	assert_str(" ".join(importer.errors)).contains("damage_mult must be a non-negative number")


func test_negative_stat_fails() -> void:
	var importer: ItemBasesImporter = _import(["a,helmet,0,-0.1,0,0"])
	assert_str(" ".join(importer.errors)).contains("armor_share must be a non-negative number")


func test_every_bad_column_is_reported() -> void:
	var importer: ItemBasesImporter = _import(["a,weapon,x,y,z,w"])
	assert_int(importer.errors.size()).is_equal(4)


func test_missing_column_fails() -> void:
	var path: String = _write("id,item_type,damage_mult\na,weapon,1\n")
	var importer: ItemBasesImporter = ItemBasesImporter.new()
	assert_object(importer.import_table(CsvTable.load_file(path))).is_null()
	assert_str(" ".join(importer.errors)).contains("missing column 'block_chance'")


func test_missing_file_fails() -> void:
	var importer: ItemBasesImporter = ItemBasesImporter.new()
	var table: ItemBaseTable = importer.import_table(
		CsvTable.load_file(TEST_DIR.path_join("none.csv"))
	)
	assert_object(table).is_null()
	assert_array(importer.errors).is_not_empty()


func test_missing_translation_key_fails() -> void:
	var importer: ItemBasesImporter = _import(
		["a,weapon,1,0,0,0", "b,helmet,0,0.2,0.2,0"], ["ITEM_BASE_A"]
	)
	var text: String = " ".join(importer.errors)
	assert_str(text).contains("missing translation key 'ITEM_BASE_B'")
	assert_str(text).not_contains("ITEM_BASE_A'")


func test_errors_return_null_table() -> void:
	var path: String = _write(HEADER + "\na,weapon,1,0,0,0\nb,belt,0,0,0,0\n")
	var importer: ItemBasesImporter = ItemBasesImporter.new()
	assert_object(importer.import_table(CsvTable.load_file(path))).is_null()


func test_generated_table_loads_through_registry() -> void:
	var bases: Dictionary[StringName, ItemBaseDef] = DataRegistry.load_item_bases(
		"res://data/generated/item_bases.tres"
	)
	assert_bool(bases.is_empty()).is_false()
	assert_str(String(bases[&"warrior_sword"].item_type)).is_equal("weapon")
	var types: Dictionary = {}
	for base: ItemBaseDef in bases.values():
		assert_bool(String(base.item_type) in ItemBaseDef.ITEM_TYPES).is_true()
		types[String(base.item_type)] = true
	assert_array(types.keys()).contains_exactly_in_any_order(Array(ItemBaseDef.ITEM_TYPES))


func test_generated_table_matches_source() -> void:
	var importer: ItemBasesImporter = ItemBasesImporter.new()
	var table: ItemBaseTable = importer.import_table(
		CsvTable.load_file("res://data/source/item_bases.csv")
	)
	assert_array(importer.errors).is_empty()
	var generated: Dictionary[StringName, ItemBaseDef] = DataRegistry.load_item_bases(
		"res://data/generated/item_bases.tres"
	)
	var source: Dictionary[StringName, ItemBaseDef] = table.build_bases()
	assert_array(generated.keys()).contains_exactly_in_any_order(source.keys())
	for base_id: StringName in source:
		assert_float(generated[base_id].armor_share).is_equal(source[base_id].armor_share)
		assert_float(generated[base_id].life_share).is_equal(source[base_id].life_share)
