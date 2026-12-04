---
name: nuevo-nodo-pasivo
description: Add a passive tree node (minor, notable, keystone or mastery) or a General Node to Conquer Infinity, with its effect and tests. Use when asked to add or implement a node of the passive tree.
---

# Add a passive tree node

1. **Read the design** in the GDD "Árbol de Habilidades Pasivas" (and "Clases y Ascendencias"
   for class-specific nodes). Identify the layer: class tree (XP), General Nodes (Gold + XP),
   Ascendancy ring (Class Points) or account progression.
2. **Data row** in `data/source/passive_nodes.csv` (or `general_nodes.csv` /
   `ascendancy_nodes.csv`): `id`, `class_id`, `branch`, `kind` (minor/notable/keystone/mastery),
   `max_ranks` (minor ≤ 10, notable/keystone 1, mastery unlimited = -1), `requires`
   (ids, e.g. notables need 5 points in the previous minors), `effect_id`, effect values.
3. **Translations:** `NODE_<ID>_NAME`, `NODE_<ID>_DESC` (en + es, `{value}` placeholders).
4. **Effect** in `src/sim/progression/`: pure logic, applied through the stat pipeline.
   Keystones must implement both the benefit and the penalty.
5. **Rules to respect:** each rank assigned raises character level by +1; XP cost follows
   `C0 · r^n` from `BalanceParams`; *Embestida* only acts in zones ≤ the account's max zone.
6. **Regenerate data** with `tools/import_data.gd`.
7. **Tests** in `tests/unit/sim/progression/`: rank limits, prerequisites, effect at 1 and max
   rank, keystone penalty, auto-assign template order.
8. **Verify** tests and lint.
