extends GdUnitTestSuite
## Tests for SaveStore (src/services/save/save_store.gd).

const TEST_DIR: String = "user://test_saves/save_store"

var _store: SaveStore


func before_test() -> void:
	_store = SaveStore.new(TEST_DIR, "slot_test.json", 3)
	_store.delete_all()


func after_test() -> void:
	_store.delete_all()


func test_read_without_save_returns_empty() -> void:
	assert_bool(_store.has_save()).is_false()
	assert_dict(_store.read()).is_empty()


func test_write_then_read_roundtrip() -> void:
	assert_int(_store.write({"version": 1, "value": "hello"})).is_equal(OK)
	assert_bool(_store.has_save()).is_true()
	assert_dict(_store.read()).contains_key_value("value", "hello")


func test_write_leaves_no_temporary_file() -> void:
	_store.write({"version": 1})
	assert_bool(FileAccess.file_exists(_store.save_path() + SaveStore.TEMP_SUFFIX)).is_false()


func test_backups_rotate_and_keep_last_three() -> void:
	for i: int in range(1, 6):
		_store.write({"version": 1, "n": i})
	assert_int(int(_store.read()["n"])).is_equal(5)
	for index: int in range(1, 4):
		var text: String = FileAccess.get_file_as_string(_store.backup_path(index))
		var data: Dictionary = JSON.parse_string(text)
		assert_int(int(data["n"])).is_equal(5 - index)
	assert_bool(FileAccess.file_exists(_store.backup_path(4))).is_false()


func test_corrupt_main_save_recovers_from_newest_backup() -> void:
	_store.write({"version": 1, "n": 1})
	_store.write({"version": 1, "n": 2})
	var file: FileAccess = FileAccess.open(_store.save_path(), FileAccess.WRITE)
	file.store_string("{ this is not json")
	file.close()
	assert_int(int(_store.read()["n"])).is_equal(1)


func test_delete_all_removes_everything() -> void:
	_store.write({"version": 1})
	_store.write({"version": 1})
	_store.delete_all()
	assert_bool(_store.has_save()).is_false()


func test_floats_roundtrip_bit_exactly() -> void:
	# Full-precision JSON keeps 17 significant digits (Architecture doc §7).
	var value: BigNumber = BigNumber.from_float(1.18).pow_float(149.0)
	_store.write({"version": 1, "gold": value.to_array(), "ratio": 0.1 + 0.2})
	var loaded: Dictionary = _store.read()
	var restored: BigNumber = BigNumber.from_array(loaded["gold"])
	assert_float(restored.mantissa).is_equal(value.mantissa)
	assert_int(restored.exponent).is_equal(value.exponent)
	assert_float(float(loaded["ratio"])).is_equal(0.1 + 0.2)


func test_write_into_invalid_directory_fails_and_keeps_nothing() -> void:
	# A regular file where the directory should be makes the write impossible.
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var blocker: String = TEST_DIR.path_join("blocker")
	var file: FileAccess = FileAccess.open(blocker, FileAccess.WRITE)
	file.store_string("x")
	file.close()
	var broken: SaveStore = SaveStore.new(blocker, "slot.json", 3)
	assert_int(broken.write({"version": 1})).is_not_equal(OK)
	assert_bool(broken.has_save()).is_false()
	DirAccess.remove_absolute(blocker)


func test_corrupt_main_save_is_not_rotated_into_backups() -> void:
	_store.write({"version": 1, "n": 1})
	_store.write({"version": 1, "n": 2})  # bak1 = n1
	var file: FileAccess = FileAccess.open(_store.save_path(), FileAccess.WRITE)
	file.store_string("garbage")
	file.close()
	_store.write({"version": 1, "n": 3})  # corrupt main must not become bak1
	assert_int(int(SaveStore.read_json(_store.backup_path(1))["n"])).is_equal(1)
	assert_int(int(_store.read()["n"])).is_equal(3)


func test_missing_main_with_backup_recovers() -> void:
	_store.write({"version": 1, "n": 1})
	_store.write({"version": 1, "n": 2})
	DirAccess.remove_absolute(_store.save_path())
	assert_int(int(_store.read()["n"])).is_equal(1)


func test_complete_temp_file_is_used_when_main_is_missing() -> void:
	_store.write({"version": 1, "n": 1})
	DirAccess.rename_absolute(_store.save_path(), _store.save_path() + SaveStore.TEMP_SUFFIX)
	assert_int(int(_store.read()["n"])).is_equal(1)


func test_zero_backups_writes_only_main() -> void:
	var no_backups: SaveStore = SaveStore.new(TEST_DIR, "slot_nobak.json", 0)
	no_backups.write({"version": 1})
	no_backups.write({"version": 1})
	assert_bool(FileAccess.file_exists(no_backups.save_path() + ".bak1")).is_false()
	no_backups.delete_all()
