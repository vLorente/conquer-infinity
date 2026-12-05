class_name ItemBaseDef
extends RefCounted
## An item base: what an item is before rarity and affixes (GDD Loot §3).
##
## Defensive stats exist only as base stats and scale with the item level through
## the defense curve; [member armor_share] and [member life_share] are the share of
## the full defensive set that this piece provides.

## Item types that can be generated, in display order.
const ITEM_TYPES: PackedStringArray = [
	"weapon", "offhand", "helmet", "chest", "gloves", "boots", "amulet", "ring"
]

var id: StringName
var item_type: StringName
## Weapon damage multiplier over the weapon curve (0 for non-weapons).
var damage_mult: float = 0.0
var armor_share: float = 0.0
var life_share: float = 0.0
var block_chance: float = 0.0


## Builds a definition from an [ItemBaseTable] row.
static func from_row(row: Dictionary) -> ItemBaseDef:
	var base: ItemBaseDef = ItemBaseDef.new()
	base.id = StringName(row["id"])
	base.item_type = StringName(row["item_type"])
	base.damage_mult = float(row["damage_mult"])
	base.armor_share = float(row["armor_share"])
	base.life_share = float(row["life_share"])
	base.block_chance = float(row["block_chance"])
	return base


## Translation key of the base name.
func name_key() -> String:
	return "ITEM_BASE_%s" % String(id).to_upper()
