class_name StatusIcons
extends HBoxContainer
## Status icons of the fight (docs/art/m3 §4): Bleed on the enemy and Exposure on an Area
## Boss, both with their stack counts, and the Warrior's Frenzy.
##
## Built in code so the screen only needs one node; it reads the session and never
## changes game state. Stunned has no source in the simulation yet, so it is not shown.

const ICON_SIZE: Vector2 = Vector2(48, 48)
const COUNT_FONT_SIZE: int = 24
const BLEED: Texture2D = preload("res://assets/icons/estados/estado_sangrado.aseprite")
const FRENZY: Texture2D = preload("res://assets/icons/estados/estado_frenesi.aseprite")
const EXPOSURE: Texture2D = preload("res://assets/icons/estados/estado_exposicion.aseprite")

var _bleed: Control
var _frenzy: Control
var _exposure: Control


func _init() -> void:
	_bleed = _icon(BLEED)
	_frenzy = _icon(FRENZY)
	_exposure = _icon(EXPOSURE)


## Text of a stack counter: empty below two stacks, where the icon alone says it all.
static func stack_text(stacks: int) -> String:
	return str(stacks) if stacks > 1 else ""


## Shows the statuses active in [param session].
func refresh(session: GameSession) -> void:
	var attack: AttackState = session.combat.attack_state()
	var fight: BossFight = session.combat.boss()
	_show(_bleed, attack.bleed_stacks())
	_show(_frenzy, 1 if attack.is_frenzied() else 0)
	_show(_exposure, fight.exposure_stacks if fight != null else 0)


func _show(slot: Control, stacks: int) -> void:
	slot.visible = stacks > 0
	(slot.get_child(1) as Label).text = stack_text(stacks)


func _icon(texture: Texture2D) -> Control:
	var slot: Control = Control.new()
	slot.custom_minimum_size = ICON_SIZE
	slot.visible = false
	var image: TextureRect = TextureRect.new()
	image.texture = texture
	slot.add_child(image)
	var count: Label = Label.new()
	count.theme_type_variation = &"DamageNormal"
	count.add_theme_font_size_override(&"font_size", COUNT_FONT_SIZE)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	count.offset_right = 6
	count.offset_bottom = 6
	slot.add_child(count)
	add_child(slot)
	return slot
