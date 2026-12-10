class_name ItemCell
extends PanelContainer
## Inventory cell (docs/art/m4 §1-3): the item's icon on the frame of its rarity, or the
## slot's silhouette when the slot is empty. Hovering a filled cell shows the item tooltip,
## whose header is tinted by rarity and holds the item name.
##
## Pure presentation: it shows what it is given and never touches game state.

## Items from this item level on use the second visual tier (biome II).
const TIER_2_FROM_ILVL: int = 101
const NAME_FONT_SIZE: int = 16
## The tinted header of the tooltip frame is this tall; the name sits inside it.
const HEADER_HEIGHT: float = 27.0
const TOOLTIP_WIDTH: float = 420.0
const TOOLTIP_GAP: float = 8.0
const EMPTY_ALPHA: float = 0.45
const EQUIPMENT_ICON: String = "res://assets/icons/equipo/%s_t%d.aseprite"
const UNIQUE_ICON: String = "res://assets/icons/unicos/%s.aseprite"
const SILHOUETTE: String = "res://assets/ui/ranura_%s.aseprite"
## Item type -> art name of its base and slot silhouette.
const TYPE_ART: Dictionary = {
	&"weapon": "espada",
	&"offhand": "escudo",
	&"helmet": "yelmo",
	&"chest": "coraza",
	&"gloves": "guanteletes",
	&"boots": "grebas",
	&"amulet": "amuleto",
	&"ring": "anillo",
}
## Unique id (data/source/uniques.csv) -> icon name.
const UNIQUE_ART: Dictionary = {
	&"compulsive_hammer_edge": "filo_martillo_compulsivo",
	&"titan_skullbreaker": "quebrantacraneos_titan",
	&"black_thorn_aegis": "egida_espinas_negras",
	&"blind_fury_helm": "yelmo_furia_ciega",
	&"ascetic_mantle": "manto_asceta",
	&"dried_blood_claws": "garras_sangre_seca",
	&"frenzied_click_gauntlets": "guanteletes_clic_frenetico",
	&"relentless_charge_greaves": "grebas_carga_implacable",
	&"executioner_talisman": "talisman_verdugo",
	&"eternal_loop_seal": "sello_bucle_eterno",
}
const RARITY_NAMES: Dictionary[int, String] = {
	Item.Rarity.COMMON: "Common",
	Item.Rarity.MAGIC: "Magic",
	Item.Rarity.RARE: "Rare",
	Item.Rarity.UNIQUE: "Unique",
}

var _icon: TextureRect = TextureRect.new()
var _tooltip: PanelContainer = null
var _rarity: int = Item.Rarity.COMMON
var _name_text: String = ""
var _lines: PackedStringArray = PackedStringArray()


func _init() -> void:
	theme_type_variation = &"ItemCellCommon"
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	mouse_entered.connect(_show_tooltip)
	mouse_exited.connect(_hide_tooltip)


## Visual tier (1 or 2) of an item of [param ilvl].
static func tier(ilvl: int) -> int:
	return 2 if ilvl >= TIER_2_FROM_ILVL else 1


## Icon file of [param item]: its Unique icon, or its base's icon for its tier.
static func icon_path(item: Item) -> String:
	if item.is_unique() and UNIQUE_ART.has(item.unique_id):
		return UNIQUE_ICON % UNIQUE_ART[item.unique_id]
	return EQUIPMENT_ICON % [TYPE_ART.get(item.item_type, "espada"), tier(item.ilvl)]


## Silhouette file of the empty equipment [param slot] (both ring slots share one).
static func silhouette_path(slot: StringName) -> String:
	var item_type: StringName = &"ring" if String(slot).begins_with("ring") else slot
	return SILHOUETTE % TYPE_ART.get(item_type, "espada")


## Theme variation of a cell (prefix "ItemCell") or tooltip (prefix "ItemTooltip").
static func variation(prefix: String, rarity: int) -> StringName:
	return StringName(prefix + RARITY_NAMES.get(rarity, "Common"))


## Shows [param item]; the tooltip shows [param name_text] in its header and [param lines].
func show_item(item: Item, name_text: String, lines: PackedStringArray) -> void:
	_rarity = item.rarity
	_name_text = name_text
	_lines = lines
	theme_type_variation = variation("ItemCell", item.rarity)
	_icon.texture = load(icon_path(item))
	_icon.modulate.a = 1.0


## Shows the silhouette of the empty [param slot].
func show_empty(slot: StringName) -> void:
	_name_text = ""
	_lines = PackedStringArray()
	theme_type_variation = &"ItemCellCommon"
	_icon.texture = load(silhouette_path(slot))
	_icon.modulate.a = EMPTY_ALPHA


## True while the cell holds an item.
func has_item() -> bool:
	return not _name_text.is_empty()


## The tooltip panel, built on demand (null for an empty cell).
func tooltip_panel() -> PanelContainer:
	if not has_item():
		return null
	if _tooltip == null:
		_tooltip = PanelContainer.new()
		_tooltip.top_level = true
		_tooltip.z_index = 100
		_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tooltip.visible = false
		add_child(_tooltip)
	for child: Node in _tooltip.get_children():
		child.free()
	_tooltip.theme_type_variation = variation("ItemTooltip", _rarity)
	var box: VBoxContainer = VBoxContainer.new()
	box.custom_minimum_size = Vector2(TOOLTIP_WIDTH, 0)
	_tooltip.add_child(box)
	var title: Label = Label.new()
	title.text = _name_text
	title.add_theme_font_size_override(&"font_size", NAME_FONT_SIZE)
	title.custom_minimum_size = Vector2(0, HEADER_HEIGHT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(title)
	for line: String in _lines:
		var body: Label = Label.new()
		body.text = line
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# A wrapping label needs its width up front, or it measures one word per line.
		body.custom_minimum_size = Vector2(TOOLTIP_WIDTH, 0)
		box.add_child(body)
	return _tooltip


func _show_tooltip() -> void:
	var panel: PanelContainer = tooltip_panel()
	if panel == null:
		return
	panel.modulate.a = 0.0
	panel.visible = true
	# The wrapped lines only settle their height after a layout pass: place it then.
	_place_tooltip.call_deferred()


func _place_tooltip() -> void:
	if _tooltip == null or not _tooltip.visible:
		return
	_tooltip.reset_size()
	var at: Vector2 = global_position + Vector2(size.x + TOOLTIP_GAP, 0)
	var screen: Vector2 = get_viewport_rect().size
	if at.x + _tooltip.size.x > screen.x:
		at.x = global_position.x - TOOLTIP_GAP - _tooltip.size.x
	at.y = clampf(at.y, 0.0, maxf(screen.y - _tooltip.size.y, 0.0))
	_tooltip.global_position = at
	_tooltip.modulate.a = 1.0


func _hide_tooltip() -> void:
	if _tooltip != null:
		_tooltip.visible = false
