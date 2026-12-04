extends GdUnitTestSuite
## Migration v1 → v2: the "run" key becomes a RunState dictionary.

const FIXTURE_V1: String = "res://tests/fixtures/saves/save_v1.json"


func _fixture() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIXTURE_V1))


func test_v1_fixture_migrates_to_current_version() -> void:
	var migrator: SaveMigrator = SaveMigrator.new()
	var migrated: Dictionary = migrator.migrate(_fixture())
	assert_str(migrator.last_error).is_empty()
	assert_int(int(migrated["version"])).is_equal(SaveMigrator.CURRENT_VERSION)
	assert_int(AccountState.from_dict(migrated["account"]).max_zone_reached).is_equal(12)
	var run: RunState = RunState.from_dict(migrated["run"])
	assert_int(run.zone).is_equal(1)
	assert_bool(run.xp.is_zero()).is_true()
	assert_float(float(migrated["saved_at_unix"])).is_equal(1765000000.0)


func test_missing_or_invalid_run_becomes_empty_dictionary() -> void:
	var data: Dictionary = _fixture()
	data.erase("run")
	assert_dict(SaveMigrator.migrate_v1_to_v2(data)["run"]).is_empty()
	data["run"] = "garbage"
	assert_dict(SaveMigrator.migrate_v1_to_v2(data)["run"]).is_empty()


func test_migration_does_not_mutate_input() -> void:
	var data: Dictionary = _fixture()
	data.erase("run")
	SaveMigrator.migrate_v1_to_v2(data)
	assert_bool(data.has("run")).is_false()
