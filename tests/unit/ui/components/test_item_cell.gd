extends GdUnitTestSuite
## Tests for ItemCell (src/ui/components/item_cell.gd).


static func _item(item_type: StringName, ilvl: int, rarity: Item.Rarity, unique_id := &"") -> Item:
	var item: Item = Item.new()
	item.item_type = item_type
	item.ilvl = ilvl
	item.rarity = rarity
	item.unique_id = unique_id
	return item


func test_item_levels_up_to_100_use_the_first_tier() -> void:
	assert_int(ItemCell.tier(100)).is_equal(1)
	assert_int(ItemCell.tier(101)).is_equal(2)


func test_bases_use_their_tier_icon() -> void:
	var path: String = ItemCell.icon_path(_item(&"helmet", 150, Item.Rarity.RARE))
	assert_str(path).ends_with("icons/equipo/yelmo_t2.aseprite")


func test_every_item_type_has_both_tier_icons() -> void:
	for item_type: String in ItemBaseDef.ITEM_TYPES:
		for ilvl: int in [1, 200]:
			var path: String = ItemCell.icon_path(_item(item_type, ilvl, Item.Rarity.COMMON))
			assert_bool(ResourceLoader.exists(path)).override_failure_message(path).is_true()


func test_every_unique_has_its_own_icon() -> void:
	for unique: UniqueDef in SimFixtures.uniques().values():
		var item: Item = _item(unique.item_type, 1, Item.Rarity.UNIQUE, unique.id)
		var path: String = ItemCell.icon_path(item)
		assert_str(path).contains("icons/unicos/")
		assert_bool(ResourceLoader.exists(path)).override_failure_message(path).is_true()


func test_every_slot_has_a_silhouette() -> void:
	for slot: StringName in InventoryState.SLOTS:
		var path: String = ItemCell.silhouette_path(slot)
		assert_bool(ResourceLoader.exists(path)).override_failure_message(path).is_true()
	assert_str(ItemCell.silhouette_path(&"ring_2")).ends_with("ranura_anillo.aseprite")


func test_cell_and_tooltip_follow_the_rarity() -> void:
	assert_str(String(ItemCell.variation("ItemCell", Item.Rarity.MAGIC))).is_equal("ItemCellMagic")
	assert_str(String(ItemCell.variation("ItemTooltip", Item.Rarity.UNIQUE))).is_equal(
		"ItemTooltipUnique"
	)


func test_empty_cell_has_no_tooltip() -> void:
	var cell: ItemCell = auto_free(ItemCell.new())
	cell.show_empty(&"weapon")
	assert_bool(cell.has_item()).is_false()
	assert_object(cell.tooltip_panel()).is_null()


func test_tooltip_shows_the_header_then_the_affixes() -> void:
	var cell: ItemCell = auto_free(ItemCell.new())
	var affixes: PackedStringArray = ["+3 Armour", "+2% Life"]
	cell.show_item(_item(&"ring", 5, Item.Rarity.RARE), "Iron Ring", "Rare, iLvl 5", "", affixes)
	assert_str(String(cell.theme_type_variation)).is_equal("ItemCellRare")
	var panel: PanelContainer = cell.tooltip_panel()
	assert_str(String(panel.theme_type_variation)).is_equal("ItemTooltipRare")
	var box: VBoxContainer = panel.get_child(0)
	# Header, separator, two affixes: no effect block for an item that is not Unique.
	assert_int(box.get_child_count()).is_equal(4)
	var titles: VBoxContainer = box.get_child(0).get_child(1)
	var title: Label = titles.get_child(0)
	assert_str(title.text).is_equal("Iron Ring")
	assert_str(String(title.theme_type_variation)).is_equal("ItemNameRare")
	assert_str(String((titles.get_child(1) as Label).theme_type_variation)).is_equal("ItemSubtitle")
	assert_object(box.get_child(1)).is_instanceof(NinePatchRect)
	assert_str(String((box.get_child(3) as Label).theme_type_variation)).is_equal("ItemAffix")


func test_unique_effect_gets_its_own_block() -> void:
	var cell: ItemCell = auto_free(ItemCell.new())
	var item: Item = _item(&"ring", 5, Item.Rarity.UNIQUE, &"eternal_loop_seal")
	cell.show_item(item, "Seal", "Unique, iLvl 5", "Loops forever", ["+1 Armour"])
	var box: VBoxContainer = cell.tooltip_panel().get_child(0)
	# Header, separator, effect, separator, affix.
	assert_int(box.get_child_count()).is_equal(5)
	var effect: Label = box.get_child(2)
	assert_str(effect.text).is_equal("Loops forever")
	assert_str(String(effect.theme_type_variation)).is_equal("ItemEffect")
	assert_object(box.get_child(3)).is_instanceof(NinePatchRect)
