extends GdUnitTestSuite
## Tests for LootFilterState (src/state/loot_filter_state.gd, GDD Loot §7.1).

var _filter: LootFilterState


func before_test() -> void:
	_filter = LootFilterState.new()


func test_defaults_keep_everything() -> void:
	for item_type: String in ItemBaseDef.ITEM_TYPES:
		assert_int(_filter.min_rarity_of(StringName(item_type))).is_equal(Item.Rarity.COMMON)
	assert_bool(_filter.ilvl_rule_enabled).is_false()
	assert_array(_filter.wanted_affixes).is_empty()
	assert_int(_filter.min_tier).is_equal(LootFilterState.WORST_TIER)


func test_set_min_rarity_ignores_invalid_rarities() -> void:
	_filter.set_min_rarity(&"ring", Item.Rarity.RARE)
	_filter.set_min_rarity(&"ring", 7)
	_filter.set_min_rarity(&"ring", -1)
	assert_int(_filter.min_rarity_of(&"ring")).is_equal(Item.Rarity.RARE)


func test_set_ilvl_rule_clamps_the_margin() -> void:
	_filter.set_ilvl_rule(true, -5)
	assert_bool(_filter.ilvl_rule_enabled).is_true()
	assert_int(_filter.ilvl_margin).is_equal(0)


func test_wanted_affixes_have_no_duplicates() -> void:
	_filter.set_affix_wanted(&"max_rage", true)
	_filter.set_affix_wanted(&"max_rage", true)
	assert_array(_filter.wanted_affixes).contains_exactly([&"max_rage"])
	_filter.set_affix_wanted(&"max_rage", false)
	assert_array(_filter.wanted_affixes).is_empty()


func test_set_min_tier_is_clamped() -> void:
	_filter.set_min_tier(0)
	assert_int(_filter.min_tier).is_equal(1)
	_filter.set_min_tier(99)
	assert_int(_filter.min_tier).is_equal(LootFilterState.WORST_TIER)


func test_every_change_bumps_the_revision() -> void:
	_filter.set_min_rarity(&"ring", Item.Rarity.MAGIC)
	_filter.set_ilvl_rule(true, 3)
	_filter.set_affix_wanted(&"max_rage", true)
	_filter.set_min_tier(9)
	assert_int(_filter.revision).is_equal(4)


func test_round_trip() -> void:
	_filter.set_min_rarity(&"helmet", Item.Rarity.UNIQUE)
	_filter.set_ilvl_rule(true, 12)
	_filter.set_affix_wanted(&"bleed_damage", true)
	_filter.set_min_tier(8)
	var restored: LootFilterState = LootFilterState.from_dict(
		JSON.parse_string(JSON.stringify(_filter.to_dict()))
	)
	assert_int(restored.min_rarity_of(&"helmet")).is_equal(Item.Rarity.UNIQUE)
	assert_bool(restored.ilvl_rule_enabled).is_true()
	assert_int(restored.ilvl_margin).is_equal(12)
	assert_array(restored.wanted_affixes).contains_exactly([&"bleed_damage"])
	assert_int(restored.min_tier).is_equal(8)


func test_unknown_item_types_are_ignored() -> void:
	_filter.set_min_rarity(&"ring_1", Item.Rarity.RARE)
	assert_dict(_filter.min_rarity).is_empty()


func test_from_dict_survives_malformed_values() -> void:
	var state: LootFilterState = (
		LootFilterState
		. from_dict(
			{
				"min_rarity": {"ring": [1], "helmet": {"a": 1}, "boots": 2.0, "nope": 1},
				"ilvl_rule_enabled": "yes",
				"ilvl_margin": {},
				"wanted_affixes": ["max_rage", "max_rage"],
				"min_tier": [],
			}
		)
	)
	assert_int(state.min_rarity_of(&"ring")).is_equal(Item.Rarity.COMMON)
	assert_int(state.min_rarity_of(&"boots")).is_equal(Item.Rarity.RARE)
	assert_bool(state.min_rarity.has(&"nope")).is_false()
	assert_bool(state.ilvl_rule_enabled).is_false()
	assert_int(state.ilvl_margin).is_equal(LootFilterState.DEFAULT_ILVL_MARGIN)
	assert_array(state.wanted_affixes).contains_exactly([&"max_rage"])
	assert_int(state.min_tier).is_equal(LootFilterState.WORST_TIER)
	assert_int(state.revision).is_equal(0)
