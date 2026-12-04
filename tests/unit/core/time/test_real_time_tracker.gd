extends GdUnitTestSuite
## Tests for RealTimeTracker (src/core/time/real_time_tracker.gd).


func test_first_advance_starts_and_returns_zero() -> void:
	var tracker: RealTimeTracker = RealTimeTracker.new()
	assert_bool(tracker.is_started()).is_false()
	assert_float(tracker.advance(1000.0)).is_equal(0.0)
	assert_bool(tracker.is_started()).is_true()


func test_advance_returns_elapsed_seconds() -> void:
	var tracker: RealTimeTracker = RealTimeTracker.new()
	tracker.start(1000.0)
	assert_float(tracker.advance(1000.5)).is_equal_approx(0.5, 1e-9)
	assert_float(tracker.advance(1001.0)).is_equal_approx(0.5, 1e-9)


func test_clock_rollback_returns_zero() -> void:
	var tracker: RealTimeTracker = RealTimeTracker.new()
	tracker.start(5000.0)
	assert_float(tracker.advance(4000.0)).is_equal(0.0)
	# Tracking continues from the new (earlier) time.
	assert_float(tracker.advance(4001.0)).is_equal_approx(1.0, 1e-9)


func test_jump_detection_uses_threshold() -> void:
	var tracker: RealTimeTracker = RealTimeTracker.new(2.0)
	assert_bool(tracker.is_jump(0.016)).is_false()
	assert_bool(tracker.is_jump(2.0)).is_false()
	assert_bool(tracker.is_jump(3600.0)).is_true()
