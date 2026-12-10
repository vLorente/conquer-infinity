class_name AffixDef
extends RefCounted
## One Tier of an offensive affix (GDD Loot §4, Crafting §3.2).
##
## Values are fractions: added_damage adds a share of the weapon curve at the item
## level as flat damage; max_rage is a flat amount of Rage; crit_chance is in
## absolute points (0.01 = +1 point); the other stats are percentages (0.05 = +5 %).

const KINDS: PackedStringArray = ["prefix", "suffix"]
const STATS: PackedStringArray = [
	"added_damage",
	"damage_pct",
	"attack_speed_pct",
	"click_pct",
	"click_dps_pct",
	"max_rage",
	"bleed_damage_pct",
	"crit_chance",
	"crit_multiplier",
]
## Stats shown as flat amounts instead of percentages.
const FLAT_STATS: PackedStringArray = ["max_rage"]

var id: StringName
var kind: StringName
var stat: StringName
## Tier number: 10 is the lowest, 1 the highest.
var tier: int = 10
## Minimum item level that allows this Tier.
var min_ilvl: int = 1
var min_value: float = 0.0
var max_value: float = 0.0


## Builds a definition from an [AffixTable] row.
static func from_row(row: Dictionary) -> AffixDef:
	var affix: AffixDef = AffixDef.new()
	affix.id = StringName(row["id"])
	affix.kind = StringName(row["kind"])
	affix.stat = StringName(row["stat"])
	affix.tier = int(row["tier"])
	affix.min_ilvl = int(row["min_ilvl"])
	affix.min_value = float(row["min_value"])
	affix.max_value = float(row["max_value"])
	return affix


## Translation key of the affix text (uses the {value} placeholder).
func text_key() -> String:
	return "AFFIX_%s" % String(id).to_upper()
