class_name BossBars
extends VBoxContainer
## Area Boss bars (docs/art/m3 §5): the DPS check timer and, while the barrier is up, the
## 20-segment barrier bar, whose lit segments go out one per click.
##
## Built in code so the screen only needs one node; it reads the session and never
## changes game state.

const BAR_HEIGHT: float = 33.0
## The barrier fill strip sits at this offset inside its frame (both imported at x3).
const FILL_OFFSET: Vector2 = Vector2(9, 9)
## Width of one fill segment, separator included.
const SEGMENT_PX: float = 15.0
const FRAME: Texture2D = preload("res://assets/ui/barra_barrera_marco.aseprite")
const FILL_CHANNEL: Texture2D = preload("res://assets/ui/barra_barrera_relleno.aseprite")
const FILL_RUNIC: Texture2D = preload("res://assets/ui/barra_barrera_runica_relleno.aseprite")
const FILL_CRYSTALS: Texture2D = preload("res://assets/ui/barra_barrera_cristales_relleno.aseprite")

var _timer: ProgressBar
var _barrier: Control
var _fill_clip: Control
var _fill: TextureRect


func _init() -> void:
	_timer = ProgressBar.new()
	_timer.theme_type_variation = &"BarBossTimer"
	_timer.show_percentage = false
	_timer.max_value = 1.0
	_timer.step = 0.0
	_timer.custom_minimum_size = Vector2(0, BAR_HEIGHT)
	add_child(_timer)
	_barrier = Control.new()
	_barrier.custom_minimum_size = FRAME.get_size()
	_barrier.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var frame: TextureRect = TextureRect.new()
	frame.texture = FRAME
	_barrier.add_child(frame)
	_fill_clip = Control.new()
	_fill_clip.clip_contents = true
	_fill_clip.position = FILL_OFFSET
	_barrier.add_child(_fill_clip)
	_fill = TextureRect.new()
	_fill_clip.add_child(_fill)
	add_child(_barrier)
	visible = false


## Number of barrier segments still lit after [param clicks] of [param total].
static func lit_segments(clicks: int, total: int) -> int:
	return clampi(total - clicks, 0, total)


## Fill strip of the barrier bar for a barrier kind from [method EnemyRoster.barrier_kind].
static func fill_for(kind: String) -> Texture2D:
	match kind:
		"runica":
			return FILL_RUNIC
		"cristales":
			return FILL_CRYSTALS
	return FILL_CHANNEL


## Updates the bars from [param session]; hidden outside Area Boss fights.
func refresh(session: GameSession) -> void:
	var fight: BossFight = session.combat.boss()
	visible = fight != null
	if fight == null:
		return
	var limit: float = DataRegistry.balance.get_value(&"area_boss_timer_sec")
	_timer.value = 0.0 if limit <= 0.0 else clampf(fight.time_left / limit, 0.0, 1.0)
	_barrier.visible = fight.is_barrier_up()
	if not _barrier.visible:
		return
	_fill.texture = fill_for(EnemyRoster.barrier_kind(session.run.zone))
	var total: int = DataRegistry.balance.get_int(&"boss_phase_clicks")
	var lit: int = lit_segments(fight.phase_clicks, total)
	_fill_clip.size = Vector2(lit * SEGMENT_PX, _fill.texture.get_height())
