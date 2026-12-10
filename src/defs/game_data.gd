class_name GameData
extends RefCounted
## Bundle of the read-only game data a [GameSession] needs (built from DataRegistry
## in the game and from the generated resources in tests).

var params: BalanceParams
var passive_nodes: Dictionary[StringName, PassiveNodeDef] = {}
var item_bases: Dictionary[StringName, ItemBaseDef] = {}
var affixes: Array[AffixDef] = []
var uniques: Dictionary[StringName, UniqueDef] = {}


## Bundles the given data (all read-only).
func _init(
	p_params: BalanceParams,
	p_passive_nodes: Dictionary[StringName, PassiveNodeDef],
	p_item_bases: Dictionary[StringName, ItemBaseDef],
	p_affixes: Array[AffixDef],
	p_uniques: Dictionary[StringName, UniqueDef] = {}
) -> void:
	params = p_params
	passive_nodes = p_passive_nodes
	item_bases = p_item_bases
	affixes = p_affixes
	uniques = p_uniques
