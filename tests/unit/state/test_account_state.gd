extends GdUnitTestSuite
## Tests for AccountState (src/state/account_state.gd).


func test_new_account_is_empty() -> void:
	var state: AccountState = AccountState.new()
	assert_int(state.max_zone_reached).is_equal(0)
	assert_int(state.prestige_count).is_equal(0)
	assert_int(state.defeated_boss_zones.size()).is_equal(0)


func test_roundtrip_through_json() -> void:
	var state: AccountState = AccountState.new()
	state.max_zone_reached = 149
	state.prestige_count = 2
	state.defeated_boss_zones = PackedInt32Array([50, 100])
	var text: String = JSON.stringify(state.to_dict())
	var restored: AccountState = AccountState.from_dict(JSON.parse_string(text) as Dictionary)
	assert_int(restored.max_zone_reached).is_equal(149)
	assert_int(restored.prestige_count).is_equal(2)
	assert_array(Array(restored.defeated_boss_zones)).contains_exactly([50, 100])


func test_from_dict_with_missing_fields_uses_defaults() -> void:
	var restored: AccountState = AccountState.from_dict({})
	assert_int(restored.max_zone_reached).is_equal(0)
