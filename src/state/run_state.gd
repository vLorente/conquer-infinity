class_name RunState
extends RefCounted
## State of the current run (reset by prestige, GDD Core Loop §6).

## Current zone (1-based).
var zone: int = 1
## Enemies defeated in the current zone.
var kills_in_zone: int = 0
## Remaining life of the current enemy.
var enemy_life: BigNumber = BigNumber.zero()
## Maximum life of the current enemy (for the UI bar).
var enemy_max_life: BigNumber = BigNumber.zero()
## Seconds the current enemy has been alive (enforces the minimum time per enemy).
var enemy_alive_sec: float = 0.0
## Current life of the character as a fraction of its maximum life (0..1].
var life_fraction: float = 1.0
var gold: BigNumber = BigNumber.zero()
## Unspent experience.
var xp: BigNumber = BigNumber.zero()
## Ranks assigned per passive node id.
var ranks: Dictionary[StringName, int] = {}
## Total ranks assigned in this run (= character level).
var total_ranks: int = 0
var auto_advance: bool = true
## Highest zone reached in this run.
var highest_zone: int = 1
## Area Boss zones whose first-victory chest was already claimed in this run.
var boss_chests_claimed: PackedInt32Array = PackedInt32Array()
## Real seconds played in this run.
var elapsed_sec: float = 0.0


## Character level: one per assigned rank (GDD Passive Tree §2).
func level() -> int:
	return total_ranks


## Ranks assigned to [param node_id].
func rank_of(node_id: StringName) -> int:
	return ranks.get(node_id, 0)


## Serialises to a JSON-friendly dictionary.
func to_dict() -> Dictionary:
	var ranks_data: Dictionary = {}
	for node_id: StringName in ranks:
		ranks_data[String(node_id)] = ranks[node_id]
	return {
		"zone": zone,
		"kills_in_zone": kills_in_zone,
		"enemy_life": enemy_life.to_array(),
		"enemy_max_life": enemy_max_life.to_array(),
		"enemy_alive_sec": enemy_alive_sec,
		"life_fraction": life_fraction,
		"gold": gold.to_array(),
		"xp": xp.to_array(),
		"ranks": ranks_data,
		"total_ranks": total_ranks,
		"auto_advance": auto_advance,
		"highest_zone": highest_zone,
		"elapsed_sec": elapsed_sec,
		"boss_chests_claimed": Array(boss_chests_claimed),
	}


## Restores from [method to_dict] output. Missing fields keep their defaults.
static func from_dict(data: Dictionary) -> RunState:
	var state: RunState = RunState.new()
	state.zone = maxi(1, int(data.get("zone", 1)))
	state.kills_in_zone = int(data.get("kills_in_zone", 0))
	state.enemy_life = BigNumber.from_array(data.get("enemy_life", [0.0, 0]))
	state.enemy_max_life = BigNumber.from_array(data.get("enemy_max_life", [0.0, 0]))
	state.enemy_alive_sec = float(data.get("enemy_alive_sec", 0.0))
	var life: float = float(data.get("life_fraction", 1.0))
	state.life_fraction = life if life > 0.0 and life <= 1.0 else 1.0
	state.gold = BigNumber.from_array(data.get("gold", [0.0, 0]))
	state.xp = BigNumber.from_array(data.get("xp", [0.0, 0]))
	var ranks_data: Dictionary = data.get("ranks", {})
	for node_id: String in ranks_data:
		state.ranks[StringName(node_id)] = int(ranks_data[node_id])
	state.total_ranks = int(data.get("total_ranks", 0))
	state.auto_advance = bool(data.get("auto_advance", true))
	state.highest_zone = maxi(state.zone, int(data.get("highest_zone", 1)))
	state.elapsed_sec = float(data.get("elapsed_sec", 0.0))
	for zone: Variant in data.get("boss_chests_claimed", []):
		state.boss_chests_claimed.append(int(zone))
	return state
