class_name RngStreams
extends RefCounted
## Independent, seeded random number streams (Architecture doc §6.3).
##
## Each game system draws from its own stream so that, for example, forge rolls do
## not change when combat consumes more random numbers. The state of every stream is
## saved with the game, so reloading never re-rolls an outcome.
##
## 64-bit seeds and states are serialised as strings because JSON numbers are
## doubles and would lose precision above 2^53.

const COMBAT: StringName = &"combat"
const LOOT: StringName = &"loot"
const FORGE: StringName = &"forge"
const GAMBLING: StringName = &"gambling"
const OFFLINE: StringName = &"offline"
const STREAM_NAMES: Array[StringName] = [COMBAT, LOOT, FORGE, GAMBLING, OFFLINE]

var master_seed: int = 0
var _streams: Dictionary[StringName, RandomNumberGenerator] = {}


func _init(p_master_seed: int = 0) -> void:
	master_seed = p_master_seed
	for stream_name: StringName in STREAM_NAMES:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = derive_seed(p_master_seed, stream_name)
		_streams[stream_name] = rng


## Creates streams from a random master seed (used for new games).
static func create_random() -> RngStreams:
	var seeder: RandomNumberGenerator = RandomNumberGenerator.new()
	seeder.randomize()
	return RngStreams.new(seeder.randi() << 32 | seeder.randi())


## Deterministic per-stream seed derived from the master seed and the stream name.
static func derive_seed(p_master_seed: int, stream_name: StringName) -> int:
	return ("%d:%s" % [p_master_seed, stream_name]).hash() ^ (p_master_seed * 0x9E3779B1)


## Returns the generator of [param stream_name]. Unknown names log an error.
func stream(stream_name: StringName) -> RandomNumberGenerator:
	if not _streams.has(stream_name):
		push_error("RngStreams: unknown stream '%s'" % stream_name)
		return null
	return _streams[stream_name]


## Serialises seeds and states (as strings) for the save file.
func to_dict() -> Dictionary:
	var states: Dictionary = {}
	for stream_name: StringName in STREAM_NAMES:
		var rng: RandomNumberGenerator = _streams[stream_name]
		states[String(stream_name)] = {"seed": str(rng.seed), "state": str(rng.state)}
	return {"master_seed": str(master_seed), "streams": states}


## Restores streams from [method to_dict] output. Missing or malformed entries keep
## the seed derived from the master seed.
static func from_dict(data: Dictionary) -> RngStreams:
	var result: RngStreams = RngStreams.new(str(data.get("master_seed", "0")).to_int())
	var states: Variant = data.get("streams", {})
	if not states is Dictionary:
		push_warning("RngStreams: malformed 'streams'; using derived seeds")
		return result
	for stream_name: StringName in STREAM_NAMES:
		var entry: Variant = states.get(String(stream_name))
		if not entry is Dictionary:
			continue
		var rng: RandomNumberGenerator = result._streams[stream_name]
		if entry.has("seed"):
			rng.seed = str(entry["seed"]).to_int()
		if entry.has("state"):
			rng.state = str(entry["state"]).to_int()
	return result
