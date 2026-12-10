class_name DamageNumbers
extends Control
## Floating damage numbers over the combat stage (docs/art/m2 §5, m3 §5).
##
## The numbers are drawn at UI resolution with the theme variations DamageNormal,
## DamageCritical, DamageClick and DamageBleed, so they stay sharp while the stage is
## pixel-scaled. Each one rises and fades; when too many are alive the oldest goes first.
## Presentation only.

const RISE_PX: float = 48.0
const LIFETIME_SEC: float = 0.7
const MAX_ALIVE: int = 24

var _alive: Array[Label] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Shows [param text] in the style [param variation], centred on [param at] (local px).
func spawn(text: String, variation: StringName, at: Vector2) -> void:
	if _alive.size() >= MAX_ALIVE:
		_alive.pop_front().queue_free()
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	label.reset_size()
	label.position = at - label.size * 0.5
	_alive.append(label)
	var tween: Tween = label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y - RISE_PX, LIFETIME_SEC)
	tween.tween_property(label, "modulate:a", 0.0, LIFETIME_SEC).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(_expire.bind(label))


func _expire(label: Label) -> void:
	_alive.erase(label)
	label.queue_free()
