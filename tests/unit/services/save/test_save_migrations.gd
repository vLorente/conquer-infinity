extends GdUnitTestSuite
## Save schema migrations: v1 → v2 (run becomes a RunState), v2 → v3 (life),
## v3 → v4 (inventory) and v4 → v5 (Unique id on items).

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
	assert_int(int(migrated["version"])).is_equal(SaveMigrator.CURRENT_VERSION)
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


func _fixture_v4() -> Dictionary:
	return JSON.parse_string(
		FileAccess.get_file_as_string("res://tests/fixtures/saves/save_v4.json")
	)


func test_v4_items_get_an_empty_unique_id() -> void:
	var migrated: Dictionary = SaveMigrator.migrate_v4_to_v5(_fixture_v4())
	var items: Array = migrated["account"]["inventory"]["items"]
	assert_int(items.size()).is_equal(3)
	for entry: Dictionary in items:
		assert_str(String(entry["unique_id"])).is_empty()


func test_v4_without_inventory_migrates_unchanged() -> void:
	var data: Dictionary = {"version": 4, "account": {"max_zone_reached": 3}, "run": {}, "rng": {}}
	var migrated: Dictionary = SaveMigrator.migrate_v4_to_v5(data)
	assert_dict(migrated).is_equal(data)


func test_v4_migration_does_not_mutate_input() -> void:
	var data: Dictionary = _fixture_v4()
	SaveMigrator.migrate_v4_to_v5(data)
	(
		assert_bool((data["account"]["inventory"]["items"][0] as Dictionary).has("unique_id"))
		. is_false()
	)


func test_v4_fixture_loads_with_items_rarities_and_run() -> void:
	var migrator: SaveMigrator = SaveMigrator.new()
	var migrated: Dictionary = migrator.migrate(_fixture_v4())
	assert_str(migrator.last_error).is_empty()
	assert_int(int(migrated["version"])).is_equal(5)
	var session: GameSession = GameSession.from_snapshot(SimFixtures.data(), migrated)
	var inventory: InventoryState = session.account.inventory
	assert_int(inventory.items.size()).is_equal(3)
	assert_int(inventory.items[1].rarity).is_equal(Item.Rarity.RARE)
	assert_int(inventory.items[3].rarity).is_equal(Item.Rarity.MAGIC)
	assert_bool(inventory.items[1].is_unique()).is_false()
	assert_float(inventory.items[1].stat_total(&"crit_chance")).is_equal_approx(0.01, 1e-9)
	assert_int(inventory.equipped[&"ring_1"]).is_equal(3)
	assert_bool(inventory.auto_equip).is_true()
	assert_int(session.run.zone).is_equal(88)
	assert_int(session.run.total_ranks).is_equal(20)
	assert_bool(50 in session.run.boss_chests_claimed).is_true()


func test_unique_item_round_trips() -> void:
	var item: Item = Item.new()
	item.uid = 7
	item.base_id = &"warrior_sword"
	item.item_type = &"weapon"
	item.ilvl = 40
	item.rarity = Item.Rarity.UNIQUE
	item.unique_id = &"titan_skullbreaker"
	var copy: Item = Item.from_dict(JSON.parse_string(JSON.stringify(item.to_dict())))
	assert_int(copy.rarity).is_equal(Item.Rarity.UNIQUE)
	assert_str(String(copy.unique_id)).is_equal("titan_skullbreaker")
	assert_dict(copy.to_dict()).is_equal(item.to_dict())


func test_unique_without_id_loads_as_rare() -> void:
	var item: Item = Item.from_dict({"uid": 2, "rarity": Item.Rarity.UNIQUE})
	assert_int(item.rarity).is_equal(Item.Rarity.RARE)
