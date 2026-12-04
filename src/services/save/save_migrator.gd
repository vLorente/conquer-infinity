class_name SaveMigrator
extends RefCounted
## Upgrades save dictionaries from older schema versions (Architecture doc §7).
##
## [member migrations] maps a source version N to a Callable that converts a
## version-N dictionary into a version-(N+1) dictionary. Migrations run in a chain
## until [member current_version] is reached. Every migration needs a test with a
## fixture of the previous version (skill: migracion-guardado).

## Schema version written by this build of the game.
const CURRENT_VERSION: int = 1

var current_version: int = CURRENT_VERSION
var migrations: Dictionary[int, Callable] = {}
## Human-readable reason of the last failure, empty on success.
var last_error: String = ""


func _init(
	p_current_version: int = CURRENT_VERSION, p_migrations: Dictionary[int, Callable] = {}
) -> void:
	current_version = p_current_version
	migrations = p_migrations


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
