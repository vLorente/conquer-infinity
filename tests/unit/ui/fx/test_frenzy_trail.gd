extends GdUnitTestSuite
## Tests for the Frenzy afterimage trail (src/ui/fx/frenzy_trail.gd).


func _make_trail() -> FrenzyTrail:
	var frames: SpriteFrames = SpriteFrames.new()
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	frames.add_frame(&"default", ImageTexture.create_from_image(image))
	var sprite: AnimatedSprite2D = auto_free(AnimatedSprite2D.new())
	sprite.sprite_frames = frames
	add_child(sprite)
	var trail: FrenzyTrail = auto_free(FrenzyTrail.new())
	trail.target = sprite
	add_child(trail)
	trail.set_process(false)
	return trail


func test_strength_starts_at_start_and_fades_to_zero() -> void:
	assert_float(FrenzyTrail.ghost_strength(0.0, 0.24)).is_equal_approx(0.7, 0.0001)
	assert_float(FrenzyTrail.ghost_strength(0.12, 0.24)).is_equal_approx(0.35, 0.0001)
	assert_float(FrenzyTrail.ghost_strength(0.3, 0.24)).is_equal(0.0)


func test_strength_is_zero_without_lifetime() -> void:
	assert_float(FrenzyTrail.ghost_strength(0.0, 0.0)).is_equal(0.0)


func test_inactive_trail_spawns_nothing() -> void:
	var trail: FrenzyTrail = _make_trail()
	trail.tick(1.0)
	assert_int(trail.ghost_count()).is_equal(0)


func test_active_trail_keeps_at_most_max_ghosts() -> void:
	var trail: FrenzyTrail = _make_trail()
	trail.lifetime = 10.0
	trail.active = true
	for i: int in 6:
		trail.tick(trail.interval)
	assert_int(trail.ghost_count()).is_equal(trail.max_ghosts)


func test_ghosts_fade_out_after_lifetime() -> void:
	var trail: FrenzyTrail = _make_trail()
	trail.active = true
	trail.tick(trail.interval)
	trail.active = false
	trail.tick(trail.lifetime)
	assert_int(trail.ghost_count()).is_equal(0)


func test_snapshot_without_target_does_nothing() -> void:
	var trail: FrenzyTrail = auto_free(FrenzyTrail.new())
	trail.snapshot()
	assert_int(trail.ghost_count()).is_equal(0)
