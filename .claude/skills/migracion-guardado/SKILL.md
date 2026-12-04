---
name: migracion-guardado
description: Create a new save schema version with its migration function and test. Use whenever a change alters what is stored in the save game (new fields, renamed or removed fields, new state).
---

# Save schema migration

1. Bump `SCHEMA_VERSION` in `src/services/save_service.gd` (N → N+1).
2. Add `migrate_vN_to_vN1(data: Dictionary) -> Dictionary` to the migrations list. It must be
   pure, never lose player progress, and fill new fields with sensible defaults.
   `BigNumber` values are stored as `[mantissa, exponent]`.
3. Save a fixture of the previous version in `tests/fixtures/saves/save_vN.json`.
4. Add a test in `tests/unit/services/` that loads the fixture, applies the migration chain and
   checks every migrated field, plus a round-trip test (save → load → equal state).
5. Verify tests and lint.
