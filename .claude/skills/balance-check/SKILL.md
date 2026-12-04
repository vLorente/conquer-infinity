---
name: balance-check
description: Run the Conquer Infinity balance regression tests and compare the simulated runs with the balance sheet targets. Use when asked to check balance, after changing data or simulation formulas, or before a playtest build.
---

# Balance check

1. Run `bash tools/ci/run_tests.sh res://tests/balance`.
2. Report, per run (Run 1, 2, 3): start zone, wall zone, cause of the wall, time to the wall,
   time to zone 50 and time to beat the previous wall.
3. Compare with the targets (GDD "Progresión y Curvas" §7 and §9):
   - Run 1: Area Boss 50 in 12–15 min; wall at zone 100–150 in 30–45 min.
   - Runs 2–3: beat the previous wall; 30–60 min per run.
   - Minimum survival ratio with up-to-date bases ≥ 1.
4. If the game diverges from the balance sheet, identify whether the cause is data (CSV values)
   or simulation logic, and say which. Never change targets or tolerances without the user's
   approval.
