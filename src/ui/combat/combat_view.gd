class_name CombatView
extends Control
## Combat stage: a 320x180 pixel-art SubViewport shown at an integer scale.
##
## The project stretches the whole UI from a 1920x1080 base (canvas_items), so the screen scale
## is fractional at most window sizes. This view picks the largest whole number of screen pixels
## per art pixel that fits (x4 at 1080p, x3 at 900p, x8 at 4K) and centres the stage in its slot,
## so sprite pixels never get uneven sizes (art direction §3). It only presents; it never
## touches game state.

## Native resolution of the combat stage, in art pixels (docs/art/m2 §1).
const NATIVE_SIZE: Vector2 = Vector2(320, 180)
## Art scale at the 1920x1080 reference resolution.
const REFERENCE_SCALE: float = 4.0
## Tolerance so a screen scale like 0.99999 still counts as x4 instead of x3.
const SCALE_EPSILON: float = 0.001

@onready var _stage: SubViewportContainer = $Stage


func _ready() -> void:
	resized.connect(_fit_stage)
	get_viewport().size_changed.connect(_fit_stage)
	_fit_stage()


## Returns how many screen pixels one art pixel covers for a given UI-to-screen scale.
static func integer_scale_for(screen_scale: float) -> int:
	return maxi(1, floori(REFERENCE_SCALE * screen_scale + SCALE_EPSILON))


func _fit_stage() -> void:
	var to_screen: Transform2D = get_viewport().get_stretch_transform()
	var screen_scale: float = to_screen.get_scale().x
	if screen_scale <= 0.0:
		return
	var pixels: int = integer_scale_for(screen_scale)
	var stage_scale: float = pixels / screen_scale
	_stage.scale = Vector2(stage_scale, stage_scale)
	var centred: Vector2 = (size - NATIVE_SIZE * stage_scale) * 0.5
	# Snap the stage's top-left corner to a whole screen pixel.
	var to_canvas: Transform2D = get_global_transform_with_canvas()
	var screen_pos: Vector2 = (to_screen * to_canvas * centred).round()
	_stage.position = to_canvas.affine_inverse() * (to_screen.affine_inverse() * screen_pos)
