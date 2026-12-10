class_name UniqueDef
extends RefCounted
## A Unique item (GDD Loot §5, slice list in §8.7): a base of its slot, four fixed
## affixes rolled at their best value for the item level and a special effect.
##
## The effect values live in the balance params (unique_* keys); the effect itself
## is resolved by [UniqueEffects] and the combat rules.

## Effects implemented by the simulation.
const EFFECTS: PackedStringArray = [
	"compulsive_hammer_edge",
	"titan_skullbreaker",
	"black_thorn_aegis",
	"blind_fury_helm",
	"ascetic_mantle",
	"dried_blood_claws",
	"frenzied_click_gauntlets",
	"relentless_charge_greaves",
	"executioner_talisman",
	"eternal_loop_seal",
]

## Description placeholders of each effect: {placeholder: [balance key, scale]}.
const DESCRIPTION_PARAMS: Dictionary = {
	"compulsive_hammer_edge":
	{
		"stack": ["unique_hammer_damage_per_stack", 100.0],
		"duration": ["unique_hammer_duration_sec", 1.0],
		"max": ["unique_hammer_max_stacks", 1.0],
	},
	"titan_skullbreaker": {"rate": ["unique_titan_attacks_per_sec", 1.0]},
	"black_thorn_aegis": {"share": ["unique_aegis_damage_share", 100.0]},
	"blind_fury_helm":
	{
		"rage": ["unique_fury_max_rage", 1.0],
		"interval": ["unique_fury_shockwave_interval_sec", 1.0],
		"damage": ["unique_fury_shockwave_damage", 100.0],
	},
	"ascetic_mantle": {"mult": ["unique_ascetic_damage_mult", 1.0]},
	"dried_blood_claws":
	{
		"stacks": ["unique_claws_bleed_stacks", 1.0],
		"damage": ["unique_claws_damage_vs_bleeding", 100.0],
	},
	"frenzied_click_gauntlets":
	{
		"clicks": ["unique_frenzied_clicks", 1.0],
		"window": ["unique_frenzied_window_sec", 1.0],
		"dps": ["unique_frenzied_dps_mult", 100.0],
	},
	"relentless_charge_greaves":
	{
		"speed": ["unique_charge_attack_speed", 100.0],
		"duration": ["unique_charge_duration_sec", 1.0],
	},
	"executioner_talisman":
	{
		"damage": ["unique_executioner_damage", 100.0],
		"life": ["unique_executioner_life_fraction", 100.0],
	},
	"eternal_loop_seal": {"refund": ["unique_loop_rage_refund", 100.0]},
}

var id: StringName
var item_type: StringName
var base_id: StringName
var effect_id: StringName
## Fixed affix ids: prefixes first, then suffixes.
var affix_ids: Array[StringName] = []


## Builds a definition from a [UniqueTable] row.
static func from_row(row: Dictionary) -> UniqueDef:
	var unique: UniqueDef = UniqueDef.new()
	unique.id = StringName(row["id"])
	unique.item_type = StringName(row["item_type"])
	unique.base_id = StringName(row["base_id"])
	unique.effect_id = StringName(row["effect_id"])
	for affix_id: String in row["affix_ids"]:
		unique.affix_ids.append(StringName(affix_id))
	return unique


## Translation key of the Unique name.
func name_key() -> String:
	return "ITEM_UNIQUE_%s_NAME" % String(id).to_upper()


## Translation key of the effect description.
func desc_key() -> String:
	return "ITEM_UNIQUE_%s_DESC" % String(id).to_upper()


## Values of the {placeholders} of the effect description, from [param params]:
## percentages already multiplied by 100.
func description_values(params: BalanceParams) -> Dictionary:
	var values: Dictionary = {}
	var placeholders: Dictionary = DESCRIPTION_PARAMS.get(String(effect_id), {})
	for placeholder: String in placeholders:
		var spec: Array = placeholders[placeholder]
		values[placeholder] = params.get_value(StringName(spec[0])) * float(spec[1])
	return values
