extends Node
## Versioned JSON save system (autoload: SaveService).
##
## Builds the save envelope ([code]version, saved_at_unix, account, run, rng[/code]),
## stores it through [SaveStore] (atomic writes, 3 rotating backups) and loads it
## through [SaveLoader] (backup fallback + [SaveMigrator]). Autosaves every
## [constant AUTOSAVE_INTERVAL_SEC] of real time and when the window closes, using the
## snapshot provider registered by the Game autoload.
##
## If the last load found a save that cannot be used (corrupt or from a newer build),
## writes stay blocked so the player's files are never overwritten by a fresh game.

signal saved(saved_at_unix: float)
signal save_failed(error: Error)

const SAVE_DIR: String = "user://saves"
const SAVE_FILE: String = "slot_0.json"
const AUTOSAVE_INTERVAL_SEC: float = 30.0
const BACKUP_COUNT: int = 3

var store: SaveStore = SaveStore.new(SAVE_DIR, SAVE_FILE, BACKUP_COUNT)
var migrator: SaveMigrator = SaveMigrator.new()
## Result of the last [method load_save] call.
var last_load: SaveLoader = SaveLoader.new()
## Returns {"account": Dictionary, "run": Dictionary, "rng": Dictionary}.
var _snapshot_provider: Callable = Callable()
var _writes_blocked: bool = false
var _seconds_since_save: float = 0.0


func _ready() -> void:
	GameClock.ticked.connect(_on_clock_ticked)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()


## Registers the callable that returns the current game snapshot (set by Game).
func set_snapshot_provider(provider: Callable) -> void:
	_snapshot_provider = provider


## True when saving is blocked because the last load found an unusable save.
func writes_blocked() -> bool:
	return _writes_blocked


## Allows writing again after the player chose to start over (overwrites the files).
func unblock_writes() -> void:
	_writes_blocked = false


## Saves immediately. Returns OK, or an error when blocked, without provider or on failure.
func save_now() -> Error:
	if _writes_blocked:
		return ERR_LOCKED
	if not _snapshot_provider.is_valid():
		return ERR_UNCONFIGURED
	var snapshot: Dictionary = _snapshot_provider.call()
	var envelope: Dictionary = build_envelope(snapshot, GameClock.now_unix())
	var error: Error = store.write(envelope)
	_seconds_since_save = 0.0
	if error == OK:
		saved.emit(envelope["saved_at_unix"])
	else:
		push_error("SaveService: save failed with error %d" % error)
		save_failed.emit(error)
	return error


## Loads the newest usable save. Check [member last_load] for the status; its
## [code]data[/code] is empty for a new game.
func load_save() -> SaveLoader:
	last_load = SaveLoader.load_from(store, migrator)
	_writes_blocked = not last_load.allows_writes()
	if _writes_blocked:
		push_error("SaveService: save unusable (%s); writes blocked" % last_load.error)
	elif last_load.recovered_from_backup:
		push_warning("SaveService: main save unusable, recovered from a backup")
	return last_load


## Builds the versioned save envelope from a game snapshot.
static func build_envelope(snapshot: Dictionary, saved_at_unix: float) -> Dictionary:
	return {
		"version": SaveMigrator.CURRENT_VERSION,
		"saved_at_unix": saved_at_unix,
		"account": snapshot.get("account", {}),
		"run": snapshot.get("run", {}),
		"rng": snapshot.get("rng", {}),
	}


func _on_clock_ticked(elapsed_sec: float, _is_jump: bool) -> void:
	_seconds_since_save += elapsed_sec
	if _seconds_since_save >= AUTOSAVE_INTERVAL_SEC:
		save_now()
		_seconds_since_save = 0.0
