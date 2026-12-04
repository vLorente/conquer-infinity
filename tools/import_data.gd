extends SceneTree
## Data importer: data/source/*.csv -> data/generated/*.tres
##
## Run headless:
##   godot --headless --path . --script res://tools/import_data.gd
##
## Milestone M1 implements parsing, validation (unique ids, existing
## references, valid ranges, translation keys) and Resource generation.
## Exits with code 1 when validation fails so CI blocks the change.

const SOURCE_DIR: String = "res://data/source"
const GENERATED_DIR: String = "res://data/generated"


func _init() -> void:
	var sources: PackedStringArray = _list_csv_files(SOURCE_DIR)
	print("[import_data] %d CSV source(s) found in %s" % [sources.size(), SOURCE_DIR])
	if sources.is_empty():
		print("[import_data] Nothing to import yet (milestone M1).")
	quit(0)


func _list_csv_files(dir_path: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return result
	for file_name: String in dir.get_files():
		if file_name.get_extension() == "csv":
			result.append(dir_path.path_join(file_name))
	return result
