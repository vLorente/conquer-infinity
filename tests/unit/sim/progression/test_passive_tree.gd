extends GdUnitTestSuite
## Tests for PassiveTree (src/sim/progression/passive_tree.gd).

const BRUTE: StringName = &"warrior_brute_force"
const RHYTHM: StringName = &"warrior_battle_rhythm"
const HANDS: StringName = &"warrior_heavy_hands"
const MASTERY: StringName = &"warrior_might_mastery"

var _params: BalanceParams
var _tree: PassiveTree
var _state: RunState


func before_test() -> void:
	_params = SimFixtures.params()
	_tree = PassiveTree.new(_params, SimFixtures.nodes())
	_state = RunState.new()


func _rich() -> void:
	_state.xp = BigNumber.from_float(1e30)


func test_first_rank_costs_base() -> void:
	assert_float(_tree.next_rank_cost(_state).to_float()).is_equal_approx(
		_params.get_value(&"xp_cost_base"), 1e-9
	)


func test_cost_grows_exponentially_with_total_ranks() -> void:
	_state.total_ranks = 10
	var expected: float = (
		_params.get_value(&"xp_cost_base") * pow(_params.get_value(&"xp_cost_growth"), 10)
	)
	assert_float(_tree.next_rank_cost(_state).to_float()).is_equal_approx(expected, 1e-6)


func test_assign_spends_xp_and_levels_up() -> void:
	_state.xp = BigNumber.from_float(12.0)
	assert_bool(_tree.assign(_state, BRUTE)).is_true()
	assert_int(_state.rank_of(BRUTE)).is_equal(1)
	assert_int(_state.level()).is_equal(1)
	assert_float(_state.xp.to_float()).is_equal_approx(
		12.0 - _params.get_value(&"xp_cost_base"), 1e-9
	)


func test_assign_fails_without_xp() -> void:
	assert_bool(_tree.assign(_state, BRUTE)).is_false()
	assert_int(_state.total_ranks).is_equal(0)


func test_minor_node_caps_at_max_ranks() -> void:
	_rich()
	for _i: int in 10:
		assert_bool(_tree.assign(_state, BRUTE)).is_true()
	assert_bool(_tree.assign(_state, BRUTE)).is_false()
	assert_int(_state.rank_of(BRUTE)).is_equal(10)


func test_mastery_requires_full_prerequisites() -> void:
	_rich()
	assert_bool(_tree.is_unlocked(_state, MASTERY)).is_false()
	for _i: int in 10:
		_tree.assign(_state, BRUTE)
	assert_bool(_tree.is_unlocked(_state, MASTERY)).is_false()
	for _i: int in 10:
		_tree.assign(_state, RHYTHM)
	assert_bool(_tree.is_unlocked(_state, MASTERY)).is_false()
	for _i: int in 10:
		_tree.assign(_state, HANDS)
	assert_bool(_tree.is_unlocked(_state, MASTERY)).is_true()


func test_mastery_has_no_rank_limit() -> void:
	_rich()
	for node_id: StringName in [BRUTE, RHYTHM, HANDS]:
		for _i: int in 10:
			_tree.assign(_state, node_id)
	for _i: int in 50:
		assert_bool(_tree.assign(_state, MASTERY)).is_true()
	assert_int(_state.rank_of(MASTERY)).is_equal(50)


func test_unknown_node_is_rejected() -> void:
	_rich()
	assert_bool(_tree.assign(_state, &"nope")).is_false()


func test_stat_total_sums_ranks() -> void:
	_rich()
	for _i: int in 3:
		_tree.assign(_state, BRUTE)
	_tree.assign(_state, HANDS)
	assert_float(_tree.stat_total(_state, &"damage_pct")).is_equal_approx(0.12, 1e-9)
	assert_float(_tree.stat_total(_state, &"click_pct")).is_equal_approx(0.10, 1e-9)
	assert_float(_tree.stat_total(_state, &"attack_speed_pct")).is_equal(0.0)


func test_template_fills_nodes_in_order_then_mastery() -> void:
	_rich()
	var template: Array[StringName] = [BRUTE, RHYTHM, HANDS, MASTERY]
	_state.xp = BigNumber.from_float(1e6)
	var bought: int = _tree.assign_from_template(_state, template)
	assert_int(bought).is_greater(30)
	assert_int(_state.rank_of(BRUTE)).is_equal(10)
	assert_int(_state.rank_of(RHYTHM)).is_equal(10)
	assert_int(_state.rank_of(HANDS)).is_equal(10)
	assert_int(_state.rank_of(MASTERY)).is_equal(bought - 30)
	assert_bool(_state.xp.lt(_tree.next_rank_cost(_state))).is_true()


func test_template_stops_when_out_of_xp() -> void:
	var template: Array[StringName] = [BRUTE]
	assert_int(_tree.assign_from_template(_state, template)).is_equal(0)


func test_nodes_of_class_lists_warrior_nodes() -> void:
	assert_int(_tree.nodes_of_class(&"warrior").size()).is_equal(11)
	assert_int(_tree.nodes_of_class(&"ranger").size()).is_equal(0)


func test_notable_needs_points_in_its_branch_minors() -> void:
	_state.xp = BigNumber.from_float(1e12)
	var notable: StringName = &"warrior_seismic_impact"
	assert_bool(_tree.is_unlocked(_state, notable)).is_false()
	_state.ranks[&"warrior_butchers_eye"] = 3
	_state.ranks[BRUTE] = 10  # other branch: does not count
	assert_int(_tree.branch_points(_state, &"warrior", &"carnage")).is_equal(3)
	assert_bool(_tree.is_unlocked(_state, notable)).is_false()
	_state.ranks[&"warrior_open_wounds"] = 2
	assert_bool(_tree.is_unlocked(_state, notable)).is_true()
	assert_bool(_tree.assign(_state, notable)).is_true()
	assert_bool(_tree.can_assign(_state, notable)).is_false()


func test_keystone_needs_points_in_might() -> void:
	var keystone: StringName = &"warrior_resolute_technique"
	_state.ranks[&"warrior_butchers_eye"] = 10
	assert_bool(_tree.is_unlocked(_state, keystone)).is_false()
	_state.ranks[RHYTHM] = 5
	assert_bool(_tree.is_unlocked(_state, keystone)).is_true()


func test_notables_do_not_count_as_branch_points() -> void:
	_state.ranks[&"warrior_seismic_impact"] = 1
	assert_int(_tree.branch_points(_state, &"warrior", &"carnage")).is_equal(0)


func test_has_effect_reports_ranked_flags() -> void:
	assert_bool(_tree.has_effect(_state, &"resolute_technique")).is_false()
	_state.ranks[&"warrior_resolute_technique"] = 1
	assert_bool(_tree.has_effect(_state, &"resolute_technique")).is_true()
