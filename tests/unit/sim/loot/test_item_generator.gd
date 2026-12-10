extends GdUnitTestSuite
## Tests for ItemGenerator (src/sim/loot/item_generator.gd).

const RARE_ONLY: PackedFloat32Array = [0.0, 0.0, 1.0]
const MAGIC_ONLY: PackedFloat32Array = [0.0, 1.0, 0.0]
const COMMON_ONLY: PackedFloat32Array = [1.0, 0.0, 0.0]

var _params: BalanceParams
var _curve: ZoneCurve
var _generator: ItemGenerator


func before_test() -> void:
	_params = SimFixtures.params()
	_curve = ZoneCurve.new(_params)
	_generator = ItemGenerator.new(_params, _curve, SimFixtures.bases(), SimFixtures.affixes())


func _rng(seed_value: int = 42) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _affix(
	affix_id: StringName, kind: StringName, tier: int, min_ilvl: int, low: float, high: float
) -> AffixDef:
	return (
		AffixDef
		. from_row(
			{
				"id": affix_id,
				"kind": kind,
				"stat": "damage_pct",
				"tier": tier,
				"min_ilvl": min_ilvl,
				"min_value": low,
				"max_value": high,
			}
		)
	)


func _count_kind(item: Item, kind: String) -> int:
	var count: int = 0
	for affix: Dictionary in item.affixes:
		if affix["kind"] == kind:
			count += 1
	return count


func _tier_def(affix_id: String, tier: int) -> AffixDef:
	for affix: AffixDef in SimFixtures.affixes():
		if String(affix.id) == affix_id and affix.tier == tier:
			return affix
	return null


func test_common_item_has_no_affixes() -> void:
	var rng: RandomNumberGenerator = _rng()
	for _i: int in 20:
		var item: Item = _generator.generate(rng, &"weapon", 10, COMMON_ONLY)
		assert_int(item.rarity).is_equal(Item.Rarity.COMMON)
		assert_array(item.affixes).is_empty()


func test_magic_item_has_one_prefix_and_one_suffix() -> void:
	var rng: RandomNumberGenerator = _rng()
	for _i: int in 20:
		var item: Item = _generator.generate(rng, &"weapon", 10, MAGIC_ONLY)
		assert_int(item.rarity).is_equal(Item.Rarity.MAGIC)
		assert_int(_count_kind(item, "prefix")).is_equal(1)
		assert_int(_count_kind(item, "suffix")).is_equal(1)


func test_rare_item_has_two_prefixes_and_two_suffixes() -> void:
	var rng: RandomNumberGenerator = _rng()
	for _i: int in 20:
		var item: Item = _generator.generate(rng, &"ring", 10, RARE_ONLY)
		assert_int(item.rarity).is_equal(Item.Rarity.RARE)
		assert_int(_count_kind(item, "prefix")).is_equal(2)
		assert_int(_count_kind(item, "suffix")).is_equal(2)


func test_affix_ids_are_never_duplicated() -> void:
	var rng: RandomNumberGenerator = _rng(7)
	for _i: int in 50:
		var item: Item = _generator.generate(rng, &"weapon", 50, RARE_ONLY)
		var ids: Dictionary = {}
		for affix: Dictionary in item.affixes:
			assert_bool(ids.has(affix["id"])).is_false()
			ids[affix["id"]] = true


func test_affix_values_inside_tier_range_times_mult() -> void:
	var mult: float = _params.get_value(&"affix_value_mult")
	var rng: RandomNumberGenerator = _rng(3)
	for _i: int in 50:
		var item: Item = _generator.generate(rng, &"weapon", 30, RARE_ONLY)
		for affix: Dictionary in item.affixes:
			var tier: AffixDef = _tier_def(affix["id"], int(affix["tier"]))
			assert_object(tier).is_not_null()
			assert_str(String(affix["stat"])).is_equal(String(tier.stat))
			assert_str(String(affix["kind"])).is_equal(String(tier.kind))
			var value: float = float(affix["value"])
			assert_float(value).is_greater_equal(tier.min_value * mult - 1e-9)
			assert_float(value).is_less_equal(tier.max_value * mult + 1e-9)


