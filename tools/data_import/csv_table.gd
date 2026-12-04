class_name CsvTable
extends RefCounted
## Minimal CSV reader for data/source files (comma separated, first row = headers).
##
## Numbers use the US format (decimal point). Empty lines are skipped.

var path: String = ""
var headers: PackedStringArray = PackedStringArray()
## One Dictionary per data row, keyed by header name.
var rows: Array[Dictionary] = []
## Errors found while reading (missing file, rows with a wrong column count).
var errors: PackedStringArray = PackedStringArray()


## Reads [param p_path]. Check [member errors] before using the result.
static func load_file(p_path: String) -> CsvTable:
	var table: CsvTable = CsvTable.new()
	table.path = p_path
	var file: FileAccess = FileAccess.open(p_path, FileAccess.READ)
	if file == null:
		table.errors.append("%s: cannot open file" % p_path)
		return table
	for header: String in file.get_csv_line():
		# Strip whitespace and the UTF-8 BOM that spreadsheet exports often add.
		table.headers.append(header.strip_edges().trim_prefix("﻿"))
	for i: int in table.headers.size():
		if table.headers[i].is_empty():
			table.errors.append("%s:1: empty header in column %d" % [p_path, i + 1])
		elif (
			table.headers.count(table.headers[i]) > 1 and table.headers.find(table.headers[i]) == i
		):
			table.errors.append("%s:1: duplicated header '%s'" % [p_path, table.headers[i]])
	var line_number: int = 1
	while not file.eof_reached():
		var fields: PackedStringArray = file.get_csv_line()
		line_number += 1
		if fields.size() == 1 and fields[0].strip_edges().is_empty():
			continue
		if fields.size() != table.headers.size():
			table.errors.append(
				(
					"%s:%d: expected %d columns, found %d"
					% [p_path, line_number, table.headers.size(), fields.size()]
				)
			)
			continue
		var row: Dictionary = {"_line": line_number}
		for i: int in table.headers.size():
			row[table.headers[i]] = fields[i].strip_edges()
		table.rows.append(row)
	return table


## True when [param column] is one of the headers.
func has_column(column: String) -> bool:
	return column in headers
