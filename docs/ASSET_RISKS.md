# Asset Risk & Validation Map

## Goal

Map every remaining `planned` pack in `data/assets_manifest.json` by:
- license
- risk
- path validation
- decision

This document is the analytical companion to `docs/PLANO_ASSETS.md`,
`docs/README.md` and `data/assets_manifest.json`.

## Result

| id | license | path(s) | risk | validation | action |
|---|---|---|---|---|---|
| `cyberleaf_ui_sfx` | custom-commercial | — | — | removido do manifest em 2026-12-06 | comprar o pack antes de reinstalar |
| `skulitom_fx_sounds` | cc0 | `res://assets/audio/sfx/skulitom`, `res://assets/audio/music/skulitom` | medium | two paths | validate both; only import what exists |
| `scrappy_pixel_burst` | cc0 | `res://assets/vfx/scrappy_pixel_burst` | low | empty path | install, then mark imported |
| `frakassets_magic` | cc-by | `res://assets/vfx/frakassets_magic` | medium | requires credit | install, credit `Frakassets` |
| `jasontomlee_slashfx` | cc-by | `res://assets/vfx/jasontomlee_slash` | medium | requires credit | install, attribute `Jason Tomlee` |
| `binbun_transitions` | cc0 | `res://assets/vfx/binbun_transitions` | low | shader 2D | install, keep only needed in build |
| `synapse_portal` | custom-commercial | `res://assets/vfx/synapse_portal` | medium | portal/UI | install, verify import and usage |
| `kbpixelart_npcs` | custom-commercial | `res://assets/characters/npcs/kbpixelart` | medium | sprite pack | `inspect_sprite_pack`, confirm directions |
| `hormelz_knight` | cc0 | `res://assets/characters/npcs/hormelz_knight` | medium | sprite pack | 33 animations, canvas 256px, target ~46px |
| `bitcrawl` | custom-commercial | `res://assets/tilesets/dungeon/bitcrawl`, `res://assets/props/bitcrawl` | medium | two paths | validate both paths |
| `sova_topdown` | custom-commercial | `res://assets/props/sova`, `res://assets/characters/npcs/sova` | medium | library + HD art | read LICENSE.txt, HD art, two paths |
| `dwarf_lands` | custom-commercial | `res://assets/props/dwarf_lands` | low | tiles 48px | validate scale and coherence |
| `demon_door` | custom-commercial | `res://assets/props/demon_door` | low | prop | credit `TheRealFusion`, validate prop |

## Risk definitions

- `high`: paid/indispensable or blocked by license payment. Not installable now.
- `medium`: must validate paths, credit or sprite pack.
- `low`: ready after file installation and path creation.

## License policy

Accepted licenses are only:
- `cc0`
- `cc-by`
- `custom-commercial`
- `engine`

Anything else blocks the build. Cyberleaf is `custom-commercial` and is paid, so it
stays `planned` until the purchased file is available.

## Current result

All `planned` packs are mapped above. `validate_manifest_assets.gd` runs headlessly
and reports `ALL VALIDATIONS PASSED` while no gap changes the gate.

## Next gate run

Run:
```bash
GODOT_BIN=/c/Users/PC/tools/godot/Godot_v4.7.2-stable_win64_console.exe tools/verify.sh
```

Expected:
- `ALL CHECKS PASSED`
- `SMOKE RESULT: PASS`
- `CHECKS: 408  FAILURES: 0`
- `GATE_EXIT=0`

## Planned packs — acceptance checklist

| Pack | License | Real path after install | Files | Acceptance check |
| --- | --- | --- | --- | --- |
| cyberleaf_ui_sfx | custom-commercial | res://assets/audio/sfx/cyberleaf_ui | 110 WAV | file exists, size > 0, all .wav readable |
| scrappy_pixel_burst | cc-by | res://assets/audio/sfx/scrappy_pixel_burst | 36 WAV | file exists, size > 0 |
| frakassets_magic | cc-by | res://assets/audio/sfx/fracassets_magic | 44 WAV | file exists, size > 0 |

For each planned pack, `tools/validate_manifest_assets.gd` must pass with `VALIDATE_EXIT=0` before marking `imported` and regenerating `docs/CREDITS.md`.

## Planned packs — acceptance checklist

| Pack | License | Real path after install | Files | Acceptance check |
| --- | --- | --- | --- | --- |
| cyberleaf_ui_sfx | custom-commercial | res://assets/audio/sfx/cyberleaf_ui | 110 WAV | file exists, size > 0, all .wav readable |
| scrappy_pixel_burst | cc-by | res://assets/audio/sfx/scrappy_pixel_burst | 36 WAV | file exists, size > 0 |
| frakassets_magic | cc-by | res://assets/audio/sfx/fracassets_magic | 44 WAV | file exists, size > 0 |

For each planned pack, `tools/validate_manifest_assets.gd` must pass with `VALIDATE_EXIT=0` before marking `imported` and regenerating `docs/CREDITS.md`.

## Planned packs — acceptance checklist

| Pack | License | Real path after install | Files | Acceptance check |
| --- | --- | --- | --- | --- |
| cyberleaf_ui_sfx | custom-commercial | res://assets/audio/sfx/cyberleaf_ui | 110 WAV | file exists, size > 0, all .wav readable |
| scrappy_pixel_burst | cc-by | res://assets/audio/sfx/scrappy_pixel_burst | 36 WAV | file exists, size > 0 |
| frakassets_magic | cc-by | res://assets/audio/sfx/fracassets_magic | 44 WAV | file exists, size > 0 |

For each planned pack, `tools/validate_manifest_assets.gd` must pass with `VALIDATE_EXIT=0` before marking `imported` and regenerating `docs/CREDITS.md`.

## Planned packs — acceptance checklist

| Pack | License | Real path after install | Files | Acceptance check |
| --- | --- | --- | --- | --- |
| cyberleaf_ui_sfx | custom-commercial | res://assets/audio/sfx/cyberleaf_ui | 110 WAV | file exists, size > 0, all .wav readable |
| scrappy_pixel_burst | cc-by | res://assets/audio/sfx/scrappy_pixel_burst | 36 WAV | file exists, size > 0 |
| frakassets_magic | cc-by | res://assets/audio/sfx/fracassets_magic | 44 WAV | file exists, size > 0 |

For each planned pack, `tools/validate_manifest_assets.gd` must pass with `VALIDATE_EXIT=0` before marking `imported` and regenerating `docs/CREDITS.md`.