func test_affix_value_mult_override_scales_values() -> void:
	var params: BalanceParams = SimFixtures.params({&"affix_value_mult": 10.0})
	var affixes: Array[AffixDef] = [_affix(&"p", &"prefix", 10, 1, 0.1, 0.1)]
	var generator: ItemGenerator = ItemGenerator.new(
		params, ZoneCurve.new(params), SimFixtures.bases(), affixes
	)
	var item: Item = generator.generate(_rng(), &"weapon", 1, MAGIC_ONLY)
	assert_float(float(item.affixes[0]["value"])).is_equal_approx(1.0, 1e-6)


func test_only_tiers_allowed_by_item_level_are_rolled() -> void:
	var affixes: Array[AffixDef] = [
		_affix(&"p", &"prefix", 10, 1, 0.01, 0.02),
		_affix(&"p", &"prefix", 5, 50, 0.5, 0.6),
		_affix(&"s", &"suffix", 10, 1, 0.01, 0.02),
	]
	var generator: ItemGenerator = ItemGenerator.new(_params, _curve, SimFixtures.bases(), affixes)
	var rng: RandomNumberGenerator = _rng()
	var high_seen: bool = false
	for _i: int in 50:
		var low_item: Item = generator.generate(rng, &"weapon", 49, MAGIC_ONLY)
		for affix: Dictionary in low_item.affixes:
			assert_int(int(affix["tier"])).is_equal(10)
		var high_item: Item = generator.generate(rng, &"weapon", 50, MAGIC_ONLY)
		for affix: Dictionary in high_item.affixes:
			if int(affix["tier"]) == 5:
				high_seen = true
	assert_bool(high_seen).is_true()


func test_affix_without_allowed_tier_is_not_rolled() -> void:
	var affixes: Array[AffixDef] = [
		_affix(&"p", &"prefix", 10, 1, 0.01, 0.02),
		_affix(&"deep", &"prefix", 10, 100, 0.01, 0.02),
		_affix(&"s", &"suffix", 10, 1, 0.01, 0.02),
	]
	var generator: ItemGenerator = ItemGenerator.new(_params, _curve, SimFixtures.bases(), affixes)
	var item: Item = generator.generate(_rng(), &"weapon", 10, RARE_ONLY)
	# Only one prefix and one suffix are available at item level 10.
	assert_int(_count_kind(item, "prefix")).is_equal(1)
	assert_int(_count_kind(item, "suffix")).is_equal(1)
	assert_str(String(item.affixes[0]["id"])).is_equal("p")


func test_no_affix_data_gives_no_affixes() -> void:
	var empty: Array[AffixDef] = []
	var generator: ItemGenerator = ItemGenerator.new(_params, _curve, SimFixtures.bases(), empty)
	var item: Item = generator.generate(_rng(), &"weapon", 10, RARE_ONLY)
	assert_int(item.rarity).is_equal(Item.Rarity.RARE)
	assert_array(item.affixes).is_empty()


func test_generate_sets_type_base_and_ilvl() -> void:
	var item: Item = _generator.generate(_rng(), &"helmet", 77, COMMON_ONLY)
	assert_str(String(item.item_type)).is_equal("helmet")
	assert_str(String(item.base_id)).is_equal("iron_helmet")
	assert_int(item.ilvl).is_equal(77)


func test_generate_clamps_ilvl_to_one() -> void:
	assert_int(_generator.generate(_rng(), &"weapon", 0, COMMON_ONLY).ilvl).is_equal(1)


func test_generate_unknown_type_has_empty_base() -> void:
	var item: Item = _generator.generate(_rng(), &"belt", 5, COMMON_ONLY)
	assert_str(String(item.base_id)).is_empty()


func test_zero_weights_give_common() -> void:
	var zeros: PackedFloat32Array = [0.0, 0.0, 0.0]
	assert_int(_generator.generate(_rng(), &"weapon", 5, zeros).rarity).is_equal(Item.Rarity.COMMON)


func test_negative_weights_are_ignored() -> void:
	var weights: PackedFloat32Array = [-5.0, 0.0, 1.0]
	var rng: RandomNumberGenerator = _rng()
	for _i: int in 20:
		assert_int(_generator.generate(rng, &"weapon", 5, weights).rarity).is_equal(
			Item.Rarity.RARE
		)


