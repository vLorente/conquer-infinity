class_name FrenzyTrail
extends Node2D
## Frenzy afterimages: crimson copies of the target's recent frames that fade out behind it.
##
## While active, it snapshots the target AnimatedSprite2D every interval and keeps at most
## max_ghosts copies, each drawn with frenzy_trail.gdshader in one flat colour (newest the
## brightest) and faded to nothing over its lifetime. Pure presentation: it reads the sprite
## and never touches game state. Put it before the target in the tree so the ghosts sit behind.

const SHADER: Shader = preload("res://src/ui/fx/frenzy_trail.gdshader")
## Ghost colours from newest to oldest (Resurrect 64 crimson ramp).
const TINTS: Array[Color] = [Color("#e83b3b"), Color("#ae2334"), Color("#6e2727")]

## The sprite whose frames are copied.
@export var target: AnimatedSprite2D
## Whether new ghosts are spawned; existing ones always finish fading.
@export var active: bool = false:
	set = set_active
## Seconds between snapshots.
@export var interval: float = 0.06
## Seconds a ghost takes to fade out.
@export var lifetime: float = 0.24
## Most ghosts alive at once; the oldest is dropped first.
@export var max_ghosts: int = 3

var _since_snapshot: float = 0.0
var _ghosts: Array[Sprite2D] = []
var _ages: Array[float] = []


## Returns a ghost's opacity: start strength, falling linearly to 0 at lifetime.
static func ghost_strength(age: float, life: float, start: float = 0.7) -> float:
	if life <= 0.0:
		return 0.0
	return start * clampf(1.0 - age / life, 0.0, 1.0)


## Starts or stops spawning ghosts. Starting snapshots on the next tick.
func set_active(value: bool) -> void:
	active = value
	_since_snapshot = interval


## Number of ghosts currently alive.
func ghost_count() -> int:
	return _ghosts.size()


func _process(delta: float) -> void:
	tick(delta)


## Advances the trail by delta seconds: ages and fades ghosts, and snapshots when due.
func tick(delta: float) -> void:
	for i: int in range(_ghosts.size() - 1, -1, -1):
		_ages[i] += delta
		if _ages[i] >= lifetime:
			_remove(i)
	for i: int in _ghosts.size():
		var mat: ShaderMaterial = _ghosts[i].material as ShaderMaterial
		mat.set_shader_parameter("strength", ghost_strength(_ages[i], lifetime))
	if not active:
		return
	_since_snapshot += delta
	if _since_snapshot >= interval:
		_since_snapshot = 0.0
		snapshot()


## Copies the target's current frame as a new ghost. Does nothing without a target frame.
func snapshot() -> void:
	if target == null or target.sprite_frames == null:
		return
	var anim: StringName = target.animation
	if not target.sprite_frames.has_animation(anim):
		return
	var ghost: Sprite2D = Sprite2D.new()
	ghost.texture = target.sprite_frames.get_frame_texture(anim, target.frame)
	ghost.centered = target.centered
	ghost.offset = target.offset
	ghost.flip_h = target.flip_h
	ghost.flip_v = target.flip_v
	ghost.top_level = true
	ghost.global_transform = target.global_transform
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("strength", ghost_strength(0.0, lifetime))
	ghost.material = mat
	add_child(ghost)
	_ghosts.push_front(ghost)
	_ages.push_front(0.0)
	while _ghosts.size() > max_ghosts:
		_remove(_ghosts.size() - 1)
	for i: int in _ghosts.size():
		var tint: Color = TINTS[mini(i, TINTS.size() - 1)]
		(_ghosts[i].material as ShaderMaterial).set_shader_parameter("tint", tint)


func _remove(index: int) -> void:
	_ghosts[index].queue_free()
	_ghosts.remove_at(index)
	_ages.remove_at(index)
