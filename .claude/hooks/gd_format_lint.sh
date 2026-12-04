#!/usr/bin/env bash
# PostToolUse hook: formats and lints a GDScript file right after Claude edits it.
# Reads the hook JSON from stdin. Exit code 2 sends lint problems back to Claude.
set -uo pipefail

input="$(cat)"
file_path="$(printf '%s' "${input}" | python3 -c \
  'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' \
  2>/dev/null)"

[[ "${file_path}" == *.gd ]] || exit 0
[[ "${file_path}" == */addons/* ]] && exit 0
[[ -f "${file_path}" ]] || exit 0

if ! command -v gdformat > /dev/null 2>&1; then
  echo "gdtoolkit not installed (pip install 'gdtoolkit==4.*'); skipping format/lint." >&2
  exit 0
fi

gdformat "${file_path}" > /dev/null 2>&1
if ! lint_output="$(cd "${CLAUDE_PROJECT_DIR:-.}" && gdlint "${file_path}" 2>&1)"; then
  echo "gdlint found problems in ${file_path}:" >&2
  echo "${lint_output}" >&2
  exit 2
fi
exit 0
