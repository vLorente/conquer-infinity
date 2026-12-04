extends GdUnitTestSuite
## M1 exit criterion: save and load an empty game state end to end
## (envelope + SaveStore + SaveMigrator + AccountState + RngStreams).

const TEST_DIR: String = "user://test_saves/integration"

var _store: SaveStore


func before_test() -> void:
	_store = SaveStore.new(TEST_DIR, "slot_roundtrip.json", 3)
	_store.delete_all()


func after_test() -> void:
	_store.delete_all()


func test_empty_game_state_roundtrip() -> void:
	var account: AccountState = AccountState.new()
	var rng: RngStreams = RngStreams.new(424242)
	var expected_roll: int = RngStreams.from_dict(rng.to_dict()).stream(RngStreams.FORGE).randi()
	var snapshot: Dictionary = {"account": account.to_dict(), "run": {}, "rng": rng.to_dict()}
	var envelope: Dictionary = SaveService.build_envelope(snapshot, 1_765_000_000.0)

	assert_int(_store.write(envelope)).is_equal(OK)
	var loaded: Dictionary = SaveMigrator.new().migrate(_store.read())

	assert_int(int(loaded["version"])).is_equal(SaveMigrator.CURRENT_VERSION)
	assert_float(float(loaded["saved_at_unix"])).is_equal(1_765_000_000.0)
	var loaded_account: AccountState = AccountState.from_dict(loaded["account"])
	assert_int(loaded_account.max_zone_reached).is_equal(0)
	var loaded_rng: RngStreams = RngStreams.from_dict(loaded["rng"])
	assert_int(loaded_rng.stream(RngStreams.FORGE).randi()).is_equal(expected_roll)
