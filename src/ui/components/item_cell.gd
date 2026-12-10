class_name ItemCell
extends PanelContainer
## Inventory cell (docs/art/m4 §1-3): the item's icon on the frame of its rarity, or the
## slot's silhouette when the slot is empty. Hovering a filled cell shows the item tooltip:
## a frame edged in the rarity colour, the icon and the name (in the rarity colour) with the
## rarity and item level under it, then the Unique effect and the affixes, each block split by
## an iron separator (docs/art/referencias/ui/ui_m4.md).
##
## Pure presentation: it shows what it is given and never touches game state.

## Items from this item level on use the second visual tier (biome II).
const TIER_2_FROM_ILVL: int = 101
const TOOLTIP_WIDTH: float = 420.0
## The rarity cell (36 sprite px at x3) and the gap to the name beside it in the header.
const CELL_WIDTH: int = 108
const HEADER_GAP: int = 12
const TOOLTIP_GAP: float = 8.0
const EMPTY_ALPHA: float = 0.45
const EQUIPMENT_ICON: String = "res://assets/icons/equipo/%s_t%d.aseprite"
const UNIQUE_ICON: String = "res://assets/icons/unicos/%s.aseprite"
const SILHOUETTE: String = "res://assets/ui/ranura_%s.aseprite"
const SEPARATOR: Texture2D = preload("res://assets/ui/separador_objeto.aseprite")
## End caps of the separator (8 sprite px at x3): the part that never stretches.
const SEPARATOR_CAP: int = 24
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
var _subtitle: String = ""
var _effect: String = ""
var _affixes: PackedStringArray = PackedStringArray()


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


## Theme variation of a cell (prefix "ItemCell"), tooltip ("ItemTooltip") or item name
## label ("ItemName") of [param rarity].
static func variation(prefix: String, rarity: int) -> StringName:
	return StringName(prefix + RARITY_NAMES.get(rarity, "Common"))


## Shows [param item]. Its tooltip shows [param name_text], [param subtitle] (rarity and item
## level), the Unique [param effect] (empty for other items) and the [param affixes].
func show_item(
	item: Item, name_text: String, subtitle: String, effect: String, affixes: PackedStringArray
) -> void:
	_rarity = item.rarity
	_name_text = name_text
	_subtitle = subtitle
	_effect = effect
	_affixes = affixes
	theme_type_variation = variation("ItemCell", item.rarity)
	_icon.texture = load(icon_path(item))
	_icon.modulate.a = 1.0


## Shows the silhouette of the empty [param slot].
func show_empty(slot: StringName) -> void:
	_name_text = ""
	_subtitle = ""
	_effect = ""
	_affixes = PackedStringArray()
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
	box.add_child(_header())
	if not _effect.is_empty():
		box.add_child(separator())
		box.add_child(_line(_effect, &"ItemEffect", TOOLTIP_WIDTH))
	if not _affixes.is_empty():
		box.add_child(separator())
		for affix: String in _affixes:
			box.add_child(_line(affix, &"ItemAffix", TOOLTIP_WIDTH))
	return _tooltip


## An iron section separator as wide as its container.
static func separator() -> NinePatchRect:
	var rule: NinePatchRect = NinePatchRect.new()
	rule.texture = SEPARATOR
	rule.patch_margin_left = SEPARATOR_CAP
	rule.patch_margin_right = SEPARATOR_CAP
	rule.custom_minimum_size = Vector2(0, SEPARATOR.get_height())
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


## The tooltip header: the item's icon on its rarity cell, then its name over its subtitle.
func _header() -> HBoxContainer:
	var header: HBoxContainer = HBoxContainer.new()
	var cell: PanelContainer = PanelContainer.new()
	cell.theme_type_variation = variation("ItemCell", _rarity)
	cell.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var icon: TextureRect = TextureRect.new()
	icon.texture = _icon.texture
	cell.add_child(icon)
	header.add_child(cell)
	var titles: VBoxContainer = VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	# The name wraps beside the icon cell; its width is what the cell leaves.
	header.add_theme_constant_override(&"separation", HEADER_GAP)
	var width: float = TOOLTIP_WIDTH - CELL_WIDTH - HEADER_GAP
	titles.add_child(_line(_name_text, variation("ItemName", _rarity), width))
	titles.add_child(_line(_subtitle, &"ItemSubtitle", width))
	header.add_child(titles)
	return header


## A wrapping tooltip line of [param width] in the Label variation [param kind].
func _line(text: String, kind: StringName, width: float) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.theme_type_variation = kind
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# A wrapping label needs its width up front, or it measures one word per line.
	label.custom_minimum_size = Vector2(width, 0)
	return label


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