func test_rarity_weights_follow_proportions() -> void:
	var counts: Array[int] = [0, 0, 0]
	var rng: RandomNumberGenerator = _rng(11)
	var weights: PackedFloat32Array = _generator.drop_weights()
	for _i: int in 4000:
		counts[_generator.generate(rng, &"ring", 5, weights).rarity] += 1
	var total: float = weights[0] + weights[1] + weights[2]
	for index: int in 3:
		assert_float(counts[index] / 4000.0).is_equal_approx(weights[index] / total, 0.03)


func test_same_seed_gives_same_item() -> void:
	var first: Item = _generator.generate(_rng(99), &"weapon", 40, _generator.drop_weights())
	var second: Item = _generator.generate(_rng(99), &"weapon", 40, _generator.drop_weights())
	assert_dict(first.to_dict()).is_equal(second.to_dict())


func test_same_seed_gives_same_sequence() -> void:
	var rng_a: RandomNumberGenerator = _rng(5)
	var rng_b: RandomNumberGenerator = _rng(5)
	for _i: int in 20:
		var a: Item = _generator.generate(rng_a, &"ring", 20, RARE_ONLY)
		var b: Item = _generator.generate(rng_b, &"ring", 20, RARE_ONLY)
		assert_dict(a.to_dict()).is_equal(b.to_dict())


func test_drop_weights_come_from_params() -> void:
	var weights: PackedFloat32Array = _generator.drop_weights()
	assert_float(weights[0]).is_equal(_params.get_value(&"rarity_weight_common"))
	assert_float(weights[1]).is_equal(_params.get_value(&"rarity_weight_magic"))
	assert_float(weights[2]).is_equal(_params.get_value(&"rarity_weight_rare"))


func test_gamble_weights_come_from_params() -> void:
	var weights: PackedFloat32Array = _generator.gamble_weights()
	assert_float(weights[0]).is_equal(_params.get_value(&"gamble_weight_common"))
	assert_float(weights[1]).is_equal(_params.get_value(&"gamble_weight_magic"))
	assert_float(weights[2]).is_equal(_params.get_value(&"gamble_weight_rare"))


func test_starter_set_has_starter_types() -> void:
	var items: Array[Item] = _generator.starter_set()
	var types: Array[StringName] = []
	for item: Item in items:
		types.append(item.item_type)
		assert_int(item.rarity).is_equal(Item.Rarity.COMMON)
		assert_int(item.ilvl).is_equal(1)
		assert_array(item.affixes).is_empty()
		assert_str(String(item.base_id)).is_not_empty()
	assert_array(types).contains_exactly(ItemGenerator.STARTER_TYPES)


func test_starter_set_skips_types_without_bases() -> void:
	var bases: Dictionary[StringName, ItemBaseDef] = SimFixtures.bases()
	bases.erase(&"iron_helmet")
	var generator: ItemGenerator = ItemGenerator.new(_params, _curve, bases, SimFixtures.affixes())
	var items: Array[Item] = generator.starter_set()
	assert_int(items.size()).is_equal(ItemGenerator.STARTER_TYPES.size() - 1)
	for item: Item in items:
		assert_str(String(item.item_type)).is_not_equal("helmet")


func test_dismantle_gold_by_rarity() -> void:
	var keys: Array[StringName] = [
		&"dismantle_gold_common", &"dismantle_gold_magic", &"dismantle_gold_rare"
	]
	for rarity: int in 3:
		var item: Item = Item.new()
		item.ilvl = 25
		item.rarity = rarity as Item.Rarity
		var expected: float = _curve.gamble_cost(25).to_float() * _params.get_value(keys[rarity])
		assert_float(_generator.dismantle_gold(item).to_float()).is_equal_approx(
			expected, expected * 1e-9
		)


func test_dismantle_gold_grows_with_rarity() -> void:
	var common: Item = Item.new()
	common.ilvl = 10
	var rare: Item = Item.new()
	rare.ilvl = 10
	rare.rarity = Item.Rarity.RARE
	assert_bool(_generator.dismantle_gold(rare).gt(_generator.dismantle_gold(common))).is_true()


func test_dismantle_gold_at_huge_item_level_is_finite_big_number() -> void:
	var item: Item = Item.new()
	item.ilvl = 5000
	var gold: BigNumber = _generator.dismantle_gold(item)
	assert_bool(gold.is_zero()).is_false()
	assert_float(gold.log10()).is_greater(100.0)


