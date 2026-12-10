extends GdUnitTestSuite
## Tests for RageBar (src/ui/components/rage_bar.gd).

var _session: GameSession
var _bar: RageBar


func before_test() -> void:
	_session = SimFixtures.session()
	_bar = auto_free(RageBar.new())


func _progress() -> ProgressBar:
	return _bar.get_child(1)


func _label() -> Label:
	return _bar.get_child(0)


func test_shows_the_gathered_rage() -> void:
	_session.combat.attack_state().rage = 25.0
	_bar.refresh(_session)
	assert_float(_progress().value).is_equal_approx(0.25, 1e-9)
	assert_str(_label().text).contains("25")


func test_drains_during_frenzy() -> void:
	var attack: AttackState = _session.combat.attack_state()
	attack.gain_rage(100.0, 100.0, 4.0)
	attack.advance_frenzy(1.0)
	_bar.refresh(_session)
	assert_float(_progress().value).is_equal_approx(0.75, 1e-9)
	assert_str(_label().text).contains("3")


func test_lists_bleed_stacks() -> void:
	_session.combat.attack_state().add_bleed(BigNumber.one(), 4.0, 3)
	_bar.refresh(_session)
	assert_str(_label().text).contains("1")


func test_refresh_never_changes_the_session() -> void:
	var rage: float = _session.combat.attack_state().rage
	var snapshot: String = JSON.stringify(_session.snapshot())
	_bar.refresh(_session)
	assert_float(_session.combat.attack_state().rage).is_equal(rage)
	assert_str(JSON.stringify(_session.snapshot())).is_equal(snapshot)


func test_bar_lights_up_during_frenzy() -> void:
	_bar.refresh(_session)
	assert_str(String(_progress().theme_type_variation)).is_equal("BarRage")
	_session.combat.attack_state().gain_rage(100.0, 100.0, 4.0)
	_bar.refresh(_session)
	assert_str(String(_progress().theme_type_variation)).is_equal("BarRageFull")
