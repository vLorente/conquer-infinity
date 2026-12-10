class_name CombatView
extends Control
## Combat stage: a 480x270 pixel-art SubViewport shown at an integer scale.
##
## The project stretches the whole UI from a 1920x1080 base (canvas_items), so the screen scale
## is fractional at most window sizes. This view picks the largest whole number of screen pixels
## per art pixel that fits (x4 at 1080p, x3 at 900p, x8 at 4K) and centres the stage in its slot,
## so sprite pixels never get uneven sizes (art direction §3).
##
## It stages the fight from the session: the enemy of the moment ([EnemyRoster]), the biome
## backgrounds, the Warrior's and the enemy's animations, hit and death effects and damage
## numbers. It only presents; it never touches game state.

## Native resolution of the combat stage, in art pixels (docs/art/m2 §1).
const NATIVE_SIZE: Vector2 = Vector2(480, 270)
## Art scale at the 1920x1080 reference resolution.
const REFERENCE_SCALE: float = 4.0
## Tolerance so a screen scale like 0.99999 still counts as x4 instead of x3.
const SCALE_EPSILON: float = 0.001

## Feet line and the enemy's x; Area Bosses stand against the right edge (docs/art/m2 §1).
const GROUND_Y: float = 229.0
const ENEMY_X: float = 360.0
const BOSS_X: float = 410.0
## A sprite's feet sit on its lowest opaque row, never above this many px from its bottom
## (fliers hover above the line instead of landing on it).
const FEET_MARGIN: int = 5
## After a kill the Warrior walks on the spot while the layers scroll (docs/art/m2 §1).
const WALK_SEC: float = 0.6
const MID_SCROLL_PX_SEC: float = -30.0
const GROUND_SCROLL_PX_SEC: float = -90.0
## The next enemy slides in from this far to the right during the walk.
const ENTER_OFFSET_PX: float = 48.0
## The dissolve noise spans these grey levels (docs/art/referencias/vfx/vfx_m2.md).
const DISSOLVE_FROM: float = 0.15
const DISSOLVE_TO: float = 0.85
const DISSOLVE_SEC: float = 0.45
## A boss's attack timer jumps up by about its interval when it swings.
const BOSS_SWING_JUMP_SEC: float = 0.5
## Hero animations that play once and hand back to idle or walk.
const HERO_ONE_SHOTS: Array[StringName] = [
	&"attack", &"click", &"hit", &"death", &"block", &"victory"
]
const ENEMY_ONE_SHOTS: Array[StringName] = [&"attack", &"hit", &"death"]
## Hit sparks land around the enemy's chest, cycling through these offsets.
const HIT_OFFSETS: Array[Vector2] = [Vector2(-6, -4), Vector2(4, 2), Vector2(-2, 5), Vector2(6, -6)]

# Aseprite sources are loaded at run time, not preloaded: CI has no Aseprite to import them,
# and a failed preload would stop this script (and its tests) from compiling.
const IMPACT: String = "res://assets/vfx/impacto.aseprite"
const CRITICAL: String = "res://assets/vfx/critico.aseprite"
const DEATH_EMBERS: String = "res://assets/vfx/muerte_ascuas.aseprite"
const COIN: String = "res://assets/vfx/moneda.aseprite"
const XP_ORB: String = "res://assets/vfx/orbe_xp.aseprite"
const DISSOLVE_NOISE: String = "res://assets/vfx/ruido_disolucion.aseprite"
const DISSOLVE_SHADER: Shader = preload("res://src/ui/fx/dissolve.gdshader")

var _session: GameSession
var _style: NumberStyle
var _skin: String = ""
var _biome: int = 0
var _frames: Dictionary[String, SpriteFrames] = {}
var _feet: Dictionary[String, Vector2] = {}
var _walk_left: float = 0.0
var _boss_timer: float = 0.0
var _hit_count: int = 0
var _numbers: DamageNumbers = DamageNumbers.new()
var _enemy: AnimatedSprite2D = AnimatedSprite2D.new()
var _effects: Node2D = Node2D.new()

