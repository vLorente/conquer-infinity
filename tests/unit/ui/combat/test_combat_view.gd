extends GdUnitTestSuite
## Tests for the integer art scale of CombatView (src/ui/combat/combat_view.gd).


func test_reference_resolution_is_x4() -> void:
	assert_int(CombatView.integer_scale_for(1.0)).is_equal(4)


func test_tiny_float_error_still_counts_as_x4() -> void:
	assert_int(CombatView.integer_scale_for(0.99999)).is_equal(4)


func test_900p_window_rounds_down_to_x3() -> void:
	assert_int(CombatView.integer_scale_for(900.0 / 1080.0)).is_equal(3)


func test_4k_window_is_x8() -> void:
	assert_int(CombatView.integer_scale_for(2.0)).is_equal(8)


func test_never_below_x1() -> void:
	assert_int(CombatView.integer_scale_for(0.1)).is_equal(1)
