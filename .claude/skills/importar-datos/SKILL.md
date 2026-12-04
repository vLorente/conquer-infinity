---
name: importar-datos
description: Import game data from data/source/*.csv into data/generated/ Resources and fix validation errors. Use after CSVs exported from the spreadsheets change, or when asked to refresh, import or validate game data.
---

# Import game data

1. Make sure the updated CSV files from the spreadsheets are in `data/source/` (US number format:
   decimal point, comma separator). Never edit `data/generated/` by hand.
2. Run: `$GODOT_BIN --headless --path . --script res://tools/import_data.gd`
3. If validation fails (exit code 1), read the report: duplicated ids, missing references,
   out-of-range values or missing translation keys. Fix the **source CSV** (or ask the user when
   the fix is a design decision), then run again.
4. Review `git diff data/generated` and summarise what changed (added/removed/changed records).
5. Run `bash tools/ci/run_tests.sh` — balance tests in `tests/balance/` must still pass. If a
   balance test fails, report which target broke (wall zone or run time) instead of loosening it.
