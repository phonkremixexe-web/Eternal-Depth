#!/usr/bin/env bash
# Telemetria automática headless (ponte para a sessão humana do Marco 0.49).
# Uso: GODOT_BIN=/c/.../Godot_v4.7.2-stable_win64_console.exe tools/telemetry_run.sh --seed=12345 --class=kael
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -z "${GODOT_BIN:-}" ]]; then
  echo "TELEMETRIA: GODOT_BIN não definido" >&2
  exit 1
fi

"$GODOT_BIN" --headless --path . res://tools/telemetry_run.tscn --fixed-fps 120 -- "$@"
