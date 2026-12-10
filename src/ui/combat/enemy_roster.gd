class_name EnemyRoster
extends RefCounted
## Which sprite stands in for the current enemy, and which biome and barrier frame it.
##
## The simulation only knows encounter types (standard, miniboss, Area Boss); the art gives
## each of them a face (docs/art/m2 §2, m3 §1–2). This is presentation only: the choice
## never touches game state or the seeded RNG streams, so a standard enemy is picked from the
## biome's pool by its zone and position in the wave.

## First zone of the second biome; zones past 200 start over at Biome I.
const BIOME_II_FIRST_ZONE: int = 101
const ZONES_PER_BIOME: int = 100
## Minibosses close every tenth zone; each design appears twice per biome, the second time
## as its palette variant.
const MINIBOSS_EVERY_ZONES: int = 10
const MINIBOSS_DESIGNS: int = 4
const AREA_BOSS_EVERY_ZONES: int = 50

const STANDARD: Array[Array] = [
	["legionario_caido", "necrofago", "lobo_ceniciento", "cuervo_de_batalla"],
	["ahogado", "acechador_del_cieno", "portador_de_esporas", "moscardon_del_pantano"],
]
const MINIBOSSES: Array[Array] = [
	[
		"centurion_hueco",
		"matriarca_de_la_manada",
		"abominacion_de_carrona",
		"portaestandarte_maldito"
	],
	["barquero_ahogado", "coloso_del_cieno", "reina_de_la_colmena", "druida_podrido"],
]
## Area Bosses in order of their zones (50, 100, 150, 200) and the barrier each raises.
const BOSSES: PackedStringArray = [
	"senor_de_la_carrona", "mariscal_hueco", "madre_del_cieno", "rey_ahogado"
]
const BARRIERS: PackedStringArray = ["canalizacion", "runica", "cristales", "canalizacion"]

const ENEMY_PATH: String = "res://assets/enemies/bioma_%d/%s.aseprite"
const BOSS_PATH: String = "res://assets/bosses/%s.aseprite"
const BACKGROUND_PATH: String = "res://assets/backgrounds/bioma_%d/%s.aseprite"


## Biome of [param zone]: 1 or 2.
static func biome(zone: int) -> int:
	return 1 + (posmod(zone - 1, 2 * ZONES_PER_BIOME) / ZONES_PER_BIOME)


## Sprite of the standard enemy at position [param index] of the wave in [param zone].
static func standard_path(zone: int, index: int) -> String:
	var pool: Array = STANDARD[biome(zone) - 1]
	return ENEMY_PATH % [biome(zone), pool[posmod(zone * 3 + index, pool.size())]]


## Sprite of the miniboss that closes [param zone] (its palette variant the second time).
static func miniboss_path(zone: int) -> String:
	var tens: int = posmod(zone - 1, ZONES_PER_BIOME) / MINIBOSS_EVERY_ZONES + 1
	var slot: int = posmod(tens - 1, MINIBOSS_DESIGNS + 1)
	var designs: Array = MINIBOSSES[biome(zone) - 1]
	var design: String = designs[mini(slot, MINIBOSS_DESIGNS - 1)]
	if tens > MINIBOSS_DESIGNS + 1:
		design += "_variante"
	return ENEMY_PATH % [biome(zone), design]


## Sprite of the Area Boss that closes [param zone].
static func boss_path(zone: int) -> String:
	return BOSS_PATH % BOSSES[_boss_slot(zone)]


## Barrier kind of the Area Boss of [param zone]: canalizacion, runica or cristales.
static func barrier_kind(zone: int) -> String:
	return BARRIERS[_boss_slot(zone)]


## Background layer [param layer] (far, mid or ground) of the biome of [param zone].
static func background_path(zone: int, layer: String) -> String:
	return BACKGROUND_PATH % [biome(zone), layer]


static func _boss_slot(zone: int) -> int:
	return posmod(maxi(zone, AREA_BOSS_EVERY_ZONES) / AREA_BOSS_EVERY_ZONES - 1, BOSSES.size())
