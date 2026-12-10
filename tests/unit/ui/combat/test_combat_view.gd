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


func _staged_view(session: GameSession) -> CombatView:
	var view: CombatView = auto_free(
		(load("res://src/ui/combat/combat_view.tscn") as PackedScene).instantiate()
	)
	add_child(view)
	view.bind(session)
	return view


func _enemy_of(view: CombatView) -> AnimatedSprite2D:
	return view.get_node("Stage/Viewport").get_child(-2) as AnimatedSprite2D


func test_stages_the_wave_enemy() -> void:
	var session: GameSession = SimFixtures.session()
	var view: CombatView = _staged_view(session)
	await await_idle_frame()
	var enemy: AnimatedSprite2D = _enemy_of(view)
	assert_object(enemy.sprite_frames).is_not_null()
	assert_str(String(enemy.animation)).is_equal("idle")


func test_kill_leaves_a_body() -> void:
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


func test_zone_101_is_biome_two() -> void:
	var session: GameSession = SimFixtures.session()
	session.run.zone = 101
	var view: CombatView = _staged_view(session)
	await await_idle_frame()
	var far: Sprite2D = view.get_node("Stage/Viewport/Far")
	assert_str(far.texture.resource_path).contains("bioma_2")


func test_rage_embers_follow_the_bar() -> void:
	assert_int(CombatView.ember_level(0.1)).is_equal(0)
	assert_int(CombatView.ember_level(0.25)).is_equal(1)
	assert_int(CombatView.ember_level(0.6)).is_equal(2)
	assert_int(CombatView.ember_level(1.0)).is_equal(3)


func test_one_drip_per_bleed_stack() -> void:
	var session: GameSession = SimFixtures.session()
	var view: CombatView = _staged_view(session)
	var attack: AttackState = session.combat.attack_state()
	for i: int in 3:
		attack.add_bleed(BigNumber.one(), 5.0, 5)
	await await_idle_frame()
	var effects: Node2D = view.get_node("Stage/Viewport").get_child(-1)
	var drips: Array[Node] = effects.get_children().filter(_is_drip)
	assert_int(drips.size()).is_equal(3)


func test_frenzy_lights_the_aura() -> void:
	var session: GameSession = SimFixtures.session()
	var view: CombatView = _staged_view(session)
	session.combat.attack_state().gain_rage(100.0, 100.0, 4.0)
	await await_idle_frame()
	var trails: Array[Node] = view.get_node("Stage/Viewport").get_children().filter(_is_trail)
	assert_bool((trails[0] as FrenzyTrail).active).is_true()


static func _is_drip(node: Node) -> bool:
	return node is AnimatedSprite2D and node.sprite_frames == CombatView.BLEED_DRIP


static func _is_trail(node: Node) -> bool:
	return node is FrenzyTrail


func test_kept_drop_raises_a_beam_of_its_rarity() -> void:
	var session: GameSession = SimFixtures.session()
	var view: CombatView = _staged_view(session)
	await await_idle_frame()
	var item: Item = Item.new()
	item.rarity = Item.Rarity.RARE
	session.loot.item_received.emit(item, true)
	session.loot.item_received.emit(item, false)
	var beams: Array[Node] = _effects_of(view).get_children().filter(_is_beam)
	assert_int(beams.size()).is_equal(1)
	assert_str((beams[0] as AnimatedSprite2D).sprite_frames.resource_path).contains("haz_raro")


func test_first_boss_victory_opens_a_chest() -> void:
	var session: GameSession = SimFixtures.session()
	var view: CombatView = _staged_view(session)
	await await_idle_frame()
	session.run.boss_chests_claimed.append(50)
	await await_idle_frame()
	var chests: Array[Node] = _effects_of(view).get_children().filter(_is_chest)
	assert_int(chests.size()).is_equal(1)


func _effects_of(view: CombatView) -> Node2D:
	return view.get_node("Stage/Viewport").get_child(-1)


static func _is_beam(node: Node) -> bool:
	return (
		node is AnimatedSprite2D
		and (node as AnimatedSprite2D).sprite_frames.resource_path.contains("haz_")
	)


static func _is_chest(node: Node) -> bool:
	return node is Sprite2D and (node as Sprite2D).texture == CombatView.CHEST_CLOSED
