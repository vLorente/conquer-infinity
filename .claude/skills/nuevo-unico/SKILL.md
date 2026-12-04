---
name: nuevo-unico
description: Add a Unique item to Conquer Infinity (data row, translations, effect implementation and tests). Use when asked to add, create or implement a Unique / Único item.
---

# Add a Unique item

1. **Read the design.** Find the item in the GDD "Loot y Equipamiento" §5 (claude.ai Project
   "Godot"). If it is not there, ask for its slot, base type and effect before writing anything.
2. **Data row.** Add a row to `data/source/uniques.csv` with a stable snake_case `id`
   (e.g. `kaom_skullbreaker`), slot, base type, fixed stats and an `effect_id`.
3. **Translations.** Add `ITEM_UNIQUE_<ID>_NAME` and `ITEM_UNIQUE_<ID>_DESC` to
   `localization/strings.csv` with `en` and `es` columns. Descriptions use `{placeholders}`
   for numbers.
4. **Effect.** Implement the effect in `src/sim/` (never in UI) as a small class registered under
   its `effect_id`. Scaling quantities use `BigNumber`. No balance numbers in code: read them
   from the Resource.
5. **Regenerate data:** `$GODOT_BIN --headless --path . --script res://tools/import_data.gd`
   and fix any validation error.
6. **Tests.** Add `tests/unit/sim/loot/test_unique_<id>.gd` covering the effect, its edge cases
   and its interaction with class caps (e.g. Ira, Sangrado).
7. **Verify:** `bash tools/ci/run_tests.sh` and `gdlint src tests tools` pass.
