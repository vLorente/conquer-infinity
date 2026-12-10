class_name LootFilterPanel
extends PopupPanel
## Loot Filter settings (GDD Loot §7.1): minimum rarity per item type, the item level
## rule and the wanted affixes with their minimum Tier. Reads the account's
## [LootFilterState] and sends every change to the Game autoload.

const RARITIES: Array[int] = [
	Item.Rarity.COMMON, Item.Rarity.MAGIC, Item.Rarity.RARE, Item.Rarity.UNIQUE
]

var _shown_filter: LootFilterState
var _shown_revision: int = -1
var _rarity_options: Dictionary[StringName, OptionButton] = {}
var _ilvl_rule: CheckBox
var _ilvl_margin: SpinBox
var _affix_boxes: Dictionary[StringName, CheckBox] = {}
var _tier_option: OptionButton
## Tiers offered for wanted affixes, worst first: those of the affix data.
var _tiers: Array[int] = []


func _ready() -> void:
	var margin: MarginContainer = MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	add_child(margin)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	_add_label(box, "UI_LOOT_FILTER")
	_add_label(box, "UI_FILTER_MIN_RARITY")
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	box.add_child(grid)
	for item_type: String in ItemBaseDef.ITEM_TYPES:
		_add_label(grid, "ITEM_TYPE_%s" % item_type.to_upper())
		var option: OptionButton = _rarity_option()
		option.item_selected.connect(_on_rarity_selected.bind(StringName(item_type)))
		grid.add_child(option)
		_rarity_options[StringName(item_type)] = option
	var ilvl_row: HBoxContainer = HBoxContainer.new()
	box.add_child(ilvl_row)
	_ilvl_rule = CheckBox.new()
	_ilvl_rule.text = "UI_FILTER_ILVL_RULE"
	_ilvl_rule.toggled.connect(_on_ilvl_changed.unbind(1))
	ilvl_row.add_child(_ilvl_rule)
	_ilvl_margin = SpinBox.new()
	_ilvl_margin.min_value = 0
	_ilvl_margin.max_value = 100000
	_ilvl_margin.value_changed.connect(_on_ilvl_changed.unbind(1))
	ilvl_row.add_child(_ilvl_margin)
	_add_label(box, "UI_FILTER_WANTED_AFFIXES")
	var affix_grid: GridContainer = GridContainer.new()
	affix_grid.columns = 2
	box.add_child(affix_grid)
	for affix_id: StringName in _affix_ids():
		var check: CheckBox = CheckBox.new()
		check.text = "AFFIX_NAME_%s" % String(affix_id).to_upper()
		check.toggled.connect(_on_affix_toggled.bind(affix_id))
		affix_grid.add_child(check)
		_affix_boxes[affix_id] = check
	var tier_row: HBoxContainer = HBoxContainer.new()
	box.add_child(tier_row)
	_add_label(tier_row, "UI_FILTER_MIN_TIER")
	_tier_option = OptionButton.new()
	_tiers = _affix_tiers()
	for tier: int in _tiers:
		_tier_option.add_item(tr("UI_TIER").format({"tier": tier}), tier)
	_tier_option.item_selected.connect(_on_tier_selected)
	tier_row.add_child(_tier_option)


func _process(_delta: float) -> void:
	if not visible or not Game.is_running():
		return
	refresh(Game.session.account.loot_filter)


## Shows the panel centred on screen with the current settings.
func open() -> void:
	_shown_revision = -1
	popup_centered()


## Shows [param filter] when it changed since the last call. Never changes it.
func refresh(filter: LootFilterState) -> void:
	if filter == _shown_filter and filter.revision == _shown_revision:
		return
	_shown_filter = filter
	_shown_revision = filter.revision
	for item_type: StringName in _rarity_options:
		_rarity_options[item_type].select(RARITIES.find(filter.min_rarity_of(item_type)))
	_ilvl_rule.set_pressed_no_signal(filter.ilvl_rule_enabled)
	_ilvl_margin.set_value_no_signal(filter.ilvl_margin)
	_ilvl_margin.editable = filter.ilvl_rule_enabled
	for affix_id: StringName in _affix_boxes:
		_affix_boxes[affix_id].set_pressed_no_signal(affix_id in filter.wanted_affixes)
	_tier_option.select(_tier_index(filter.min_tier))


func _rarity_option() -> OptionButton:
	var option: OptionButton = OptionButton.new()
	for rarity: int in RARITIES:
		option.add_item(InventoryPanel.RARITY_KEYS[rarity], rarity)
	return option


func _affix_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for affix: AffixDef in DataRegistry.affixes:
		if not affix.id in ids:
			ids.append(affix.id)
	return ids


func _affix_tiers() -> Array[int]:
	var tiers: Array[int] = []
	for affix: AffixDef in DataRegistry.affixes:
		if not affix.tier in tiers:
			tiers.append(affix.tier)
	tiers.sort()
	tiers.reverse()
	return tiers


## Option of the best offered Tier that is not better than [param tier].
func _tier_index(tier: int) -> int:
	var index: int = 0
	for i: int in _tiers.size():
		if _tiers[i] >= tier:
			index = i
	return index


func _add_label(parent: Node, key: String) -> Label:
	var label: Label = Label.new()
	label.text = key
	parent.add_child(label)
	return label


func _on_rarity_selected(index: int, item_type: StringName) -> void:
	Game.set_filter_min_rarity(item_type, RARITIES[index])


func _on_ilvl_changed() -> void:
	Game.set_filter_ilvl_rule(_ilvl_rule.button_pressed, int(_ilvl_margin.value))


func _on_affix_toggled(pressed: bool, affix_id: StringName) -> void:
	Game.set_filter_affix_wanted(affix_id, pressed)


func _on_tier_selected(index: int) -> void:
	Game.set_filter_min_tier(_tiers[index])
