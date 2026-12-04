#!/usr/bin/env bash
# Imports the project and runs the gdUnit4 suites headless.
# Usage: tools/ci/run_tests.sh [res://tests/path]   (defaults to all tests)
# Requires GODOT_BIN. Exit code is non-zero when any test fails.
set -euo pipefail

: "${GODOT_BIN:?Set GODOT_BIN to the Godot 4.7.x executable}"
TEST_PATH="${1:-res://tests}"

cd "$(dirname "$0")/../.."
"${GODOT_BIN}" --headless --path . --import > /dev/null 2>&1 || true
bash addons/gdUnit4/runtest.sh --godot_binary "${GODOT_BIN}" --headless \
  -a "${TEST_PATH}" --ignoreHeadlessMode -rd reports
