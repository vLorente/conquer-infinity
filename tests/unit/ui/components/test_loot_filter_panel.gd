extends GdUnitTestSuite
## Tests for LootFilterPanel (src/ui/components/loot_filter_panel.gd).

var _panel: LootFilterPanel
var _filter: LootFilterState


func before_test() -> void:
	_panel = auto_free(LootFilterPanel.new())
	add_child(_panel)
	_filter = LootFilterState.new()


func test_shows_the_filter_settings() -> void:
	_filter.set_min_rarity(&"ring", Item.Rarity.RARE)
	_filter.set_ilvl_rule(true, 15)
	_filter.set_affix_wanted(&"critical_chance", true)
	_filter.set_min_tier(8)
	_panel.refresh(_filter)
	assert_int(_panel._rarity_options[&"ring"].get_selected_id()).is_equal(Item.Rarity.RARE)
	assert_int(_panel._rarity_options[&"weapon"].get_selected_id()).is_equal(Item.Rarity.COMMON)
	assert_bool(_panel._ilvl_rule.button_pressed).is_true()
	assert_float(_panel._ilvl_margin.value).is_equal(15.0)
	assert_bool(_panel._affix_boxes[&"critical_chance"].button_pressed).is_true()
	assert_bool(_panel._affix_boxes[&"max_rage"].button_pressed).is_false()
	assert_int(_panel._tier_option.get_selected_id()).is_equal(8)


func test_lists_every_affix_once() -> void:
	var ids: Array[StringName] = []
	for affix: AffixDef in DataRegistry.affixes:
		if not affix.id in ids:
			ids.append(affix.id)
	assert_int(_panel._affix_boxes.size()).is_equal(ids.size())


func test_refresh_never_changes_the_filter() -> void:
	_filter.set_affix_wanted(&"max_rage", true)
	var before: Dictionary = _filter.to_dict()
	var revision: int = _filter.revision
	_panel.refresh(_filter)
	assert_int(_filter.revision).is_equal(revision)
	assert_dict(_filter.to_dict()).is_equal(before)
