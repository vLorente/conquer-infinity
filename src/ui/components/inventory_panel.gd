class_name InventoryPanel
extends VBoxContainer
## Placeholder inventory UI (M4a): equipped items, stash, Gambling Shop, the
## auto-equip toggle, the Loot Filter button and the forge materials (M4b). Reads
## the Game session and sends commands to the Game
## autoload; it never mutates game state itself.

const REFRESH_INTERVAL_SEC: float = 0.5
const EQUIPPED_COLUMNS: int = 5
const RARITY_KEYS: Dictionary[int, String] = {
	Item.Rarity.COMMON: "RARITY_COMMON",
	Item.Rarity.MAGIC: "RARITY_MAGIC",
	Item.Rarity.RARE: "RARITY_RARE",
	Item.Rarity.UNIQUE: "RARITY_UNIQUE",
}

var _style: NumberStyle
var _since_refresh: float = REFRESH_INTERVAL_SEC
var _shown_revision: int = -1
var _shown_inventory: InventoryState
var _equipped_box: GridContainer
var _stash_box: VBoxContainer
var _stash_title: Label
var _gamble_cost: Label
var _gamble_buttons: Dictionary[StringName, Button] = {}
var _auto_equip: CheckButton
var _materials: Label
var _filter_panel: LootFilterPanel


func _ready() -> void:
	_style = NumberStyle.from_translations(tr)
	add_theme_constant_override("separation", 8)
	_add_title("UI_EQUIPMENT")
	_equipped_box = GridContainer.new()
	_equipped_box.columns = EQUIPPED_COLUMNS
	add_child(_equipped_box)
	_add_title("UI_GAMBLING_SHOP")
	_gamble_cost = Label.new()
	add_child(_gamble_cost)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	add_child(grid)
	for item_type: String in ItemBaseDef.ITEM_TYPES:
		var button: Button = Button.new()
		button.text = "ITEM_TYPE_%s" % item_type.to_upper()
		button.pressed.connect(_on_gamble_pressed.bind(StringName(item_type)))
		grid.add_child(button)
		_gamble_buttons[StringName(item_type)] = button
	_auto_equip = CheckButton.new()
	_auto_equip.text = "UI_AUTO_EQUIP"
	_auto_equip.toggled.connect(Game.set_auto_equip)
	add_child(_auto_equip)
	var filter_button: Button = Button.new()
	filter_button.text = "UI_LOOT_FILTER"
	add_child(filter_button)
	_filter_panel = LootFilterPanel.new()
	add_child(_filter_panel)
	filter_button.pressed.connect(_filter_panel.open)
	_materials = Label.new()
	add_child(_materials)
	_stash_title = _add_title("UI_STASH")
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 300)
	add_child(scroll)
	_stash_box = VBoxContainer.new()
	_stash_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_stash_box)


func _process(delta: float) -> void:
	if not Game.is_running():
		return
	_since_refresh += delta
	if _since_refresh < REFRESH_INTERVAL_SEC:
		return
	_since_refresh = 0.0
	var session: GameSession = Game.session
	var cost: BigNumber = session.loot.gamble_cost()
	_gamble_cost.text = tr("UI_GAMBLE_COST").format({"value": _fmt(cost)})
	for button: Button in _gamble_buttons.values():
		button.disabled = session.run.gold.lt(cost)
	_auto_equip.set_pressed_no_signal(session.account.inventory.auto_equip)
	_materials.text = (
		tr("UI_MATERIALS")
		. format(
			{
				"dust": session.account.material(&"forge_dust"),
				"essence": session.account.material(&"crystal_essence"),
				"shard": session.account.material(&"relic_shard"),
			}
		)
	)
	var inventory: InventoryState = session.account.inventory
	if inventory != _shown_inventory or inventory.revision != _shown_revision:
		_shown_inventory = inventory
		_shown_revision = inventory.revision
		_rebuild(session)


