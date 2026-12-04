class_name SaveStore
extends RefCounted
## JSON save file storage with atomic writes and rotating backups (Architecture doc §7).
##
## Writes go to a temporary file that replaces the save in one rename, so a crash
## during the write never corrupts the existing save. Before each write a readable
## previous save is copied into [code]<file>.bak1 … .bakN[/code]. Floats are written
## with full precision so BigNumber values survive save/load bit-exactly.

const TEMP_SUFFIX: String = ".tmp"
const BACKUP_SUFFIX: String = ".bak"

var directory: String
var file_name: String
var backup_count: int


func _init(p_directory: String, p_file_name: String, p_backup_count: int = 3) -> void:
	directory = p_directory
	file_name = p_file_name
	backup_count = p_backup_count


## Absolute path of the main save file.
func save_path() -> String:
	return directory.path_join(file_name)


## Path of backup number [param index] (1 = newest).
func backup_path(index: int) -> String:
	return save_path() + BACKUP_SUFFIX + str(index)


## Main save first, then backups from newest to oldest.
func candidate_paths() -> PackedStringArray:
	var paths: PackedStringArray = [save_path()]
	for index: int in range(1, backup_count + 1):
		paths.append(backup_path(index))
	return paths


## True when a main save or any backup exists.
func has_save() -> bool:
	for path: String in candidate_paths():
		if FileAccess.file_exists(path):
			return true
	return false


## Writes [param data] as JSON. Returns OK or the error that stopped the write.
## On failure the existing save and backups are left untouched.
func write(data: Dictionary) -> Error:
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(directory)
	if dir_error != OK:
		return dir_error
	var temp_path: String = save_path() + TEMP_SUFFIX
	var file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var stored: bool = file.store_string(JSON.stringify(data, "\t", true, true))
	var write_error: Error = file.get_error()
	file.close()
	if not stored or write_error != OK:
		DirAccess.remove_absolute(temp_path)
		return write_error if write_error != OK else ERR_FILE_CANT_WRITE
	var rotate_error: Error = _rotate_backups()
	if rotate_error != OK:
		DirAccess.remove_absolute(temp_path)
		return rotate_error
	return DirAccess.rename_absolute(temp_path, save_path())


## Reads every parseable save, newest first (main, then backups). A complete
## temporary file left by an interrupted write is used when the main save is missing.
func read_candidates() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var paths: PackedStringArray = candidate_paths()
	if not FileAccess.file_exists(save_path()):
		paths.insert(0, save_path() + TEMP_SUFFIX)
	for path: String in paths:
		var data: Dictionary = read_json(path)
		if not data.is_empty():
			result.append(data)
	return result


## Reads the newest parseable save. Returns an empty dictionary when none is readable.
func read() -> Dictionary:
	var candidates: Array[Dictionary] = read_candidates()
	return {} if candidates.is_empty() else candidates[0]


## Deletes the save and all backups (used by tests and "new game").
func delete_all() -> void:
	var paths: PackedStringArray = candidate_paths()
	paths.append(save_path() + TEMP_SUFFIX)
	for path: String in paths:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


## Parses the JSON file at [param path]. Returns an empty dictionary when missing,
## unparseable or not a JSON object.
static func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	if json.data is Dictionary:
		return json.data
	return {}


func _rotate_backups() -> Error:
	if backup_count <= 0 or read_json(save_path()).is_empty():
		# Never push a corrupt main save into the backups.
		return OK
	var oldest: String = backup_path(backup_count)
	if FileAccess.file_exists(oldest):
		var remove_error: Error = DirAccess.remove_absolute(oldest)
		if remove_error != OK:
			return remove_error
	for index: int in range(backup_count - 1, 0, -1):
		if FileAccess.file_exists(backup_path(index)):
			var rename_error: Error = DirAccess.rename_absolute(
				backup_path(index), backup_path(index + 1)
			)
			if rename_error != OK:
				return rename_error
	return DirAccess.copy_absolute(save_path(), backup_path(1))
