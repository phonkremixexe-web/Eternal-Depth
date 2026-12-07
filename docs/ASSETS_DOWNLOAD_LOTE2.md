# Download e importação — lote 2

Os packs **gratuitos** são baixados na sua conta itch.io. Packs pagos (Atomic PLUS,
HD Pack completo, Brackeys, Crusenho completo, Devkidd Fire 2, Hormelz, Xzany NPC)
**não serão adquiridos** — o código usa apenas free tiers e arte já importada,
com fallback quando um pack não está presente.

## 1. Áudio (TomMusic + Chequered Ink)

Destino: `assets/audio/sfx/<cue>.ogg` **ou** `.wav` (o `AudioDirector` tenta OGG e
depois WAV). Um arquivo por cue:

| Cue | Fonte sugerida |
| --- | --- |
| `slash` | TomMusic — espada/arco |
| `hit` | TomMusic — impacto físico |
| `death` | TomMusic — morte de criatura |
| `chest` | TomMusic — baú |
| `door` | TomMusic — porta de madeira/pedra |
| `trap` | Chequered Ink — mecanismo/ metal |
| `altar` | TomMusic — magia/encantamento |
| `boss` | TomMusic — rugido/monstro |
| `level` | Chequered Ink — fanfarra curta |
| `secret` | Chequered Ink — pedra/ruído baixo |
| `ui_click` | Chequered Ink — clique de UI |
| `equip` | Chequered Ink — metal curto |

Ambiente: `assets/audio/music/ambient.ogg` (loop de 30–60 s do TomMusic).
Música de verdade continua fora deste lote (Skulitom).

## 2. Ícones (jfranci + Glionox)

16×16, fundo transparente. Nomes exigidos por `scripts/data/icon_library.gd`:

- `assets/ui/icons/skills/`: `escudo.png`, `bota.png`, `coracao.png`, `espada.png`,
  `veneno.png`, `arco.png`, `armadilha.png`, `fogo.png`.
- `assets/ui/icons/items/`: `weapon_sword.png`, `weapon_axe.png`,
  `weapon_dagger.png`, `weapon_bow.png`, `weapon_staff.png`, `armor.png`,
  `amulet.png`, `ring.png`, `potion.png`, `key.png`, `book.png`.

Depois de copiar, rode `godot --headless --path . --import` para o Godot enxergar os PNGs.

## 3. UI (Crusenho TravelBook)

Destino: `assets/ui/crusenho/travelbook/` com `panel.png`, `panel_dark.png`,
`button.png`, `button_hover.png` (32×32, 9-slice de 8 px). O `UiSkin` troca o
`StyleBoxFlat` pelo `StyleBoxTexture` sozinho quando os quatro existem.

## 4. VFX (Pimen + Devkidd + Brackeys)

- `assets/vfx/pimen_fire/` e `assets/vfx/pimen_water/`: spritesheets 2D.
- `assets/vfx/devkidd_fire_1/`: chamas para tocha/altar (free tier).
- `assets/vfx/devkidd_fire_2/`: **não adquirido** (pago).
- `assets/vfx/brackeys/`: **não adquirido** (pago).

Cada spritesheet vira um `SpriteFrames` e depois um `FxDefinition` em
`resources/fx/`. Os ids já usados pelo código: `slash_arc`, `hurt_flash`,
`shield_break`, `hit_spark`, `death_burst`, `magic_impact` (os três primeiros já
têm definição com arte do pack atual).

## 5. Personagens (HD Pack 1 + Hormelz + Xzany)

- `assets/characters/enemies/hd/<personagem>/` e
  `assets/characters/bosses/hd/<personagem>/` com as folhas 128×128
  (`Idle.png`, `Walk.png`, `Attack1.png`, `Die.png`...).
  O `sprite_id` do balanceamento aceita caminho aninhado (`hd/hd_archer`).
- `assets/characters/npcs/hormelz_knight/` com as folhas 256×256. A ordem de
  linhas dele é `s, sw, w, nw, n, ne, e, se`; passe um `CharacterSpriteSet`
  próprio (o `DungeonNpc.setup()` agora aceita).
- `assets/characters/npcs/xzany/*.png`: pose única; use `DungeonNpc.setup_static()`.

Packs de personagens pagos (HD Pack, Hormelz, Xzany) **não serão adquiridos**.
Usar arte já importada (SmallScaleInt base, Northleaf).

## 6. Cenário (Atomic Realm)

- `assets/tilesets/dungeon/atomic/` com o atlas de piso/parede 16×16.
- `assets/props/atomic/` com props e baús.

A Onda 6 (piso em `TileMapLayer`) foi implementada com o atlas free (4 tilesets 16×16).
Props e chefes do tier PLUS **não estarão disponíveis** (pack não adquirido).
Sem props, `_draw` continua para portas, altares, baús, escadas e drops.

## 7. Depois de copiar

```bash
export GODOT_BIN=/c/Users/PC/tools/godot/Godot_v4.7.2-stable_win64_console.exe
"$GODOT_BIN" --headless --path . --import
bash tools/verify.sh
```

E marque o pack como `imported` em `data/assets_manifest.json` com os `paths`
reais (o smoke exige que toda subpasta de `assets/` esteja coberta).
