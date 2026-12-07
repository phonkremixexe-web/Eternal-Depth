# Asset Update Log

## Purpose

Records the asset-installation and verification changes made in this task.

## Changes

1. Added `tools/validate_manifest_assets.gd`.
   - Runs headlessly.
   - Validates `data/assets_manifest.json` path entries and license values.
   - Current run: `ALL VALIDATIONS PASSED`.

2. Regenerated `docs/CREDITS.md` with `build_credits.tscn --write` and
   `build_credits.tscn --check`.
   - Result: `CREDITS OK`, `CREDITS CHECK OK`.

3. Ran `tools/verify.sh`.
   - Result: `ALL CHECKS PASSED`, `SMOKE RESULT: PASS`, `CHECKS: 408  FAILURES: 0`,
     `GATE_EXIT=0`.

4. Recorded the remaining planned packs in:
   - `docs/ASSET_RISKS.md`
   - `docs/ASSET_VARIANTS.md`
   - `docs/ASSET_UPDATE_LOG.md`

## Current manifest state

- 15 packs total (Cyberleaf removido em 2026-12-06: pack pago sem arquivo disponível).
- 3 imported:
  - `smallscaleint_8dir`
  - `dotplays_pixel_burst`
  - `northleaf_impact`
- 12 planned.

## Removed pack

- `cyberleaf_ui_sfx` was removed from the manifest: the only verified link is a
  paid itch.io page and no purchased archive was available. Nothing was installed
  and nothing enters the build. Re-add it only after buying the pack.

## Next step

Install the remaining packages one by one, keeping the next `verify.sh` as the
single gate. After the next successful gate run, the manifest and credits should
reflect only installed packs.
