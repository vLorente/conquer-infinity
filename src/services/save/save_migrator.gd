class_name SaveMigrator
extends RefCounted
## Upgrades save dictionaries from older schema versions (Architecture doc §7).
##
## [member migrations] maps a source version N to a Callable that converts a
## version-N dictionary into a version-(N+1) dictionary. Migrations run in a chain
## until [member current_version] is reached. Every migration needs a test with a
## fixture of the previous version (skill: migracion-guardado).
##
## History: v1 (M1) stored an empty "run"; v2 (M2) stores [RunState] there;
## v3 (M3) adds the character life to the run; v4 (M4) adds the account inventory
## and the run's claimed boss chests; v5 (M4b) adds "unique_id" to every item; v6
## (M4b) adds the account's Loot Filter and forge materials.

## Schema version written by this build of the game.
const CURRENT_VERSION: int = 6

var current_version: int = CURRENT_VERSION
var migrations: Dictionary[int, Callable] = {}
## Human-readable reason of the last failure, empty on success.
var last_error: String = ""


func _init(
	p_current_version: int = CURRENT_VERSION, p_migrations: Dictionary[int, Callable] = {}
) -> void:
	current_version = p_current_version
	migrations = p_migrations
	if migrations.is_empty() and current_version == CURRENT_VERSION:
		migrations = default_migrations()


## Migration chain of the current schema.
static func default_migrations() -> Dictionary[int, Callable]:
	return {
		1: migrate_v1_to_v2,
		2: migrate_v2_to_v3,
		3: migrate_v3_to_v4,
		4: migrate_v4_to_v5,
		5: migrate_v5_to_v6
	}


## v1 → v2: "run" becomes a RunState dictionary. v1 builds only wrote an empty run,
## so a missing or non-dictionary value becomes {} (a fresh run; account progress kept).
static func migrate_v1_to_v2(data: Dictionary) -> Dictionary:
	var result: Dictionary = data.duplicate(true)
	if not result.get("run") is Dictionary:
		result["run"] = {}
	return result


## Returns [param data] upgraded to [member current_version], or an empty dictionary
## when it cannot be migrated (see [member last_error]).
func migrate(data: Dictionary) -> Dictionary:
	last_error = ""
	if not data.has("version"):
		last_error = "Save has no version field"
		return {}
	var version: int = int(data["version"])
	if version > current_version:
		last_error = (
			"Save version %d is newer than supported version %d" % [version, current_version]
		)
		return {}
	var result: Dictionary = data.duplicate(true)
	while version < current_version:
		if not migrations.has(version):
			last_error = "Missing migration from version %d" % version
			return {}
		var migrated: Variant = migrations[version].call(result)
		if not migrated is Dictionary:
			last_error = "Migration from version %d did not return a Dictionary" % version
			return {}
		result = migrated
		version += 1
		result["version"] = version
	return result


## v2 → v3: the run gains "life_fraction" (character life, 0..1]. Older runs start
## with full life.
static func migrate_v2_to_v3(data: Dictionary) -> Dictionary:
	var result: Dictionary = data.duplicate(true)
	var run: Dictionary = result.get("run", {}) if result.get("run") is Dictionary else {}
	if not run.is_empty() and not run.has("life_fraction"):
		run["life_fraction"] = 1.0
	result["run"] = run
	return result


## v3 → v4: the account gains an empty "inventory" (the game grants the Common
## starter set to accounts without items) and the run an empty "boss_chests_claimed".
static func migrate_v3_to_v4(data: Dictionary) -> Dictionary:
	var result: Dictionary = data.duplicate(true)
	var account: Dictionary = result.get("account") if result.get("account") is Dictionary else {}
	if not account.get("inventory") is Dictionary:
		account["inventory"] = {}
	result["account"] = account
	var run: Dictionary = result.get("run") if result.get("run") is Dictionary else {}
	if not run.is_empty() and not run.get("boss_chests_claimed") is Array:
		run["boss_chests_claimed"] = []
	result["run"] = run
	return result


## v4 → v5: every item of the account inventory gains an empty "unique_id" (no
## Unique existed before v5, so rarities stay as they were).
static func migrate_v4_to_v5(data: Dictionary) -> Dictionary:
	var result: Dictionary = data.duplicate(true)
	var account: Dictionary = result.get("account") if result.get("account") is Dictionary else {}
	var inventory: Dictionary = (
		account.get("inventory") if account.get("inventory") is Dictionary else {}
	)
	var items: Array = inventory.get("items") if inventory.get("items") is Array else []
	for entry: Variant in items:
		if entry is Dictionary and not (entry as Dictionary).has("unique_id"):
			(entry as Dictionary)["unique_id"] = ""
	if not items.is_empty():
		inventory["items"] = items
		account["inventory"] = inventory
		result["account"] = account
	return result


## v5 → v6: the account gains a "loot_filter" that keeps every item (the v6 defaults,
## frozen here) and empty "materials". Gold already earned by dismantling stays.
static func migrate_v5_to_v6(data: Dictionary) -> Dictionary:
	var result: Dictionary = data.duplicate(true)
	var account: Dictionary = result.get("account") if result.get("account") is Dictionary else {}
	if not account.get("loot_filter") is Dictionary:
		account["loot_filter"] = {
			"min_rarity": {},
			"ilvl_rule_enabled": false,
			"ilvl_margin": 10,
			"wanted_affixes": [],
			"min_tier": 10,
		}
	if not account.get("materials") is Dictionary:
		account["materials"] = {}
	result["account"] = account
	return result
