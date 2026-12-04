extends Node
## Versioned JSON save system (autoload: SaveService).
##
## Milestone M1 implements: atomic writes, schema migrations, 3 rotating
## backups and autosave every 30 s (Architecture doc §7).

const SAVE_DIR: String = "user://saves"
const SAVE_FILE: String = "slot_0.json"
const SCHEMA_VERSION: int = 1
const AUTOSAVE_INTERVAL_SEC: float = 30.0
const BACKUP_COUNT: int = 3
