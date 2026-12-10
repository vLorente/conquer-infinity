extends GdUnitTestSuite
## Loot Filter applied by the loot system (src/sim/loot/loot_system.gd, GDD Loot §7).

const STARTER_COUNT: int = 6
## Every enemy drops and no drop is Unique, so a Unique-only filter rejects them all.
const NO_UNIQUES: Dictionary = {&"drop_chance_normal": 1.0, &"rarity_weight_unique": 0.0}

var _session: GameSession
var _loot: LootSystem
var _inventory: InventoryState
var _received: Array[bool] = []


func _setup(overrides: Dictionary = {}) -> void:
	_session = SimFixtures.session(overrides)
	_loot = _session.loot
	_inventory = _session.account.inventory
	_received.clear()
	_loot.item_received.connect(_on_item_received)


func _on_item_received(_item: Item, kept: bool) -> void:
	_received.append(kept)


func test_filter_dismantles_rejected_drops_into_materials() -> void:
	_setup(NO_UNIQUES)
	_inventory.auto_equip = false
	_reject_all_but_uniques()
	_loot.on_enemy_killed(5, 0)
	assert_array(_received).contains_exactly([false])
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
	var total: int = 0
	for material: StringName in ItemGenerator.MATERIALS:
		total += _session.account.material(material)
	assert_int(total).is_greater(0)
	assert_bool(_session.run.gold.is_zero()).is_true()


func test_filter_rejected_upgrade_is_not_auto_equipped() -> void:
	_setup(NO_UNIQUES)
	_inventory.auto_equip = true
	_reject_all_but_uniques()
	var equipped: Dictionary = _inventory.equipped.duplicate()
	# Zone 60 drops would beat the item level 1 starter set.
	_loot.on_enemy_killed(60, 0)
	assert_array(_received).contains_exactly([false])
	assert_dict(_inventory.equipped).is_equal(equipped)


func test_filter_ilvl_rule_uses_account_max_zone() -> void:
	_setup({&"drop_chance_normal": 1.0})
	_inventory.auto_equip = false
	_session.account.max_zone_reached = 100
	_session.account.loot_filter.ilvl_rule_enabled = true
	_session.account.loot_filter.ilvl_margin = 10
	_loot.on_enemy_killed(89, 0)
	_loot.on_enemy_killed(91, 0)
	assert_array(_received).contains_exactly([false, true])


func test_filter_also_applies_to_aggregate_farming() -> void:
	_setup(NO_UNIQUES)
	_inventory.auto_equip = false
	_reject_all_but_uniques()
	_loot.on_enemies_farmed(5, 20, 0)
	assert_int(_received.size()).is_equal(20)
	assert_bool(true in _received).is_false()


func test_filter_does_not_apply_to_the_shop() -> void:
	_setup()
	_inventory.auto_equip = false
	_reject_all_but_uniques()
	_session.run.gold = BigNumber.from_float(1e9)
	var item: Item = _loot.gamble(&"ring")
	assert_bool(_inventory.items.has(item.uid)).is_true()
	assert_array(_received).contains_exactly([true])


func _reject_all_but_uniques() -> void:
	for item_type: String in ItemBaseDef.ITEM_TYPES:
		_session.account.loot_filter.min_rarity[StringName(item_type)] = Item.Rarity.UNIQUE


func test_rejected_chest_items_still_claim_the_chest() -> void:
	_setup({&"rarity_weight_unique": 0.0})
	_inventory.auto_equip = false
	_reject_all_but_uniques()
	var zone: int = 50
	_session.run.zone = zone
	_loot.on_enemy_killed(zone, _session.curve.enemies_per_zone() - 1)
	var chest_items: int = SimFixtures.params().get_int(&"boss_chest_items")
	assert_int(_received.size()).is_equal(chest_items)
	assert_bool(true in _received).is_false()
	assert_bool(zone in _session.run.boss_chests_claimed).is_true()
	assert_int(_inventory.items.size()).is_equal(STARTER_COUNT)
	var total: int = 0
	for material: StringName in ItemGenerator.MATERIALS:
		total += _session.account.material(material)
	assert_int(total).is_greater_equal(chest_items)


func test_filter_does_not_change_the_loot_sequence() -> void:
	_setup(NO_UNIQUES)
	_inventory.auto_equip = false
	var kept: Array[Dictionary] = _drops_of(5)
	_setup(NO_UNIQUES)
	_inventory.auto_equip = false
	_reject_all_but_uniques()
	var rejected: Array[Dictionary] = _drops_of(5)
	assert_array(rejected).is_equal(kept)


## Rolls one guaranteed drop per kill; returns the items without their uid, then the
## loot stream state.
func _drops_of(kills: int) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	_loot.item_received.connect(_append_item.bind(items))
	for _i: int in kills:
		_loot.on_enemy_killed(5, 0)
	items.append({"state": _session.rng.stream(RngStreams.LOOT).state})
	return items


func _append_item(item: Item, _kept: bool, items: Array[Dictionary]) -> void:
	var data: Dictionary = item.to_dict()
	data.erase("uid")
	items.append(data)
