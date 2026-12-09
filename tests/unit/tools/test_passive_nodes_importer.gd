extends GdUnitTestSuite
## Tests for PassiveNodesImporter (tools/data_import/passive_nodes_importer.gd).

const TEST_DIR: String = "user://test_passive_nodes_import"
const HEADER: String = "id,class_id,branch,kind,max_ranks,stat,value_per_rank,requires"


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)


func after_test() -> void:
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))


func _import(rows: PackedStringArray, keys: PackedStringArray = []) -> PassiveNodesImporter:
	var path: String = TEST_DIR.path_join("nodes.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(HEADER + "\n" + "\n".join(rows) + "\n")
	file.close()
	var importer: PassiveNodesImporter = PassiveNodesImporter.new()
	importer.translation_keys = keys
	importer.import_table(CsvTable.load_file(path))
	return importer


func test_valid_rows_import() -> void:
	var path: String = TEST_DIR.path_join("ok.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(
		(
			HEADER
			+ "\na,warrior,might,minor,10,damage_pct,0.04,"
			+ "\nb,warrior,might,mastery,-1,damage_pct,0.04,a\n"
		)
	)
	file.close()
	var importer: PassiveNodesImporter = PassiveNodesImporter.new()
	var table: PassiveNodeTable = importer.import_table(CsvTable.load_file(path))
	assert_array(importer.errors).is_empty()
	var nodes: Dictionary[StringName, PassiveNodeDef] = table.build_nodes()
	assert_int(nodes.size()).is_equal(2)
	assert_bool(nodes[&"b"].is_unlimited()).is_true()
	assert_array(nodes[&"b"].requires).contains_exactly([&"a"])
	assert_str(nodes[&"a"].name_key()).is_equal("NODE_A_NAME")


func test_duplicated_id_fails() -> void:
	var importer: PassiveNodesImporter = _import(
		["a,warrior,might,minor,10,damage_pct,0.04,", "a,warrior,might,minor,5,click_pct,0.1,"]
	)
	assert_str(" ".join(importer.errors)).contains("duplicated id")


func test_unknown_kind_and_stat_fail() -> void:
	var importer: PassiveNodesImporter = _import(["a,warrior,might,huge,10,luck,0.04,"])
	var text: String = " ".join(importer.errors)
	assert_str(text).contains("unknown kind")
	assert_str(text).contains("unknown stat")


func test_rank_limits_per_kind() -> void:
	var importer: PassiveNodesImporter = _import(
		["a,warrior,might,minor,0,damage_pct,0.04,", "b,warrior,might,mastery,5,damage_pct,0.04,"]
	)
	var text: String = " ".join(importer.errors)
	assert_str(text).contains("max_ranks must be 1..10")
	assert_str(text).contains("mastery nodes must have max_ranks -1")


func test_non_positive_value_fails() -> void:
	var importer: PassiveNodesImporter = _import(["a,warrior,might,minor,10,damage_pct,0,"])
	assert_str(" ".join(importer.errors)).contains("value_per_rank")


func test_unknown_requirement_fails() -> void:
	var importer: PassiveNodesImporter = _import(["a,warrior,might,minor,10,damage_pct,0.04,zz"])
	assert_str(" ".join(importer.errors)).contains("unknown node 'zz'")


func test_missing_translation_keys_fail() -> void:
	var importer: PassiveNodesImporter = _import(
		["a,warrior,might,minor,10,damage_pct,0.04,"], ["NODE_A_NAME"]
	)
	assert_str(" ".join(importer.errors)).contains("NODE_A_DESC")


func test_generated_table_matches_source() -> void:
	var nodes: Dictionary[StringName, PassiveNodeDef] = DataRegistry.load_passive_nodes(
		"res://data/generated/passive_nodes.tres"
	)
	assert_bool(nodes.has(&"warrior_might_mastery")).is_true()
	assert_bool(nodes[&"warrior_might_mastery"].is_unlimited()).is_true()


func test_mastery_must_require_whole_branch() -> void:
	var importer: PassiveNodesImporter = _import(
		[
			"a,warrior,might,minor,10,damage_pct,0.04,",
			"b,warrior,might,minor,10,click_pct,0.1,",
			"m,warrior,might,mastery,-1,damage_pct,0.04,a",
		]
	)
	assert_str(" ".join(importer.errors)).contains("must require every node of its branch")


func test_self_requirement_fails() -> void:
	var importer: PassiveNodesImporter = _import(["a,warrior,might,minor,10,damage_pct,0.04,a"])
	assert_str(" ".join(importer.errors)).contains("requires itself")


func test_requirement_from_other_class_fails() -> void:
	var importer: PassiveNodesImporter = _import(
		["a,ranger,might,minor,10,damage_pct,0.04,", "b,warrior,might,minor,10,damage_pct,0.04,a"]
	)
	assert_str(" ".join(importer.errors)).contains("of another class")


func test_empty_branch_fails() -> void:
	var importer: PassiveNodesImporter = _import(["a,warrior,,minor,10,damage_pct,0.04,"])
	assert_str(" ".join(importer.errors)).contains("empty branch")


func _import_with_points(rows: PackedStringArray) -> PassiveNodesImporter:
	var path: String = TEST_DIR.path_join("points.csv")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(HEADER + ",branch_points\n" + "\n".join(rows) + "\n")
	file.close()
	var importer: PassiveNodesImporter = PassiveNodesImporter.new()
	importer.import_table(CsvTable.load_file(path))
	return importer


func test_branch_points_import_and_default_to_zero() -> void:
	var importer: PassiveNodesImporter = _import_with_points(
		[
			"a,warrior,might,minor,10,damage_pct,0.04,,",
			"n,warrior,might,notable,1,seismic_impact,0.25,,5",
			"m,warrior,might,mastery,-1,damage_pct,0.04,a,",
		]
	)
	assert_array(importer.errors).is_empty()
	var path: String = TEST_DIR.path_join("points.csv")
	var table: PassiveNodeTable = PassiveNodesImporter.new().import_table(CsvTable.load_file(path))
	var nodes: Dictionary[StringName, PassiveNodeDef] = table.build_nodes()
	assert_int(nodes[&"n"].branch_points).is_equal(5)
	assert_int(nodes[&"a"].branch_points).is_equal(0)


func test_negative_branch_points_fail() -> void:
	var importer: PassiveNodesImporter = _import_with_points(
		["n,warrior,might,notable,1,seismic_impact,0.25,,-1"]
	)
	assert_str(" ".join(importer.errors)).contains("branch_points")


func test_mastery_ignores_notables_and_keystones_of_its_branch() -> void:
	var importer: PassiveNodesImporter = _import_with_points(
		[
			"a,warrior,might,minor,10,damage_pct,0.04,,",
			"k,warrior,might,keystone,1,resolute_technique,0.6,,5",
			"m,warrior,might,mastery,-1,damage_pct,0.04,a,",
		]
	)
	assert_array(importer.errors).is_empty()