func _rebuild(session: GameSession) -> void:
	var inventory: InventoryState = session.account.inventory
	for child: Node in _equipped_box.get_children():
		child.queue_free()
	for slot: StringName in InventoryState.SLOTS:
		var item: Item = inventory.equipped_item(slot)
		var cell: ItemCell = ItemCell.new()
		if item == null:
			cell.show_empty(slot)
		else:
			show_in(cell, session, item)
		_equipped_box.add_child(cell)
	for child: Node in _stash_box.get_children():
		child.queue_free()
	var stash: Array[Item] = inventory.stash_items()
	_stash_title.text = tr("UI_STASH_COUNT").format(
		{"count": stash.size(), "capacity": DataRegistry.balance.get_int(&"stash_capacity")}
	)
	stash.reverse()
	for item: Item in stash:
		_stash_box.add_child(_stash_row(session, item))


func _stash_row(session: GameSession, item: Item) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	var cell: ItemCell = ItemCell.new()
	show_in(cell, session, item)
	cell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(cell)
	var label: Label = Label.new()
	label.text = (tr("UI_ITEM_HEADER").format(
		{"name": item_name(item), "rarity": tr(RARITY_KEYS[item.rarity]), "ilvl": item.ilvl}
	))
	label.theme_type_variation = ItemCell.variation("ItemName", item.rarity)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	for slot: StringName in InventoryState.slots_for_type(item.item_type):
		var equip: Button = Button.new()
		equip.text = tr("UI_EQUIP_IN").format({"slot": tr("SLOT_%s" % String(slot).to_upper())})
		equip.pressed.connect(Game.equip.bind(item.uid, slot))
		row.add_child(equip)
	var dismantle: Button = Button.new()
	dismantle.text = "UI_DISMANTLE"
	dismantle.pressed.connect(Game.dismantle.bind(item.uid))
	row.add_child(dismantle)
	return row


## Display name of [param item]: its Unique name, or its base name.
func item_name(item: Item) -> String:
	var unique: UniqueDef = DataRegistry.uniques.get(item.unique_id)
	if item.is_unique() and unique != null:
		return tr(unique.name_key())
	return tr("ITEM_BASE_%s" % String(item.base_id).to_upper())


## Shows [param item] in [param cell] with its tooltip text.
func show_in(cell: ItemCell, session: GameSession, item: Item) -> void:
	cell.show_item(
		item, item_name(item), item_subtitle(item), item_effect(item), item_affixes(session, item)
	)


## Rarity and item level of [param item].
func item_subtitle(item: Item) -> String:
	return tr("UI_ITEM_RARITY_LEVEL").format(
		{"rarity": tr(RARITY_KEYS[item.rarity]), "ilvl": item.ilvl}
	)


## Effect of a Unique [param item] ("" for any other item).
func item_effect(item: Item) -> String:
	var unique: UniqueDef = DataRegistry.uniques.get(item.unique_id)
	if not item.is_unique() or unique == null:
		return ""
	var values: Dictionary = unique.description_values(DataRegistry.balance)
	for key: String in values:
		values[key] = String.num(float(values[key]), 1)
	return tr(unique.desc_key()).format(values)


## One line per affix of [param item].
func item_affixes(session: GameSession, item: Item) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for affix: Dictionary in item.affixes:
		var value: String
		if StringName(affix["stat"]) == &"added_damage":
			var damage: BigNumber = session.curve.weapon_damage(item.ilvl)
			value = _fmt(damage.mul_scalar_in_place(float(affix["value"])))
		elif String(affix["stat"]) in AffixDef.FLAT_STATS:
			value = String.num(float(affix["value"]), 1)
		else:
			value = String.num(float(affix["value"]) * 100.0, 1)
		var key: String = "AFFIX_%s" % String(affix["id"]).to_upper()
		lines.append(tr(key).format({"value": value}))
	return lines


func _add_title(key: String) -> Label:
	var label: Label = Label.new()
	label.text = key
	label.add_theme_font_size_override("font_size", 32)
	add_child(label)
	return label


func _on_gamble_pressed(item_type: StringName) -> void:
	Game.gamble(item_type)


func _fmt(value: BigNumber) -> String:
	return BigNumberFormatter.format(value, BigNumberFormatter.Notation.SUFFIX, _style)
