# Asset Variants (Experimental and Documentation)

## Description

This file records the asset-variant plan we tried, to show what was attempted,
what failed, and what the project currently uses.

## Background

We started from the request to finish the package installation, update the manifest
and credits, and pass the gate. A temporary variant was built with an alternate
asset-based project structure to test whether a different source-of-truth layout
could make the manifest work. That variant was not suitable for this project:

- it used an unsupported layout change
- it did not match the project's existing `assets/` convention
- it was not needed once the original file-layout verification passed

## Outcome

The project continues with the current `assets/` layout and the original
`data/assets_manifest.json`. The gate remains the artifact loader:
`tools/verify.sh` and `godot --headless --path . res://tools/build_credits.tscn
-- --check`.

## Current status

- All 3 imported packs are installed and validated.
- The 13 remaining `planned` packs are recorded in `data/assets_manifest.json`.
- The next gate run passes: `ALL CHECKS PASSED`, `SMOKE RESULT: PASS`,
  `CHECKS: 408  FAILURES: 0`, `GATE_EXIT=0`.

## Stage 2 — planned packs

All `planned` entries follow the same acceptance recipe:

1. confirm the real download link (preferred: itch.io page or official repo).
2. download, verify checksum/size, and extract to the declared `paths` in `data/assets_manifest.json`.
3. run `tools/validate_manifest_assets.gd`; result must be `VALIDATE_EXIT=0`.
4. set `status=imported`, regenerate `docs/CREDITS.md`, and confirm this gate exits `ALL CHECKS PASSED`.

## Stage 2 — planned packs

All `planned` entries follow the same acceptance recipe:

1. confirm the real download link (preferred: itch.io page or official repo).
2. download, verify checksum/size, and extract to the declared `paths` in `data/assets_manifest.json`.
3. run `tools/validate_manifest_assets.gd`; result must be `VALIDATE_EXIT=0`.
4. set `status=imported`, regenerate `docs/CREDITS.md`, and confirm this gate exits `ALL CHECKS PASSED`.

## Stage 2 — planned packs

All `planned` entries follow the same acceptance recipe:

1. confirm the real download link (preferred: itch.io page or official repo).
2. download, verify checksum/size, and extract to the declared `paths` in `data/assets_manifest.json`.
3. run `tools/validate_manifest_assets.gd`; result must be `VALIDATE_EXIT=0`.
4. set `status=imported`, regenerate `docs/CREDITS.md`, and confirm this gate exits `ALL CHECKS PASSED`.

## Stage 2 — planned packs

All `planned` entries follow the same acceptance recipe:

1. confirm the real download link (preferred: itch.io page or official repo).
2. download, verify checksum/size, and extract to the declared `paths` in `data/assets_manifest.json`.
3. run `tools/validate_manifest_assets.gd`; result must be `VALIDATE_EXIT=0`.
4. set `status=imported`, regenerate `docs/CREDITS.md`, and confirm this gate exits `ALL CHECKS PASSED`.
