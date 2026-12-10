extends SceneTree
## Data importer: data/source/*.csv -> data/generated/*.tres
##
## Run headless (after the project has been imported once):
##   godot --headless --path . --script res://tools/import_data.gd
##
## Every CSV in data/source must have an importer. Validation errors are printed and
## the process exits with code 1 so CI blocks the change; nothing is written then.

const SOURCE_DIR: String = "res://data/source"
const GENERATED_DIR: String = "res://data/generated"
const LOCALIZATION_FILE: String = "res://localization/strings.csv"


func _init() -> void:
	var errors: PackedStringArray = PackedStringArray()
	var outputs: Dictionary[String, Resource] = {}
	var uniques_path: String = ""
	for path: String in _list_csv_files(SOURCE_DIR):
		var file_name: String = path.get_file()
		match file_name:
			BalanceParamsImporter.SOURCE_FILE:
				var importer: BalanceParamsImporter = BalanceParamsImporter.new()
				var resource: BalanceParams = importer.import_table(CsvTable.load_file(path))
				errors.append_array(importer.errors)
				if resource != null:
					outputs[BalanceParamsImporter.OUTPUT_FILE] = resource
			ItemBasesImporter.SOURCE_FILE:
				var bases_importer: ItemBasesImporter = ItemBasesImporter.new()
				bases_importer.translation_keys = _translation_keys()
				var bases: ItemBaseTable = bases_importer.import_table(CsvTable.load_file(path))
				errors.append_array(bases_importer.errors)
				if bases != null:
					outputs[ItemBasesImporter.OUTPUT_FILE] = bases
			AffixesImporter.SOURCE_FILE:
				var affixes_importer: AffixesImporter = AffixesImporter.new()
				affixes_importer.translation_keys = _translation_keys()
				var affixes: AffixTable = affixes_importer.import_table(CsvTable.load_file(path))
				errors.append_array(affixes_importer.errors)
				if affixes != null:
					outputs[AffixesImporter.OUTPUT_FILE] = affixes
			PassiveNodesImporter.SOURCE_FILE:
				var nodes_importer: PassiveNodesImporter = PassiveNodesImporter.new()
				nodes_importer.translation_keys = _translation_keys()
				var table: PassiveNodeTable = nodes_importer.import_table(CsvTable.load_file(path))
				errors.append_array(nodes_importer.errors)
				if table != null:
					outputs[PassiveNodesImporter.OUTPUT_FILE] = table
			UniquesImporter.SOURCE_FILE:
				uniques_path = path
			_:
				errors.append("%s: no importer registered for this file" % path)
	# Uniques reference item bases and affixes, so they are imported last.
	if not uniques_path.is_empty():
		var uniques_importer: UniquesImporter = _uniques_importer(outputs)
		var uniques: UniqueTable = uniques_importer.import_table(CsvTable.load_file(uniques_path))
		errors.append_array(uniques_importer.errors)
		if uniques != null:
			outputs[UniquesImporter.OUTPUT_FILE] = uniques

	if not errors.is_empty():
		for error: String in errors:
			printerr("[import_data] ERROR ", error)
		printerr("[import_data] %d error(s); nothing was written." % errors.size())
		quit(1)
		return

	for output_name: String in outputs:
		var output_path: String = GENERATED_DIR.path_join(output_name)
		var save_error: Error = ResourceSaver.save(outputs[output_name], output_path)
		if save_error != OK:
			printerr("[import_data] ERROR cannot write %s (%d)" % [output_path, save_error])
			quit(1)
			return
		print("[import_data] wrote %s" % output_path)
	print("[import_data] %d resource(s) generated." % outputs.size())
	quit(0)


## Importer of uniques.csv with the base and affix references of [param outputs].
func _uniques_importer(outputs: Dictionary[String, Resource]) -> UniquesImporter:
	var importer: UniquesImporter = UniquesImporter.new()
	importer.translation_keys = _translation_keys()
	var bases: ItemBaseTable = outputs.get(ItemBasesImporter.OUTPUT_FILE) as ItemBaseTable
	if bases != null:
		for row: Dictionary in bases.rows:
			importer.base_types[String(row["id"])] = String(row["item_type"])
	var affixes: AffixTable = outputs.get(AffixesImporter.OUTPUT_FILE) as AffixTable
	if affixes != null:
		for row: Dictionary in affixes.rows:
			importer.affix_kinds[String(row["id"])] = String(row["kind"])
	return importer


## Keys (first column) of the localization table, used to validate references.
func _translation_keys() -> PackedStringArray:
	var keys: PackedStringArray = PackedStringArray()
	var table: CsvTable = CsvTable.load_file(LOCALIZATION_FILE)
	for row: Dictionary in table.rows:
		keys.append(String(row.get("keys", "")))
	return keys


func _list_csv_files(dir_path: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return result
	for file_name: String in dir.get_files():
		if file_name.get_extension() == "csv":
			result.append(dir_path.path_join(file_name))
	return result
