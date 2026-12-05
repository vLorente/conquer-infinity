extends GdUnitTestSuite
## Tests for Item (src/state/item.gd).


func _sample() -> Item:
	var item: Item = Item.new()
	item.uid = 7
	item.base_id = &"iron_ring"
	item.item_type = &"ring"
	item.ilvl = 42
	item.rarity = Item.Rarity.MAGIC
	item.affixes.append(
		{
			"id": "attack_speed",
			"kind": "suffix",
			"stat": "attack_speed_pct",
			"tier": 9,
			"value": 0.05
		}
	)
	item.affixes.append(
		{"id": "added_physical", "kind": "prefix", "stat": "added_damage", "tier": 8, "value": 0.1}
	)
	return item


func test_roundtrip_through_json_keeps_fields() -> void:
	var text: String = JSON.stringify(_sample().to_dict())
	var restored: Item = Item.from_dict(JSON.parse_string(text) as Dictionary)
	assert_int(restored.uid).is_equal(7)
	assert_str(String(restored.base_id)).is_equal("iron_ring")
	assert_str(String(restored.item_type)).is_equal("ring")
	assert_int(restored.ilvl).is_equal(42)
	assert_int(restored.rarity).is_equal(Item.Rarity.MAGIC)
	assert_int(restored.affixes.size()).is_equal(2)
	assert_int(int(restored.affixes[0]["tier"])).is_equal(9)
	assert_float(float(restored.affixes[1]["value"])).is_equal_approx(0.1, 1e-9)


func test_to_dict_copies_affixes() -> void:
	var item: Item = _sample()
	var data: Dictionary = item.to_dict()
	(data["affixes"] as Array)[0]["value"] = 99.0
	assert_float(float(item.affixes[0]["value"])).is_equal_approx(0.05, 1e-9)


func test_rarity_above_range_clamps_to_rare() -> void:
	assert_int(Item.from_dict({"rarity": 7}).rarity).is_equal(Item.Rarity.RARE)


func test_rarity_below_range_clamps_to_common() -> void:
	assert_int(Item.from_dict({"rarity": -3}).rarity).is_equal(Item.Rarity.COMMON)


func test_ilvl_below_one_becomes_one() -> void:
	assert_int(Item.from_dict({"ilvl": 0}).ilvl).is_equal(1)
	assert_int(Item.from_dict({"ilvl": -10}).ilvl).is_equal(1)


func test_empty_dict_gives_defaults() -> void:
	var item: Item = Item.from_dict({})
	assert_int(item.uid).is_equal(0)
	assert_int(item.ilvl).is_equal(1)
	assert_int(item.rarity).is_equal(Item.Rarity.COMMON)
	assert_array(item.affixes).is_empty()


func test_non_dictionary_affixes_are_skipped() -> void:
	var item: Item = Item.from_dict({"affixes": [3, "x", {"id": "a", "stat": "damage_pct"}]})
	assert_int(item.affixes.size()).is_equal(1)
	assert_int(int(item.affixes[0]["tier"])).is_equal(10)
	assert_float(float(item.affixes[0]["value"])).is_equal(0.0)


func test_stat_total_sums_matching_stat() -> void:
	var item: Item = _sample()
	item.affixes.append(
		{"id": "x", "kind": "suffix", "stat": "attack_speed_pct", "tier": 10, "value": 0.02}
	)
	assert_float(item.stat_total(&"attack_speed_pct")).is_equal_approx(0.07, 1e-9)


func test_stat_total_without_stat_is_zero() -> void:
	assert_float(_sample().stat_total(&"click_pct")).is_equal(0.0)
