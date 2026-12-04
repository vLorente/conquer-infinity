#!/usr/bin/env bash
# Downloads the pinned Godot version (and optionally its export templates).
# Usage: tools/ci/install_godot.sh [--with-templates]
# Exposes GODOT_BIN through $GITHUB_ENV when running in GitHub Actions.
set -euo pipefail

GODOT_VERSION="${GODOT_VERSION:-4.7.1}"
BASE_URL="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-stable"
INSTALL_DIR="${HOME}/godot"
BIN_NAME="Godot_v${GODOT_VERSION}-stable_linux.x86_64"

mkdir -p "${INSTALL_DIR}"
curl -sSfL -o "${INSTALL_DIR}/godot.zip" "${BASE_URL}/${BIN_NAME}.zip"
unzip -oq "${INSTALL_DIR}/godot.zip" -d "${INSTALL_DIR}"
chmod +x "${INSTALL_DIR}/${BIN_NAME}"
GODOT_BIN="${INSTALL_DIR}/${BIN_NAME}"
"${GODOT_BIN}" --version

if [[ "${1:-}" == "--with-templates" ]]; then
  TEMPLATES_DIR="${HOME}/.local/share/godot/export_templates/${GODOT_VERSION}.stable"
  mkdir -p "${TEMPLATES_DIR}"
  curl -sSfL -o "${INSTALL_DIR}/templates.tpz" \
    "${BASE_URL}/Godot_v${GODOT_VERSION}-stable_export_templates.tpz"
  unzip -oq "${INSTALL_DIR}/templates.tpz" -d "${INSTALL_DIR}/templates"
  cp -r "${INSTALL_DIR}/templates/templates/." "${TEMPLATES_DIR}/"
fi

if [[ -n "${GITHUB_ENV:-}" ]]; then
  echo "GODOT_BIN=${GODOT_BIN}" >> "${GITHUB_ENV}"
fi
echo "GODOT_BIN=${GODOT_BIN}"
