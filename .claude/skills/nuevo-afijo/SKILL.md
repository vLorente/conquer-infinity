---
name: nuevo-afijo
description: Add an affix (prefix or suffix) with its Tiers T10–T1 to the Conquer Infinity affix pool. Use when asked to add or change an affix.
---

# Add an affix

1. **Check the rules** in the GDD "Loot y Equipamiento" §4: random affixes are **offensive only**
   (never defensive), Magic Find is **not** an affix. Prefixes: flat damage, % damage, main
   attribute, class caps. Suffixes: speed, crit, % DPS to click, cooldown reduction.
2. **Data rows** in `data/source/affixes.csv`: one row per Tier with `affix_id`, `type`
   (prefix/suffix), `tier` (10…1), `min_value`, `max_value`, `allowed_slots`, `class_tags`.
3. **iLvl gating:** the max Tier an item can roll comes from the iLvl table (GDD Crafting §3.2):
   T10–T8 for iLvl 1–249, T7–T5 for 250–499, T4–T3 for 500–1249, T2 for 1250–1999, T1 for 2000+.
4. **Translations:** `AFFIX_<ID>` template with `{value}` (en + es).
5. **Regenerate data** with `tools/import_data.gd` and fix validation errors.
6. **Tests** in `tests/unit/sim/loot/`: correct pool (prefix/suffix), tier gating by iLvl,
   no duplicates on the same item, value ranges per tier.
7. **Verify** tests and lint.