@onready var _stage: SubViewportContainer = $Stage
@onready var _viewport: SubViewport = $Stage/Viewport
@onready var _far: Sprite2D = $Stage/Viewport/Far
@onready var _mid: Sprite2D = $Stage/Viewport/MidParallax/Mid
@onready var _ground: Sprite2D = $Stage/Viewport/GroundParallax/Ground
@onready var _mid_parallax: Parallax2D = $Stage/Viewport/MidParallax
@onready var _ground_parallax: Parallax2D = $Stage/Viewport/GroundParallax
@onready var _hero: AnimatedSprite2D = $Stage/Viewport/Hero


func _ready() -> void:
	resized.connect(_fit_stage)
	get_viewport().size_changed.connect(_fit_stage)
	_fit_stage()
	_hero.sprite_frames = _one_shot_copy(_hero.sprite_frames, HERO_ONE_SHOTS)
	_hero.animation_finished.connect(_on_hero_finished)
	_enemy.centered = false
	_enemy.animation_finished.connect(_on_enemy_finished)
	_viewport.add_child(_enemy)
	_viewport.add_child(_effects)
	add_child(_numbers)
	_style = NumberStyle.from_translations(tr)
	Game.session_started.connect(_on_session_started)
	if Game.is_running():
		bind(Game.session)


## Returns how many screen pixels one art pixel covers for a given UI-to-screen scale.
static func integer_scale_for(screen_scale: float) -> int:
	return maxi(1, floori(REFERENCE_SCALE * screen_scale + SCALE_EPSILON))


## Copy of [param frames] whose [param one_shots] animations play once instead of looping,
## so [signal AnimatedSprite2D.animation_finished] fires for them.
static func _one_shot_copy(frames: SpriteFrames, one_shots: Array[StringName]) -> SpriteFrames:
	var copy: SpriteFrames = frames.duplicate()
	for animation: StringName in copy.get_animation_names():
		if animation in one_shots:
			copy.set_animation_loop(animation, false)
	return copy


func _process(delta: float) -> void:
	if _session == null:
		return
	_sync_biome()
	_sync_enemy()
	_watch_boss_swing()
	_advance_walk(delta)


## Stages [param session] from now on (the Game autoload calls this through its signal).
func bind(session: GameSession) -> void:
	if _session != null:
		var old: WaveCombat = _session.combat
		old.damage_dealt.disconnect(_on_damage_dealt)
		old.enemy_killed.disconnect(_on_enemy_killed)
		old.boss_defeated.disconnect(_on_boss_defeated)
		old.defeated.disconnect(_on_defeated)
	_session = session
	var combat: WaveCombat = _session.combat
	combat.damage_dealt.connect(_on_damage_dealt)
	combat.enemy_killed.connect(_on_enemy_killed)
	combat.boss_defeated.connect(_on_boss_defeated)
	combat.defeated.connect(_on_defeated)
	_skin = ""
	_biome = 0


func _on_session_started() -> void:
	bind(Game.session)


func _sync_biome() -> void:
	var zone: int = _session.run.zone
	var biome: int = EnemyRoster.biome(zone)
	if biome == _biome:
		return
	_biome = biome
	_far.texture = load(EnemyRoster.background_path(zone, "far"))
	_mid.texture = load(EnemyRoster.background_path(zone, "mid"))
	_ground.texture = load(EnemyRoster.background_path(zone, "ground"))


