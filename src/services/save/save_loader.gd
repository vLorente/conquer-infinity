class_name SaveLoader
extends RefCounted
## Decides which save to load and reports why (Architecture doc §7).
##
## Tries the main save and then each backup, newest first, until one can be migrated
## to the current schema. The status tells the caller whether it is safe to keep
## autosaving: on [constant Status.CORRUPT] or [constant Status.TOO_NEW] writes must be
## blocked so the files on disk are never overwritten by a fresh game.

enum Status { OK, NO_SAVE, CORRUPT, TOO_NEW }

var status: Status = Status.NO_SAVE
## Migrated save data when [member status] is OK, empty otherwise.
var data: Dictionary = {}
## True when the loaded data came from a backup instead of the main save.
var recovered_from_backup: bool = false
## Human-readable reason when [member status] is not OK.
var error: String = ""


## Loads the newest save from [param store] that [param migrator] can upgrade.
static func load_from(store: SaveStore, migrator: SaveMigrator) -> SaveLoader:
	var result: SaveLoader = SaveLoader.new()
	if not store.has_save():
		return result
	var candidates: Array[Dictionary] = store.read_candidates()
	if candidates.is_empty():
		result.status = Status.CORRUPT
		result.error = "No save file could be parsed"
		return result
	var saw_too_new: bool = false
	for index: int in candidates.size():
		var migrated: Dictionary = migrator.migrate(candidates[index])
		if not migrated.is_empty():
			result.status = Status.OK
			result.data = migrated
			result.recovered_from_backup = index > 0
			return result
		if migrator.last_error.contains("newer"):
			saw_too_new = true
		result.error = migrator.last_error
	result.status = Status.TOO_NEW if saw_too_new else Status.CORRUPT
	return result


## True when the game may write saves after this load.
func allows_writes() -> bool:
	return status == Status.OK or status == Status.NO_SAVE
