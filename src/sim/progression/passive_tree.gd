class_name PassiveTree
extends RefCounted
## Rules of the class passive tree (GDD Passive Tree §2–3).
##
## Every assigned rank costs XP following Coste_XP(n) = C0 · r^n, where n is the
## number of ranks already assigned in the run, and raises the character level by 1.

var _params: BalanceParams
var _nodes: Dictionary[StringName, PassiveNodeDef]


func _init(params: BalanceParams, nodes: Dictionary[StringName, PassiveNodeDef]) -> void:
	_params = params
	_nodes = nodes


## Nodes of [param class_id], in data order.
func nodes_of_class(class_id: StringName) -> Array[PassiveNodeDef]:
	var result: Array[PassiveNodeDef] = []
	for node: PassiveNodeDef in _nodes.values():
		if node.class_id == class_id:
			result.append(node)
	return result


## Node definition by id, or null.
func node(node_id: StringName) -> PassiveNodeDef:
	return _nodes.get(node_id)


## XP cost of the next rank given the ranks already assigned in [param state].
func next_rank_cost(state: RunState) -> BigNumber:
	var growth: BigNumber = BigNumber.from_float(_params.get_value(&"xp_cost_growth"))
	return growth.pow_float(state.total_ranks).mul_scalar(_params.get_value(&"xp_cost_base"))


## Ranks assigned in the minor nodes of [param class_id]'s [param branch].
func branch_points(state: RunState, class_id: StringName, branch: StringName) -> int:
	var total: int = 0
	for node_id: StringName in state.ranks:
		var ranked: PassiveNodeDef = node(node_id)
		if (
			ranked != null
			and ranked.is_minor()
			and ranked.class_id == class_id
			and ranked.branch == branch
		):
			total += state.ranks[node_id]
	return total


## True when every prerequisite of [param node_id] is at max rank and its branch has
## the ranks it needs.
func is_unlocked(state: RunState, node_id: StringName) -> bool:
	var target: PassiveNodeDef = node(node_id)
	if target == null:
		return false
	if branch_points(state, target.class_id, target.branch) < target.branch_points:
		return false
	for required_id: StringName in target.requires:
		var required: PassiveNodeDef = node(required_id)
		if required == null or required.is_unlimited():
			return false
		if state.rank_of(required_id) < required.max_ranks:
			return false
	return true


## True when [param node_id] is not at its rank limit.
func has_room(state: RunState, node_id: StringName) -> bool:
	var target: PassiveNodeDef = node(node_id)
	return target != null and (target.is_unlimited() or state.rank_of(node_id) < target.max_ranks)


## True when a rank of [param node_id] can be bought right now.
func can_assign(state: RunState, node_id: StringName) -> bool:
	return (
		is_unlocked(state, node_id)
		and has_room(state, node_id)
		and state.xp.gte(next_rank_cost(state))
	)


## Buys one rank of [param node_id]. Returns false when not allowed.
func assign(state: RunState, node_id: StringName) -> bool:
	if not can_assign(state, node_id):
		return false
	state.xp.sub_in_place(next_rank_cost(state))
	state.ranks[node_id] = state.rank_of(node_id) + 1
	state.total_ranks += 1
	return true


## Buys ranks following [param template] (ordered node ids): each purchase goes to the
## first node of the template that is unlocked and not full. Returns ranks bought.
func assign_from_template(state: RunState, template: Array[StringName]) -> int:
	var bought: int = 0
	while true:
		var target: StringName = &""
		for node_id: StringName in template:
			if is_unlocked(state, node_id) and has_room(state, node_id):
				target = node_id
				break
		if target == &"" or not assign(state, target):
			return bought
		bought += 1
	return bought


## True when a node with effect [param stat] has at least one rank.
func has_effect(state: RunState, stat: StringName) -> bool:
	return stat_total(state, stat) > 0.0


## Sum of the bonuses of [param stat] from every ranked node.
func stat_total(state: RunState, stat: StringName) -> float:
	var total: float = 0.0
	for node_id: StringName in state.ranks:
		var ranked: PassiveNodeDef = node(node_id)
		if ranked != null and ranked.stat == stat:
			total += ranked.value_per_rank * state.ranks[node_id]
	return total