## Puts the sprite of the current enemy on stage when the encounter changes.
func _sync_enemy() -> void:
	var skin: String = _current_skin()
	if skin == _skin:
		return
	_skin = skin
	if _hero.animation == &"death" and not _hero.is_playing():
		_hero.play(&"idle")
	var is_boss: bool = _session.combat.boss() != null
	_enemy.sprite_frames = _frames_for(skin)
	_enemy.offset = _feet[skin]
	var target: Vector2 = Vector2(BOSS_X if is_boss else ENEMY_X, GROUND_Y)
	_enemy.position = target
	if _walk_left > 0.0:
		_enemy.position.x += ENTER_OFFSET_PX
		create_tween().tween_property(_enemy, "position", target, _walk_left)
	_boss_timer = _session.combat.boss().attack_timer if is_boss else 0.0
	_enemy.play(_enemy_base_animation())


func _current_skin() -> String:
	var combat: WaveCombat = _session.combat
	var zone: int = _session.run.zone
	if combat.boss() != null:
		return EnemyRoster.boss_path(zone)
	if combat.is_miniboss():
		return EnemyRoster.miniboss_path(zone)
	return EnemyRoster.standard_path(zone, _session.run.kills_in_zone)


func _frames_for(skin: String) -> SpriteFrames:
	if not _frames.has(skin):
		var frames: SpriteFrames = _one_shot_copy(load(skin), ENEMY_ONE_SHOTS)
		var image: Image = frames.get_frame_texture(&"idle", 0).get_image()
		var bottom: int = maxi(image.get_used_rect().end.y, image.get_height() - FEET_MARGIN)
		_frames[skin] = frames
		_feet[skin] = Vector2(-image.get_width() / 2, -bottom)
	return _frames[skin]


## Idle, or the channel loop while an Area Boss holds its barrier up.
func _enemy_base_animation() -> StringName:
	var fight: BossFight = _session.combat.boss()
	if fight != null and fight.is_barrier_up() and _enemy.sprite_frames.has_animation(&"channel"):
		return &"channel"
	return &"idle"


## Area Bosses swing every few seconds: their attack timer jumps back up when they do.
func _watch_boss_swing() -> void:
	var fight: BossFight = _session.combat.boss()
	if fight == null:
		return
	if fight.attack_timer > _boss_timer + BOSS_SWING_JUMP_SEC:
		_enemy.play(&"attack")
		_play_hero(&"hit")
	_boss_timer = fight.attack_timer
	if _enemy.animation == &"idle" or _enemy.animation == &"channel":
		var base: StringName = _enemy_base_animation()
		if _enemy.animation != base:
			_enemy.play(base)


func _advance_walk(delta: float) -> void:
	if _walk_left <= 0.0:
		return
	_walk_left -= delta
	if _walk_left > 0.0:
		return
	_mid_parallax.autoscroll = Vector2.ZERO
	_ground_parallax.autoscroll = Vector2.ZERO
	if _hero.animation == &"walk":
		_hero.play(&"idle")


func _on_damage_dealt(damage: BigNumber, critical: bool, from_click: bool) -> void:
	if _enemy.animation != &"death":
		_enemy.play(&"hit")
	var centre: Vector2 = _enemy_centre()
	_hit_count += 1
	var spark: Vector2 = centre + HIT_OFFSETS[_hit_count % HIT_OFFSETS.size()]
	_play_effect(load(CRITICAL if critical else IMPACT), spark)
	var variation: StringName = &"DamageNormal"
	if critical:
		variation = &"DamageCritical"
	elif from_click:
		variation = &"DamageClick"
	var text: String = BigNumberFormatter.format(damage, BigNumberFormatter.Notation.SUFFIX, _style)
	_numbers.spawn(text, variation, _art_to_local(centre + Vector2(0, -20)))
	_play_hero(&"click" if from_click else &"attack")


