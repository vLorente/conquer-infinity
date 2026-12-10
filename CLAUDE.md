# CLAUDE.md — Conquer Infinity

Incremental / clicker + ARPG built with **Godot 4.7.x** and **typed GDScript**.
Current scope: **vertical slice** (Warrior class, zones 1–200).

## Sources of truth

- **Game design (GDD):** `docs/gdd/01…08_*.md` (Core Loop, Classes, Passive Tree, Survival &
  Defense, Loot, Crafting, Progression & Curves, Offline & Platform) and
  `docs/arquitectura_tecnica.md`; art in `docs/art/` (art direction + one document per milestone).
  They are the versioned copy of the claude.ai Project "Godot".
  Design questions are answered there, not invented in code. If code and GDD disagree, ask.
  Design changes are made in the GDD first (and mirrored in both places).
- **Balance:** the "Balance — Conquer Infinity (Vertical Slice Guerrero)" sheet. Numbers come from
  data files generated from spreadsheets, never from hard-coded constants.
- GDD documents are written in Spanish; code, identifiers, comments and commit messages are in
  **English**. Player-facing text lives in `localization/strings.csv` (en + es).

## Commands

```bash
export GODOT_BIN=/path/to/Godot_v4.7.1-stable   # required by the scripts below
$GODOT_BIN --headless --path . --import          # import project / regenerate translations
$GODOT_BIN --headless --path . --script res://tools/import_data.gd   # CSV -> data/generated
bash tools/ci/run_tests.sh                       # all gdUnit4 tests
bash tools/ci/run_tests.sh res://tests/unit/core # one folder or suite
gdformat src tests tools && gdlint src tests tools
```

## Architecture rules (non-negotiable)

1. **`src/sim/` and `src/core/` are pure logic**: `RefCounted` classes only. No `Node`, no scenes,
   no `get_tree()`, no UI references, no autoload access except through injected dependencies.
2. **The UI never mutates game state.** It reads state and sends commands to the `Game` autoload;
   it reacts to simulation events for feedback.
3. **`BigNumber` for every scaling quantity** (life, damage, gold, XP, costs). Native `float` only
   for percentages, probabilities and times.
4. **No balance values in code.** Everything comes from `DataRegistry` (Resources generated from
   `data/source/*.csv` by `tools/import_data.gd`). Never edit `data/generated/` by hand.
5. **Determinism:** randomness only through the seeded RNG streams in `src/core/rng/`
   (`combat`, `loot`, `forge`, `gambling`, `offline`). Never `randi()`/`randf()` globals.
6. **Real time, not frames:** simulation time comes from `GameClock`. Large time jumps use the
   aggregate model (GDD Survival §5.1), shared with the offline calculator.
7. **All visible text goes through `tr()`** with a key in `localization/strings.csv`. Use
   `{placeholders}` for dynamic values. No literal player-facing strings in scenes or scripts.
8. **Save format changes need a migration** (`migracion-guardado` skill) and a test.

## Code conventions

- Static typing everywhere (`var x: int`, typed arrays, typed returns). Untyped declarations are
  errors in project settings.
- `class_name` in PascalCase, files in snake_case, private members prefixed with `_`.
- Doc comments (`##`) on every public class and method.
- Max line length 100 (gdformat/gdlint defaults, see `gdlintrc`).
- **No multi-line lambdas** (`func(...):` with a body on following lines): gdformat 4.5 corrupts
  them (duplicates comments into the body). Use one-line lambdas or named methods instead.
- Folder map: `src/core` (BigNumber, RNG, time) · `src/defs` (data Resources) · `src/sim/*`
  (rules per system) · `src/state` (serializable state) · `src/services` (autoloads) · `src/ui`
  (screens, components, theme) · `tests/{unit,integration,balance}` · `tools/`.

## Testing

- Every change in `src/sim/` or `src/core/` ships with gdUnit4 tests (`tests/unit/<same path>`).
- Test files: `test_<subject>.gd`, extending `GdUnitTestSuite`.
- Balance regression tests live in `tests/balance/` and compare simulated runs with the balance
  sheet targets (zone of the wall and run times, with tolerance).
- A task is not done until `bash tools/ci/run_tests.sh` and gdlint pass.

## Workflow

- **Ask before launching the game** (running `main.tscn` or any scene with a window, screenshots
  included): it loads and may overwrite the real save game. Headless imports and the test
  runner do not need asking.
- Trunk-based: short feature branches, PR into `main`; `main` is always playable.
- **One epic per milestone, code and art together.** The epic branch `epic/<n>-<slug>` comes
  from `main`. Each sub-issue branches from it, its PR targets it, and its task is ticked in
  the epic. The epic merges into `main` when every sub-issue is done.
- **Each feature has a development sub-issue and an art sub-issue linked to it** (labels
  `enhancement` / `art`). The art sub-issue is *blocked by* the development one. It goes from
  the Gemini reference through the conversion and the pixel critic, and ends with the wiring
  of the sprites into the scenes. Both sub-issues are worked in sequence in one checkout.
- Commits: imperative, English, scoped (`sim/combat: add boss timer`).
- Milestones (Architecture doc §12): **M0 Foundations** (current) → M1 Core → M2 Waves →
  M3 Bosses & defense → M4 Loot → M5 Forge → M6 Prestige → M7 Offline → M8 Polish & playtest.
- Use the project skills for repeated tasks (`.claude/skills/`) and the `sim-reviewer` /
  `test-writer` subagents (`.claude/agents/`).
