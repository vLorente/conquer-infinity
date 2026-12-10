extends GdUnitTestSuite
## Tests for the integer art scale of CombatView (src/ui/combat/combat_view.gd).

const NO_ART: String = "no Aseprite on this machine to import the art"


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


## True when the Aseprite art could not be imported (CI runners have no Aseprite): the
## staging tests then have nothing to stage and are skipped.
static func art_missing() -> bool:
	var config: ConfigFile = ConfigFile.new()
	if config.load("res://assets/characters/warrior.aseprite.import") != OK:
		return true
	var imported: String = config.get_value("remap", "path", "")
	return imported.is_empty() or not FileAccess.file_exists(imported)


func _staged_view(session: GameSession) -> CombatView:
	var view: CombatView = auto_free(
		(load("res://src/ui/combat/combat_view.tscn") as PackedScene).instantiate()
	)
	add_child(view)
	view.bind(session)
	return view


func _enemy_of(view: CombatView) -> AnimatedSprite2D:
	return view.get_node("Stage/Viewport").get_child(-2) as AnimatedSprite2D


# gdlint: ignore=unused-argument
func test_stages_the_wave_enemy(do_skip := art_missing(), skip_reason := NO_ART) -> void:
	var session: GameSession = SimFixtures.session()
	var view: CombatView = _staged_view(session)
	await await_idle_frame()
	var enemy: AnimatedSprite2D = _enemy_of(view)
	assert_object(enemy.sprite_frames).is_not_null()
	assert_str(String(enemy.animation)).is_equal("idle")


# gdlint: ignore=unused-argument
func test_kill_leaves_a_body(do_skip := art_missing(), skip_reason := NO_ART) -> void:
	var session: GameSession = SimFixtures.session()
	var view: CombatView = _staged_view(session)
	await await_idle_frame()
	session.combat.damage_dealt.emit(BigNumber.one(), true, false)
	session.combat.enemy_killed.emit(1, 0)
	session.run.kills_in_zone += 1
	await await_idle_frame()
	var effects: Node2D = view.get_node("Stage/Viewport").get_child(-1)
	var dying: Array[Node] = effects.get_children().filter(
		func(node: Node) -> bool: return node is AnimatedSprite2D and node.animation == &"death"
	)
	assert_int(dying.size()).is_equal(1)
	assert_str(String(_enemy_of(view).animation)).is_equal("idle")


# gdlint: ignore=unused-argument
func test_zone_101_is_biome_two(do_skip := art_missing(), skip_reason := NO_ART) -> void:
	var session: GameSession = SimFixtures.session()
	session.run.zone = 101
	var view: CombatView = _staged_view(session)
	await await_idle_frame()
	var far: Sprite2D = view.get_node("Stage/Viewport/Far")
	assert_str(far.texture.resource_path).contains("bioma_2")
