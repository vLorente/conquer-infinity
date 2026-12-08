extends GdUnitTestSuite
## Save schema migrations: v1 → v2 (run becomes a RunState) and v2 → v3 (life).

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


func test_v2_run_gets_full_life() -> void:
	var data: Dictionary = {"version": 2, "account": {}, "run": {"zone": 7}, "rng": {}}
	var migrated: Dictionary = SaveMigrator.new().migrate(data)
	assert_int(int(migrated["version"])).is_equal(SaveMigrator.CURRENT_VERSION)
	assert_float(float(migrated["run"]["life_fraction"])).is_equal(1.0)
	assert_int(int(migrated["run"]["zone"])).is_equal(7)


func test_v2_empty_run_stays_empty() -> void:
	var data: Dictionary = {"version": 2, "account": {}, "run": {}, "rng": {}}
	assert_dict(SaveMigrator.migrate_v2_to_v3(data)["run"]).is_empty()


func test_v2_fixture_loads_with_full_life() -> void:
	var data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://tests/fixtures/saves/save_v2.json")
	)
	var migrator: SaveMigrator = SaveMigrator.new()
	var migrated: Dictionary = migrator.migrate(data)
	assert_str(migrator.last_error).is_empty()
	var run: RunState = RunState.from_dict(migrated["run"])
	assert_int(run.zone).is_equal(48)
	assert_int(run.total_ranks).is_equal(20)
	assert_float(run.life_fraction).is_equal(1.0)
	assert_float(run.gold.to_float()).is_equal_approx(420000.0, 1e-6)


func test_v3_gets_empty_inventory_and_chests() -> void:
	var data: Dictionary = {
		"version": 3, "account": {"max_zone_reached": 60}, "run": {"zone": 60}, "rng": {}
	}
	var migrated: Dictionary = SaveMigrator.new().migrate(data)
	assert_int(int(migrated["version"])).is_equal(4)
	assert_dict(migrated["account"]["inventory"]).is_empty()
	assert_array(migrated["run"]["boss_chests_claimed"]).is_empty()
	assert_int(int(migrated["account"]["max_zone_reached"])).is_equal(60)


func test_migrated_v3_save_gets_the_starter_set() -> void:
	var data: Dictionary = {"version": 3, "account": {}, "run": {"zone": 5}, "rng": {}}
	var migrated: Dictionary = SaveMigrator.new().migrate(data)
	var session: GameSession = GameSession.from_snapshot(SimFixtures.data(), migrated)
	assert_int(session.account.inventory.equipped_items().size()).is_equal(6)
	assert_int(session.run.zone).is_equal(5)


func test_v3_fixture_loads_with_starter_set_and_keeps_the_run() -> void:
	var data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://tests/fixtures/saves/save_v3.json")
	)
	var migrator: SaveMigrator = SaveMigrator.new()
	var migrated: Dictionary = migrator.migrate(data)
	assert_str(migrator.last_error).is_empty()
	var session: GameSession = GameSession.from_snapshot(SimFixtures.data(), migrated)
	assert_int(session.account.inventory.equipped_items().size()).is_equal(6)
	assert_int(session.run.zone).is_equal(61)
	assert_int(session.run.total_ranks).is_equal(90)
	assert_float(session.run.life_fraction).is_equal_approx(0.75, 1e-9)
	assert_float(session.run.gold.to_float()).is_equal_approx(6.5e6, 1e-3)
	assert_bool(50 in session.account.defeated_boss_zones).is_true()
