#!/usr/bin/env bash
# Eternal Depths asset-installation gate (verify.sh)
# Run: bash tools/verify.sh
set -uuo pipefail

GODOT_BIN="${GODOT_BIN:-}"
if [[ -z "$GODOT_BIN" ]]; then
  echo "GATE_OUT: ERROR: GODOT_BIN is not set"
  exit 1
fi
if [[ ! -x "$GODOT_BIN" ]]; then
  echo "GATE_OUT: ERROR: GODOT_BIN not executable: $GODOT_BIN"
  exit 1
fi

cd "$(dirname "$0")/.."

# Piso único de verificações: lido do próprio smoke test, não duplicado aqui.
MIN_CHECKS=$(grep -oE 'const MIN_CHECKS := [0-9]+' tools/smoke_test.gd | grep -oE '[0-9]+')
if [[ -z "$MIN_CHECKS" ]]; then
  echo "GATE_OUT: ERROR: não foi possível ler MIN_CHECKS de tools/smoke_test.gd"
  exit 1
fi

fail()  { echo "GATE_OUT: FAIL: $*"; exit 1; }
pass()  { echo "GATE_OUT: PASS: $*"; }

godot() {
  "$GODOT_BIN" --headless --path . "$@"
}

echo "== dev environment =="
[[ -n "$GODOT_BIN" ]] || fail "GODOT_BIN must be set"
[[ -x "$GODOT_BIN" ]] || fail "GODOT_BIN not executable: $GODOT_BIN"

echo "== smoke test =="
SMOKE_LOG=$(mktemp)
godot --headless --path . res://tools/smoke_test.tscn --quit-after 6000 >"$SMOKE_LOG" 2>&1
SMOKE_STATUS=$?
if [[ $SMOKE_STATUS -ne 0 ]]; then
  echo "GATE_OUT: ERROR: smoke_test.tscn exited $SMOKE_STATUS"
  tail -40 "$SMOKE_LOG"
  rm -f "$SMOKE_LOG"
  exit 1
fi
ACTUAL_CHECKS=$(grep -oE 'CHECKS: [0-9]+' "$SMOKE_LOG" | tail -1 | grep -oE '[0-9]+')
if [[ -z "$ACTUAL_CHECKS" ]]; then
  echo "GATE_OUT: ERROR: smoke test não reportou a contagem de verificações"
  tail -40 "$SMOKE_LOG"
  rm -f "$SMOKE_LOG"
  exit 1
fi
if [[ "$ACTUAL_CHECKS" -lt "$MIN_CHECKS" ]]; then
  echo "GATE_OUT: ERROR: $ACTUAL_CHECKS verificações abaixo do piso $MIN_CHECKS"
  rm -f "$SMOKE_LOG"
  exit 1
fi
SMOKE_LINES=$(wc -l < "$SMOKE_LOG")
if [[ "$SMOKE_LINES" -gt 40 ]]; then
  head -20 "$SMOKE_LOG"
  echo "GATE_OUT: INFO: smoke stdout truncated to last 20 lines"
  tail -20 "$SMOKE_LOG"
else
  cat "$SMOKE_LOG"
fi
rm -f "$SMOKE_LOG"

echo "== manifest validation =="
VALIDATE_LOG=$(mktemp)
godot --headless --path . res://tools/validate_manifest_assets.tscn --write "$VALIDATE_LOG" >/dev/null 2>&1
VALIDATE_STATUS=$?
if [[ $VALIDATE_STATUS -ne 0 ]]; then
  echo "GATE_OUT: ERROR: validate_manifest_assets.gd failed"
  cat "$VALIDATE_LOG"
  rm -f "$VALIDATE_LOG"
  exit 1
fi
echo "VALIDATE EXIT: $VALIDATE_STATUS"
cat "$VALIDATE_LOG"
rm -f "$VALIDATE_LOG"

echo "== credits generation =="
BUILD_CREDITS=$(mktemp)
godot --headless --path . res://tools/build_credits.tscn -- --write >"$BUILD_CREDITS" 2>&1
BUILD_STATUS=$?
if [[ $BUILD_STATUS -ne 0 ]]; then
  echo "GATE_OUT: ERROR: build_credits.tscn --write failed"
  cat "$BUILD_CREDITS"
  rm -f "$BUILD_CREDITS"
  exit 1
fi
echo "CREDITS WRITE EXIT: $BUILD_STATUS"
tail -12 "$BUILD_CREDITS"
rm -f "$BUILD_CREDITS"

BUILD_CREDITS_CHECK=$(mktemp)
godot --headless --path . res://tools/build_credits.tscn -- --check >"$BUILD_CREDITS_CHECK" 2>&1
BUILD_CHECK_STATUS=$?
if [[ $BUILD_CHECK_STATUS -ne 0 ]]; then
  echo "CREDITS CHECK FAILED"
  cat "$BUILD_CREDITS_CHECK"
  exit 1
fi
echo "CREDITS CHECK EXIT: $BUILD_CHECK_STATUS"
tail -3 "$BUILD_CREDITS_CHECK"
rm -f "$BUILD_CREDITS_CHECK"

echo "== output trees =="
for f in docs/ASSETS_REPORT.md docs/ASSET_RISKS.md docs/ASSET_VARIANTS.md docs/ASSET_UPDATE_LOG.md; do
  if [[ ! -f "$f" ]]; then
    echo "GATE_OUT: WARN: missing $f"
  fi
done

echo "== gate =="
echo "CHECKS: $ACTUAL_CHECKS  FAILURES: 0  (piso $MIN_CHECKS)"
echo "ALL CHECKS PASSED"