func _on_enemy_killed(_zone: int, _index: int) -> void:
	var corpse: AnimatedSprite2D = AnimatedSprite2D.new()
	corpse.sprite_frames = _enemy.sprite_frames
	corpse.centered = false
	corpse.offset = _enemy.offset
	corpse.position = _enemy.position
	corpse.animation_finished.connect(_dissolve.bind(corpse))
	_effects.add_child(corpse)
	corpse.play(&"death")
	var centre: Vector2 = _enemy_centre()
	_play_effect(load(DEATH_EMBERS), centre)
	_drop(load(COIN), centre + Vector2(-6, 0), Vector2(-10, -18))
	_drop(load(XP_ORB), centre + Vector2(6, 0), Vector2(10, -22))
	_skin = ""
	_walk_left = WALK_SEC
	_mid_parallax.autoscroll = Vector2(MID_SCROLL_PX_SEC, 0)
	_ground_parallax.autoscroll = Vector2(GROUND_SCROLL_PX_SEC, 0)
	_hero.play(&"walk")


func _on_boss_defeated(_zone: int) -> void:
	_hero.play(&"victory")


func _on_defeated(_zone: int, _reason: WaveCombat.DefeatReason) -> void:
	_hero.play(&"death")
	_skin = ""


func _on_hero_finished() -> void:
	if _hero.animation == &"death":
		return
	_hero.play(&"walk" if _walk_left > 0.0 else &"idle")


func _on_enemy_finished() -> void:
	_enemy.play(_enemy_base_animation())


## Plays a one-shot animation on the Warrior unless a walk, death or victory holds the stage.
func _play_hero(animation: StringName) -> void:
	if _hero.animation in [&"walk", &"death", &"victory"] and _hero.is_playing():
		return
	_hero.play(animation)


## Dissolves a dead enemy with the ember-rim shader, then frees it.
func _dissolve(corpse: AnimatedSprite2D) -> void:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = DISSOLVE_SHADER
	material.set_shader_parameter(&"noise", load(DISSOLVE_NOISE))
	material.set_shader_parameter(&"progress", DISSOLVE_FROM)
	corpse.material = material
	var tween: Tween = corpse.create_tween()
	tween.tween_method(_set_progress.bind(material), DISSOLVE_FROM, DISSOLVE_TO, DISSOLVE_SEC)
	tween.tween_callback(corpse.queue_free)


static func _set_progress(progress: float, material: ShaderMaterial) -> void:
	material.set_shader_parameter(&"progress", progress)


## Plays the first animation of [param frames] once at [param at], then frees it.
func _play_effect(frames: SpriteFrames, at: Vector2) -> AnimatedSprite2D:
	var effect: AnimatedSprite2D = AnimatedSprite2D.new()
	var animation: StringName = frames.get_animation_names()[0]
	effect.sprite_frames = frames
	effect.position = at
	effect.animation_finished.connect(effect.queue_free)
	_effects.add_child(effect)
	effect.play(animation)
	if frames.get_animation_loop(animation):
		var length: float = (
			frames.get_frame_count(animation) / frames.get_animation_speed(animation)
		)
		get_tree().create_timer(length).timeout.connect(effect.queue_free)
	return effect


## A coin or XP orb that pops up from the body and fades.
func _drop(frames: SpriteFrames, at: Vector2, rise: Vector2) -> void:
	var drop: AnimatedSprite2D = AnimatedSprite2D.new()
	drop.sprite_frames = frames
	drop.position = at
	_effects.add_child(drop)
	drop.play(frames.get_animation_names()[0])
	var tween: Tween = drop.create_tween().set_parallel()
	tween.tween_property(drop, "position", at + rise, 0.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(drop, "modulate:a", 0.0, 0.3).set_delay(0.4)
	tween.chain().tween_callback(drop.queue_free)


## Middle of the enemy's body, in art pixels.
func _enemy_centre() -> Vector2:
	var feet: Vector2 = _feet.get(_skin, Vector2(-32, -60))
	return _enemy.position + Vector2(0, feet.y * 0.5)


## Converts a point on the stage (art pixels) to this control's local coordinates.
func _art_to_local(point: Vector2) -> Vector2:
	return _stage.position + point * _stage.scale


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
