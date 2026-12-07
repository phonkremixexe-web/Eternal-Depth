#!/usr/bin/env bash
# Exporta o build Windows usando o preset "Windows Desktop" de export_presets.cfg.
# Requer os templates de exportação instalados no Godot 4.7.2.
# Uso: GODOT_BIN=/c/.../Godot_v4.7.2-stable_win64_console.exe tools/export_build.sh
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -z "${GODOT_BIN:-}" ]]; then
  echo "BUILD: GODOT_BIN não definido (ex.: /c/Users/PC/tools/godot/Godot_v4.7.2-stable_win64_console.exe)" >&2
  exit 1
fi

if ! command -v "$GODOT_BIN" >/dev/null 2>&1 && [[ ! -x "$GODOT_BIN" ]]; then
  echo "BUILD: GODOT_BIN não é executável: $GODOT_BIN" >&2
  exit 1
fi

mkdir -p build
"$GODOT_BIN" --headless --path . --export-release "Windows Desktop" build/eternal_depths.exe "$@"
echo "BUILD OK: build/eternal_depths.exe"
