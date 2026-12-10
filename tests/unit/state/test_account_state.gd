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


func test_materials_and_filter_round_trip() -> void:
	var account: AccountState = AccountState.new()
	account.add_material(&"forge_dust", 7)
	account.add_material(&"relic_shard", 1)
	account.add_material(&"crystal_essence", 0)
	account.loot_filter.set_min_rarity(&"amulet", Item.Rarity.MAGIC)
	var restored: AccountState = AccountState.from_dict(
		JSON.parse_string(JSON.stringify(account.to_dict()))
	)
	assert_int(restored.material(&"forge_dust")).is_equal(7)
	assert_int(restored.material(&"relic_shard")).is_equal(1)
	assert_bool(restored.materials.has(&"crystal_essence")).is_false()
	assert_int(restored.loot_filter.min_rarity_of(&"amulet")).is_equal(Item.Rarity.MAGIC)


func test_malformed_materials_are_skipped() -> void:
	var restored: AccountState = AccountState.from_dict(
		{"materials": {"forge_dust": {"x": 1}, "relic_shard": [2], "crystal_essence": 3.0}}
	)
	assert_int(restored.material(&"forge_dust")).is_equal(0)
	assert_int(restored.material(&"relic_shard")).is_equal(0)
	assert_int(restored.material(&"crystal_essence")).is_equal(3)
