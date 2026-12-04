class_name AccountState
extends RefCounted
## Persistent account-wide progress (survives prestige).
##
## Milestone M1 only defines the account-wide fields needed by the save system and
## by account progression rules (max historical zone drives Embestida and Marcha del
## Conquistador, GDD Passive Tree §3.1.1 and §6). Later milestones extend it.

## Highest zone ever reached on this account.
var max_zone_reached: int = 0
## Number of prestiges performed on this account.
var prestige_count: int = 0
## Area/Master bosses defeated at least once (zone numbers), for skip rules.
var defeated_boss_zones: PackedInt32Array = PackedInt32Array()


## Serialises to a JSON-friendly dictionary.
func to_dict() -> Dictionary:
	return {
		"max_zone_reached": max_zone_reached,
		"prestige_count": prestige_count,
		"defeated_boss_zones": Array(defeated_boss_zones),
	}


## Restores from [method to_dict] output. Missing fields keep their defaults.
static func from_dict(data: Dictionary) -> AccountState:
	var state: AccountState = AccountState.new()
	state.max_zone_reached = int(data.get("max_zone_reached", 0))
	state.prestige_count = int(data.get("prestige_count", 0))
	var bosses: Array = data.get("defeated_boss_zones", [])
	for zone: Variant in bosses:
		state.defeated_boss_zones.append(int(zone))
	return state
