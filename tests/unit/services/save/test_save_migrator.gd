extends GdUnitTestSuite
## Tests for SaveMigrator (src/services/save/save_migrator.gd).


func _v1_add_gold(data: Dictionary) -> Dictionary:
	data["gold"] = 0
	return data


func _v2_add_gold_text(data: Dictionary) -> Dictionary:
	data["gold_text"] = "gold=%d" % data["gold"]
	return data


func _v1_add_flag(data: Dictionary) -> Dictionary:
	data["added"] = true
	return data


func test_current_version_passes_through_unchanged() -> void:
	var migrator: SaveMigrator = SaveMigrator.new()
	var data: Dictionary = {"version": SaveMigrator.CURRENT_VERSION, "account": {"a": 1}}
	assert_dict(migrator.migrate(data)).is_equal(data)
	assert_str(migrator.last_error).is_empty()


func test_migration_chain_runs_in_order() -> void:
	var migrations: Dictionary[int, Callable] = {1: _v1_add_gold, 2: _v2_add_gold_text}
	var migrator: SaveMigrator = SaveMigrator.new(3, migrations)
	var result: Dictionary = migrator.migrate({"version": 1})
	assert_int(int(result["version"])).is_equal(3)
	assert_str(result["gold_text"]).is_equal("gold=0")


func test_migration_does_not_mutate_input() -> void:
	var migrations: Dictionary[int, Callable] = {1: _v1_add_flag}
	var original: Dictionary = {"version": 1}
	SaveMigrator.new(2, migrations).migrate(original)
	assert_dict(original).not_contains_keys(["added"])


func test_newer_save_is_rejected() -> void:
	var migrator: SaveMigrator = SaveMigrator.new()
	assert_dict(migrator.migrate({"version": SaveMigrator.CURRENT_VERSION + 1})).is_empty()
	assert_str(migrator.last_error).contains("newer")


func test_missing_version_is_rejected() -> void:
	var migrator: SaveMigrator = SaveMigrator.new()
	assert_dict(migrator.migrate({"account": {}})).is_empty()
	assert_str(migrator.last_error).contains("no version")


func test_missing_migration_step_is_rejected() -> void:
	var migrator: SaveMigrator = SaveMigrator.new(99, {})
	assert_dict(migrator.migrate({"version": 1})).is_empty()
	assert_str(migrator.last_error).contains("from version 1")
