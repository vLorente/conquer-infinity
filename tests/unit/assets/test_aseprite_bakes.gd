extends GdUnitTestSuite
## Every wired .aseprite file must ship an up-to-date Aseprite Wizard bake file.
##
## The bake (`.<name>.aseprite.ase_bake.res`, next to the source) is what Godot imports on
## machines without Aseprite, such as CI and release builds. Aseprite Wizard writes it on
## every import and stores the MD5 of the source it came from. A mismatch means the source
## was edited and not reimported: run the headless import with Aseprite and commit the bake.

const ASSETS_DIR: String = "res://assets"
const NOOP_IMPORTER: String = "aseprite_wizard.plugin.noop"


func test_every_wired_aseprite_file_has_a_current_bake() -> void:
	var problems: PackedStringArray = PackedStringArray()
	for source: String in _aseprite_files(ASSETS_DIR):
		if _importer_of(source) == NOOP_IMPORTER:
			continue
		var problem: String = _bake_problem(source)
		if not problem.is_empty():
			problems.append("%s: %s" % [source, problem])
	assert_array(Array(problems)).is_empty()


## Empty when the bake of `source` exists and was made from its current content.
static func _bake_problem(source: String) -> String:
	var bake_path: String = source.get_base_dir().path_join(".%s.ase_bake.res" % source.get_file())
	if not FileAccess.file_exists(bake_path):
		return "no bake file, reimport it with Aseprite"
	var bake: Resource = ResourceLoader.load(bake_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if bake == null or not bake.has_meta("source_hash"):
		return "unreadable bake file"
	if bake.get_meta("source_hash") != FileAccess.get_md5(source):
		return "stale bake file, reimport it with Aseprite"
	return ""


## Importer named in the .import file next to `source` (empty when there is none).
static func _importer_of(source: String) -> String:
	var config: ConfigFile = ConfigFile.new()
	if config.load(source + ".import") != OK:
		return ""
	return config.get_value("remap", "importer", "")


## All .aseprite files under `dir`, recursively.
static func _aseprite_files(dir: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(dir):
		if file.get_extension() == "aseprite":
			found.append(dir.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir):
		found.append_array(_aseprite_files(dir.path_join(sub)))
	return found
