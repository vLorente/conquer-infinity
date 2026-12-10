extends GdUnitTestSuite
## Tests for StatusIcons (src/ui/components/status_icons.gd).

var _session: GameSession
var _icons: StatusIcons


func before_test() -> void:
	_session = SimFixtures.session()
	_icons = auto_free(StatusIcons.new())


func test_single_stack_needs_no_counter() -> void:
	assert_str(StatusIcons.stack_text(1)).is_empty()


func test_several_stacks_show_their_count() -> void:
	assert_str(StatusIcons.stack_text(4)).is_equal("4")


func test_nothing_shows_without_statuses() -> void:
	_icons.refresh(_session)
	var shown: Array[Node] = _icons.get_children().filter(_is_visible)
	assert_int(shown.size()).is_equal(0)


func test_bleed_shows_with_its_stacks() -> void:
	var attack: AttackState = _session.combat.attack_state()
	attack.add_bleed(BigNumber.one(), 5.0, 5)
	attack.add_bleed(BigNumber.one(), 5.0, 5)
	_icons.refresh(_session)
	var bleed: Control = _icons.get_child(0)
	assert_bool(bleed.visible).is_true()
	assert_str((bleed.get_child(1) as Label).text).is_equal("2")


func test_frenzy_shows_while_it_lasts() -> void:
	_session.combat.attack_state().gain_rage(100.0, 100.0, 4.0)
	_icons.refresh(_session)
	assert_bool((_icons.get_child(1) as Control).visible).is_true()


static func _is_visible(node: Node) -> bool:
	return (node as Control).visible
