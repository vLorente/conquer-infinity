extends GdUnitTestSuite
## Tests for SaveLoader (src/services/save/save_loader.gd).

const TEST_DIR: String = "user://test_saves/save_loader"

var _store: SaveStore


func before_test() -> void:
	_store = SaveStore.new(TEST_DIR, "slot_loader.json", 3)
	_store.delete_all()


func after_test() -> void:
	_store.delete_all()


func _write_raw(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_no_save_allows_writes() -> void:
	var result: SaveLoader = SaveLoader.load_from(_store, SaveMigrator.new())
	assert_int(result.status).is_equal(SaveLoader.Status.NO_SAVE)
	assert_bool(result.allows_writes()).is_true()


func test_valid_save_loads() -> void:
	_store.write({"version": SaveMigrator.CURRENT_VERSION, "account": {"max_zone_reached": 7}})
	var result: SaveLoader = SaveLoader.load_from(_store, SaveMigrator.new())
	assert_int(result.status).is_equal(SaveLoader.Status.OK)
	assert_bool(result.recovered_from_backup).is_false()
	assert_int(int(result.data["account"]["max_zone_reached"])).is_equal(7)


func test_too_new_save_blocks_writes() -> void:
	_store.write({"version": SaveMigrator.CURRENT_VERSION + 1})
	var result: SaveLoader = SaveLoader.load_from(_store, SaveMigrator.new())
	assert_int(result.status).is_equal(SaveLoader.Status.TOO_NEW)
	assert_bool(result.allows_writes()).is_false()


func test_unparseable_files_are_corrupt_and_block_writes() -> void:
	_write_raw(_store.save_path(), "not json")
	var result: SaveLoader = SaveLoader.load_from(_store, SaveMigrator.new())
	assert_int(result.status).is_equal(SaveLoader.Status.CORRUPT)
	assert_bool(result.allows_writes()).is_false()


func test_unmigratable_main_falls_back_to_valid_backup() -> void:
	_store.write({"version": SaveMigrator.CURRENT_VERSION, "n": 1})
	_store.write({"version": SaveMigrator.CURRENT_VERSION, "n": 2})
	# Main parses but has no version: it cannot be migrated.
	_write_raw(_store.save_path(), '{"n": 3}')
	var result: SaveLoader = SaveLoader.load_from(_store, SaveMigrator.new())
	assert_int(result.status).is_equal(SaveLoader.Status.OK)
	assert_bool(result.recovered_from_backup).is_true()
	assert_int(int(result.data["n"])).is_equal(1)