func test_random_item_type_only_types_with_bases() -> void:
	var bases: Dictionary[StringName, ItemBaseDef] = {}
	var all: Dictionary[StringName, ItemBaseDef] = SimFixtures.bases()
	bases[&"warrior_sword"] = all[&"warrior_sword"]
	bases[&"iron_ring"] = all[&"iron_ring"]
	var generator: ItemGenerator = ItemGenerator.new(_params, _curve, bases, SimFixtures.affixes())
	var seen: Dictionary = {}
	var rng: RandomNumberGenerator = _rng()
	for _i: int in 200:
		seen[generator.random_item_type(rng)] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([&"weapon", &"ring"])


func test_random_item_type_covers_every_type_in_data() -> void:
	var seen: Dictionary = {}
	var rng: RandomNumberGenerator = _rng()
	for _i: int in 500:
		seen[String(_generator.random_item_type(rng))] = true
	assert_array(seen.keys()).contains_exactly_in_any_order(Array(ItemBaseDef.ITEM_TYPES))


func _unique_generator() -> ItemGenerator:
	return ItemGenerator.new(
		_params, _curve, SimFixtures.bases(), SimFixtures.affixes(), SimFixtures.uniques()
	)


func test_unique_rarity_picks_a_unique_of_the_type() -> void:
	var generator: ItemGenerator = _unique_generator()
	var unique_only: PackedFloat32Array = [0.0, 0.0, 0.0, 1.0]
	var rng: RandomNumberGenerator = _rng(3)
	var seen: Dictionary[StringName, bool] = {}
	for _i: int in 40:
		var item: Item = generator.generate(rng, &"gloves", 30, unique_only)
		assert_int(item.rarity).is_equal(Item.Rarity.UNIQUE)
		assert_str(String(item.item_type)).is_equal("gloves")
		assert_str(String(item.base_id)).is_equal("iron_gauntlets")
		seen[item.unique_id] = true
	assert_array(seen.keys()).contains_exactly_in_any_order(
		[&"dried_blood_claws", &"frenzied_click_gauntlets"]
	)


func test_unique_without_definitions_falls_back_to_rare() -> void:
	var item: Item = _generator.generate(_rng(), &"helmet", 30, [0.0, 0.0, 0.0, 1.0])
	assert_int(item.rarity).is_equal(Item.Rarity.RARE)
	assert_int(item.affixes.size()).is_equal(4)


func test_unique_gets_its_fixed_affixes_at_the_best_value() -> void:
	var item: Item = _unique_generator().create_unique(&"executioner_talisman", 30)
	var ids: Array[String] = []
	for affix: Dictionary in item.affixes:
		ids.append(String(affix["id"]))
		var best: AffixDef = null
		for tier: AffixDef in SimFixtures.affixes():
			if String(tier.id) == affix["id"] and tier.min_ilvl <= 30:
				if best == null or tier.tier < best.tier:
					best = tier
		assert_int(int(affix["tier"])).is_equal(best.tier)
		assert_float(float(affix["value"])).is_equal_approx(
			best.max_value * _params.get_value(&"affix_value_mult"), 1e-9
		)
	assert_array(ids).contains_exactly(
		["added_physical", "bleed_damage", "critical_chance", "critical_multiplier"]
	)


func test_create_unknown_unique_is_null() -> void:
	assert_object(_unique_generator().create_unique(&"nope", 5)).is_null()


func test_every_item_type_has_a_unique() -> void:
	var generator: ItemGenerator = _unique_generator()
	for item_type: String in ItemBaseDef.ITEM_TYPES:
		assert_array(generator.uniques_of_type(StringName(item_type))).is_not_empty()


func test_unique_weights_come_from_params() -> void:
	assert_float(_generator.drop_weights()[3]).is_equal(_params.get_value(&"rarity_weight_unique"))
	assert_float(_generator.gamble_weights()[3]).is_equal(
		_params.get_value(&"gamble_weight_unique")
	)


func test_dismantle_gold_of_a_unique() -> void:
	var item: Item = _unique_generator().create_unique(&"ascetic_mantle", 25)
	var expected: float = (
		_curve.gamble_cost(25).to_float() * _params.get_value(&"dismantle_gold_unique")
	)
	assert_float(_generator.dismantle_gold(item).to_float()).is_equal_approx(
		expected, expected * 1e-9
	)
