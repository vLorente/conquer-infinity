class_name NodeIcon
extends Control
## Passive tree node icon (docs/art/m2 §5): the node's 32 px icon inside the frame of its kind
## (minor, notable, keystone or mastery), both imported at x3.
##
## Nodes of the reduced Warrior tree that have no icon of their own yet borrow the closest
## one (PROVISIONAL below); the missing icons are tracked in #42.

const ICON_DIR: String = "res://assets/icons/nodos/nodo_%s.aseprite"
const FRAME_DIR: String = "res://assets/icons/marcos/marco_%s.aseprite"
## Node id -> icon name. Ids from data/source/passive_nodes.csv.
const ICONS: Dictionary = {
	&"warrior_brute_force": "dano_fisico",
	&"warrior_battle_rhythm": "velocidad_ataque",
	&"warrior_heavy_hands": "dps_clic",
	&"warrior_resolute_technique": "tecnica_resuelta",
	&"warrior_seismic_impact": "impacto_sismico",
	# PROVISIONAL: no icon drawn for these nodes yet.
	&"warrior_might_mastery": "fuerza",
	&"warrior_butchers_eye": "precision",
	&"warrior_brutal_strike": "embestida",
	&"warrior_open_wounds": "robo_de_vida",
	&"warrior_battle_thirst": "regeneracion",
	&"warrior_carnage_mastery": "armadura",
}
## Node kind -> frame name.
const FRAMES: Dictionary = {
	&"minor": "menor",
	&"notable": "notable",
	&"keystone": "keystone",
	&"mastery": "maestria",
}


## Icon for [param node]: its frame, with its icon centred inside when it has one.
func _init(node: PassiveNodeDef) -> void:
	var frame: Texture2D = load(frame_path(node.kind))
	custom_minimum_size = frame.get_size()
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var frame_rect: TextureRect = TextureRect.new()
	frame_rect.texture = frame
	add_child(frame_rect)
	var path: String = icon_path(node.id)
	if path.is_empty():
		return
	var icon: TextureRect = TextureRect.new()
	icon.texture = load(path)
	icon.position = ((frame.get_size() - icon.texture.get_size()) * 0.5).floor()
	add_child(icon)


## Icon file of node [param node_id]; empty when it has none.
static func icon_path(node_id: StringName) -> String:
	return ICON_DIR % ICONS[node_id] if ICONS.has(node_id) else ""


## Frame file for a node of [param kind]; minor nodes are the fallback.
static func frame_path(kind: StringName) -> String:
	return FRAME_DIR % FRAMES.get(kind, "menor")
