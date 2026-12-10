extends GdUnitTestSuite
## Tests for SegmentBar (src/ui/components/segment_bar.gd).

const FRAME: Texture2D = preload("res://assets/ui/barra_zona_marco.aseprite")
const FILL: Texture2D = preload("res://assets/ui/barra_zona_relleno.aseprite")


func test_one_segment_per_enemy_of_ten() -> void:
	assert_int(SegmentBar.lit_for(3, 10, 10)).is_equal(3)


func test_other_totals_scale_to_the_segments() -> void:
	assert_int(SegmentBar.lit_for(5, 20, 10)).is_equal(2)


func test_lit_segments_stay_in_range() -> void:
	assert_int(SegmentBar.lit_for(15, 10, 10)).is_equal(10)
	assert_int(SegmentBar.lit_for(1, 0, 10)).is_equal(0)


func test_lighting_segments_widens_the_fill() -> void:
	var bar: SegmentBar = auto_free(SegmentBar.new(FRAME, FILL, 27.0))
	bar.set_lit(4)
	assert_float(bar.lit_width()).is_equal(108.0)
	assert_vector(bar.custom_minimum_size).is_equal(FRAME.get_size())
