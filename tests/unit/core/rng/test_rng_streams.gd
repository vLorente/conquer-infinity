extends GdUnitTestSuite
## Tests for RngStreams (src/core/rng/rng_streams.gd).


func _draw(rng: RandomNumberGenerator, count: int) -> Array[int]:
	var values: Array[int] = []
	for i: int in count:
		values.append(rng.randi())
	return values


func test_same_master_seed_gives_same_sequences() -> void:
	var a: RngStreams = RngStreams.new(12345)
	var b: RngStreams = RngStreams.new(12345)
	for stream_name: StringName in RngStreams.STREAM_NAMES:
		assert_array(_draw(a.stream(stream_name), 5)).is_equal(_draw(b.stream(stream_name), 5))


func test_different_master_seeds_differ() -> void:
	var a: RngStreams = RngStreams.new(1)
	var b: RngStreams = RngStreams.new(2)
	assert_array(_draw(a.stream(RngStreams.LOOT), 5)).is_not_equal(
		_draw(b.stream(RngStreams.LOOT), 5)
	)


func test_streams_are_independent() -> void:
	var reference: RngStreams = RngStreams.new(99)
	var noisy: RngStreams = RngStreams.new(99)
	# Consuming combat numbers must not change the forge sequence.
	_draw(noisy.stream(RngStreams.COMBAT), 1000)
	assert_array(_draw(noisy.stream(RngStreams.FORGE), 5)).is_equal(
		_draw(reference.stream(RngStreams.FORGE), 5)
	)


func test_stream_seeds_are_distinct() -> void:
	var streams: RngStreams = RngStreams.new(7)
	var seeds: Dictionary = {}
	for stream_name: StringName in RngStreams.STREAM_NAMES:
		seeds[streams.stream(stream_name).seed] = true
	assert_int(seeds.size()).is_equal(RngStreams.STREAM_NAMES.size())


func test_save_and_restore_continues_sequence_through_json() -> void:
	var original: RngStreams = RngStreams.new(-987654321987)
	_draw(original.stream(RngStreams.GAMBLING), 17)
	var json_text: String = JSON.stringify(original.to_dict())
	var restored: RngStreams = RngStreams.from_dict(JSON.parse_string(json_text) as Dictionary)
	assert_int(restored.master_seed).is_equal(-987654321987)
	assert_array(_draw(restored.stream(RngStreams.GAMBLING), 10)).is_equal(
		_draw(original.stream(RngStreams.GAMBLING), 10)
	)


func test_unknown_stream_logs_error() -> void:
	var streams: RngStreams = RngStreams.new(1)
	(
		assert_error(func() -> void: streams.stream(&"weather"))
		. is_push_error("RngStreams: unknown stream 'weather'")
	)


func test_create_random_produces_working_streams() -> void:
	var streams: RngStreams = RngStreams.create_random()
	assert_object(streams.stream(RngStreams.OFFLINE)).is_not_null()


func test_extreme_seeds_and_states_survive_json() -> void:
	var streams: RngStreams = RngStreams.new(9_007_199_254_740_993)  # 2^53 + 1
	streams.stream(RngStreams.LOOT).state = 9223372036854775807
	streams.stream(RngStreams.FORGE).state = -9223372036854775807 - 1
	var text: String = JSON.stringify(streams.to_dict())
	var restored: RngStreams = RngStreams.from_dict(JSON.parse_string(text) as Dictionary)
	assert_int(restored.master_seed).is_equal(9_007_199_254_740_993)
	assert_int(restored.stream(RngStreams.LOOT).state).is_equal(9223372036854775807)
	assert_int(restored.stream(RngStreams.FORGE).state).is_equal(-9223372036854775807 - 1)


func test_partial_entry_keeps_derived_seed() -> void:
	var reference: RngStreams = RngStreams.new(55)
	var data: Dictionary = {"master_seed": "55", "streams": {"loot": {"state": "123"}}}
	var restored: RngStreams = RngStreams.from_dict(data)
	assert_int(restored.stream(RngStreams.LOOT).seed).is_equal(
		reference.stream(RngStreams.LOOT).seed
	)
	assert_int(restored.stream(RngStreams.LOOT).state).is_equal(123)


func test_malformed_streams_fall_back_to_derived_seeds() -> void:
	var reference: RngStreams = RngStreams.new(8)
	var restored: RngStreams = RngStreams.from_dict({"master_seed": "8", "streams": "oops"})
	assert_array(_draw(restored.stream(RngStreams.COMBAT), 3)).is_equal(
		_draw(reference.stream(RngStreams.COMBAT), 3)
	)
