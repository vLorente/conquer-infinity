#!/usr/bin/env bash
# Exports the game data pack (no export templates needed) and checks that every wired
# .aseprite file made it in as imported art. On machines without Aseprite the art comes
# from the Aseprite Wizard bake files, so this catches a release that would ship without it.
# Usage: GODOT_BIN=... tools/ci/check_packed_art.sh
set -euo pipefail

PACK="build/art_check.pck"
mkdir -p build
"${GODOT_BIN}" --headless --path . --export-pack "Linux" "${PACK}" > /dev/null 2>&1 || true
if [[ ! -s "${PACK}" ]]; then
  echo "::error::Data pack export failed: ${PACK} is missing or empty."
  exit 1
fi

missing=0
wired=0
while IFS= read -r source; do
  if grep -q 'importer="aseprite_wizard.plugin.noop"' "${source}.import" 2> /dev/null; then
    continue
  fi
  wired=$((wired + 1))
  name="$(basename "${source}")"
  if ! grep -a -q "imported/${name}-[0-9a-f]*\.res" "${PACK}"; then
    echo "::error::${source} is not in the exported pack."
    missing=$((missing + 1))
  fi
done < <(find assets -name '*.aseprite' | sort)

if grep -a -q "ase_bake\.res" "${PACK}"; then
  echo "::error::Bake files leaked into the pack. Check exclude_filter in export_presets.cfg."
  exit 1
fi

echo "Packed art: $((wired - missing)) of ${wired} wired Aseprite files."
exit $((missing > 0))
