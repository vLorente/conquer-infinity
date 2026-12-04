extends Node
## Loads and indexes the generated game data Resources (autoload: DataRegistry).
##
## Data is authored in spreadsheets, exported to data/source/*.csv and turned
## into typed Resources in data/generated/ by tools/import_data.gd.
## Milestone M1 implements loading and lookup by id.

const GENERATED_DIR: String = "res://data/generated"
