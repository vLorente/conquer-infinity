class_name PassiveNodeDef
extends RefCounted
## One node of a class passive tree (GDD Passive Tree §3).
##
## Built at load time from a row of [PassiveNodeTable]; immutable game data.

## Rank count used by Mastery nodes (no limit).
const UNLIMITED_RANKS: int = -1
const KINDS: PackedStringArray = ["minor", "notable", "keystone", "mastery"]
## Stats a node can modify in the current build of the game.
const STATS: PackedStringArray = ["damage_pct", "attack_speed_pct", "click_pct"]

var id: StringName
var class_id: StringName
var branch: StringName
var kind: StringName
## Maximum ranks, or [constant UNLIMITED_RANKS].
var max_ranks: int = 1
var stat: StringName
## Additive bonus per rank (0.04 = +4 %).
var value_per_rank: float = 0.0
## Nodes that must be at max rank before this node can be ranked.
var requires: Array[StringName] = []


## Builds a definition from a [PassiveNodeTable] row.
static func from_row(row: Dictionary) -> PassiveNodeDef:
	var node: PassiveNodeDef = PassiveNodeDef.new()
	node.id = StringName(row["id"])
	node.class_id = StringName(row["class_id"])
	node.branch = StringName(row["branch"])
	node.kind = StringName(row["kind"])
	node.max_ranks = int(row["max_ranks"])
	node.stat = StringName(row["stat"])
	node.value_per_rank = float(row["value_per_rank"])
	for required: String in row.get("requires", []):
		node.requires.append(StringName(required))
	return node


## True when the node has no rank limit.
func is_unlimited() -> bool:
	return max_ranks == UNLIMITED_RANKS


## Translation key of the node name.
func name_key() -> String:
	return "NODE_%s_NAME" % String(id).to_upper()


## Translation key of the node description (uses the {value} placeholder).
func description_key() -> String:
	return "NODE_%s_DESC" % String(id).to_upper()
