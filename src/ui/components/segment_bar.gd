class_name SegmentBar
extends Control
## Segmented bar: a frame with a fill strip whose segments light up one by one, used for
## zone progress (10 enemies) and the Area Boss barrier (20 clicks). Frames and fills are
## imported at x3; the fill sits at [constant FILL_OFFSET] inside the frame.

const FILL_OFFSET: Vector2 = Vector2(9, 9)

var _segment_px: float
var _clip: Control = Control.new()
var _fill: TextureRect = TextureRect.new()


## A bar drawn with [param frame] whose fill segments are [param segment_px] wide.
func _init(frame: Texture2D, fill: Texture2D, segment_px: float) -> void:
	_segment_px = segment_px
	custom_minimum_size = frame.get_size()
	var frame_rect: TextureRect = TextureRect.new()
	frame_rect.texture = frame
	add_child(frame_rect)
	_clip.clip_contents = true
	_clip.position = FILL_OFFSET
	add_child(_clip)
	_clip.add_child(_fill)
	set_fill(fill)


## Number of segments a fill of [param count] out of [param total] lights, rounded down.
static func lit_for(count: int, total: int, segments: int) -> int:
	if total <= 0:
		return 0
	return clampi(count * segments / total, 0, segments)


## Swaps the fill strip (for example, per barrier kind).
func set_fill(fill: Texture2D) -> void:
	_fill.texture = fill
	_clip.size.y = fill.get_height()


## Lights the first [param segments] segments.
func set_lit(segments: int) -> void:
	_clip.size.x = segments * _segment_px


## Width of the lit part, in pixels.
func lit_width() -> float:
	return _clip.size.x
