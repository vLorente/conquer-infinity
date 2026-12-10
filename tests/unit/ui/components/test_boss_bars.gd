extends GdUnitTestSuite
## Tests for BossBars (src/ui/components/boss_bars.gd).


func test_every_segment_is_lit_before_the_first_click() -> void:
	assert_int(BossBars.lit_segments(0, 20)).is_equal(20)


func test_each_click_puts_out_one_segment() -> void:
	assert_int(BossBars.lit_segments(7, 20)).is_equal(13)


func test_segments_never_go_below_zero() -> void:
	assert_int(BossBars.lit_segments(25, 20)).is_equal(0)


func test_each_barrier_kind_has_its_own_fill() -> void:
	assert_str(BossBars.fill_for("canalizacion").resource_path).contains("barra_barrera_relleno")
	assert_str(BossBars.fill_for("runica").resource_path).contains("runica")
	assert_str(BossBars.fill_for("cristales").resource_path).contains("cristales")


func test_hidden_outside_boss_fights() -> void:
	var bars: BossBars = auto_free(BossBars.new())
	bars.refresh(SimFixtures.session())
	assert_bool(bars.visible).is_false()
