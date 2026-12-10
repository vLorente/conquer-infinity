extends GdUnitTestSuite
## Loot Filter rules (src/sim/loot/loot_filter.gd, GDD Loot §7.1).

var _filter: LootFilterState


func before_test() -> void:
	_filter = LootFilterState.new()


func _item(rarity: Item.Rarity, ilvl: int = 50, affixes: Array[Dictionary] = []) -> Item:
	var item: Item = Item.new()
	item.item_type = &"ring"
	item.base_id = &"iron_ring"
	item.rarity = rarity
	item.ilvl = ilvl
	item.affixes = affixes
	return item


func _affix(affix_id: String, tier: int) -> Dictionary:
	return {"id": affix_id, "kind": "suffix", "stat": affix_id, "tier": tier, "value": 0.01}


func test_default_filter_keeps_everything() -> void:
	for rarity: int in 4:
		assert_bool(LootFilter.keeps(_item(rarity as Item.Rarity, 1), _filter, 200)).is_true()


func test_min_rarity_is_per_item_type() -> void:
	_filter.min_rarity[&"ring"] = Item.Rarity.RARE
	assert_bool(LootFilter.keeps(_item(Item.Rarity.MAGIC), _filter, 50)).is_false()
	assert_bool(LootFilter.keeps(_item(Item.Rarity.RARE), _filter, 50)).is_true()
	assert_bool(LootFilter.keeps(_item(Item.Rarity.UNIQUE), _filter, 50)).is_true()
	var helmet: Item = _item(Item.Rarity.COMMON)
	helmet.item_type = &"helmet"
	assert_bool(LootFilter.keeps(helmet, _filter, 50)).is_true()


func test_unique_min_rarity_drops_rares() -> void:
	_filter.min_rarity[&"ring"] = Item.Rarity.UNIQUE
	assert_bool(LootFilter.keeps(_item(Item.Rarity.RARE), _filter, 50)).is_false()
	assert_bool(LootFilter.keeps(_item(Item.Rarity.UNIQUE), _filter, 50)).is_true()


func test_ilvl_rule_uses_account_max_zone_minus_margin() -> void:
	_filter.ilvl_rule_enabled = true
	_filter.ilvl_margin = 10
	assert_bool(LootFilter.keeps(_item(Item.Rarity.COMMON, 90), _filter, 100)).is_true()
	assert_bool(LootFilter.keeps(_item(Item.Rarity.COMMON, 89), _filter, 100)).is_false()


func test_ilvl_rule_off_ignores_item_level() -> void:
	_filter.ilvl_margin = 0
	assert_bool(LootFilter.keeps(_item(Item.Rarity.COMMON, 1), _filter, 100)).is_true()


func test_ilvl_margin_zero_keeps_only_the_max_zone() -> void:
	_filter.ilvl_rule_enabled = true
	_filter.ilvl_margin = 0
	assert_bool(LootFilter.keeps(_item(Item.Rarity.COMMON, 100), _filter, 100)).is_true()
	assert_bool(LootFilter.keeps(_item(Item.Rarity.COMMON, 99), _filter, 100)).is_false()


func test_wanted_affix_must_be_present() -> void:
	_filter.wanted_affixes.append(&"critical_chance")
	var with_crit: Item = _item(Item.Rarity.MAGIC, 50, [_affix("critical_chance", 10)])
	var without: Item = _item(Item.Rarity.MAGIC, 50, [_affix("attack_speed", 8)])
	assert_bool(LootFilter.keeps(with_crit, _filter, 50)).is_true()
	assert_bool(LootFilter.keeps(without, _filter, 50)).is_false()


func test_any_one_wanted_affix_is_enough() -> void:
	_filter.wanted_affixes.append(&"critical_chance")
	_filter.wanted_affixes.append(&"bleed_damage")
	var item: Item = _item(Item.Rarity.MAGIC, 50, [_affix("bleed_damage", 10)])
	assert_bool(LootFilter.keeps(item, _filter, 50)).is_true()


func test_common_never_meets_wanted_affixes() -> void:
	_filter.wanted_affixes.append(&"critical_chance")
	assert_bool(LootFilter.keeps(_item(Item.Rarity.COMMON), _filter, 50)).is_false()


func test_min_tier_accepts_the_tier_and_better() -> void:
	_filter.wanted_affixes.append(&"critical_chance")
	_filter.min_tier = 9
	var t10: Item = _item(Item.Rarity.MAGIC, 50, [_affix("critical_chance", 10)])
	var t9: Item = _item(Item.Rarity.MAGIC, 50, [_affix("critical_chance", 9)])
	var t8: Item = _item(Item.Rarity.MAGIC, 50, [_affix("critical_chance", 8)])
	assert_bool(LootFilter.keeps(t10, _filter, 50)).is_false()
	assert_bool(LootFilter.keeps(t9, _filter, 50)).is_true()
	assert_bool(LootFilter.keeps(t8, _filter, 50)).is_true()


func test_min_tier_applies_to_the_wanted_affix_only() -> void:
	_filter.wanted_affixes.append(&"critical_chance")
	_filter.min_tier = 8
	var item: Item = _item(
		Item.Rarity.RARE, 50, [_affix("critical_chance", 10), _affix("attack_speed", 8)]
	)
	assert_bool(LootFilter.keeps(item, _filter, 50)).is_false()


func test_every_rule_must_pass() -> void:
	_filter.min_rarity[&"ring"] = Item.Rarity.MAGIC
	_filter.ilvl_rule_enabled = true
	_filter.ilvl_margin = 5
	_filter.wanted_affixes.append(&"critical_chance")
	var good: Item = _item(Item.Rarity.MAGIC, 98, [_affix("critical_chance", 10)])
	assert_bool(LootFilter.keeps(good, _filter, 100)).is_true()
	var old: Item = _item(Item.Rarity.MAGIC, 94, [_affix("critical_chance", 10)])
	assert_bool(LootFilter.keeps(old, _filter, 100)).is_false()


func test_state_from_dict_rejects_invalid_values() -> void:
	var state: LootFilterState = LootFilterState.from_dict(
		{"min_rarity": {"ring": 9}, "ilvl_margin": -4, "min_tier": 42, "wanted_affixes": "x"}
	)
	assert_int(state.min_rarity_of(&"ring")).is_equal(Item.Rarity.COMMON)
	assert_int(state.ilvl_margin).is_equal(0)
	assert_int(state.min_tier).is_equal(LootFilterState.WORST_TIER)
	assert_array(state.wanted_affixes).is_empty()
