#!/usr/bin/env bash
# Stop hook: before Claude finishes, run the gdUnit4 suites if any .gd/.tscn/.tres/.csv
# file changed in the working tree. Exit code 2 blocks the stop and reports failures.
set -uo pipefail

input="$(cat)"
# Avoid loops: if this stop was already triggered by a previous hook block, let it finish.
if printf '%s' "${input}" | grep -q '"stop_hook_active": *true'; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

changed="$(git status --porcelain -- '*.gd' '*.tscn' '*.tres' '*.csv' 2>/dev/null \
  | grep -v ' addons/' || true)"
[[ -n "${changed}" ]] || exit 0

if [[ -z "${GODOT_BIN:-}" || ! -x "${GODOT_BIN}" ]]; then
  echo "GODOT_BIN is not set; skipping automatic tests. Run tools/ci/run_tests.sh manually." >&2
  exit 0
fi

if ! output="$(bash tools/ci/run_tests.sh 2>&1)"; then
  echo "Tests are failing. Fix them before finishing:" >&2
  printf '%s\n' "${output}" | grep -E "FAILED|ERROR|Overall Summary|line" | tail -40 >&2
  exit 2
fi
exit 0
