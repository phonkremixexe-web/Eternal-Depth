# Eternal Depths — Docs de assets

Documentação dos packs de terceiros, licenças e estado da instalação atuais.

## State rápido

- `data/assets_manifest.json`: 15 packs —
  **3 `imported`** (`smallscaleint_8dir`, `dotplays_pixel_burst`, `northleaf_impact`)
  e **12 `planned`** (ainda a aguardar download/instalação). O `cyberleaf_ui_sfx` saiu do
  manifest: o pack é pago e não há arquivo obtido.
- `docs/CREDITS.md`: gerado por `tools/build_credits.gd` a partir do manifest; verificado
  no gate com `CREDITS CHECK OK`.
- Doc de análise dos 84 links: `docs/ASSETS_REPORT.md`.

## Estado dos packs principais

| Pack | Autor | Licença | Status |
| --- | --- | --- | --- |
| 8 Directional Top-Down Character Pack | SmallScaleInt | custom-commercial | `imported` |
| Pixel Burst VFX | Dotplays | custom-commercial | `imported` |
| Free Pixel VFX Explosion Hit Spark | Northleaf Studio | custom-commercial | `imported` |
| Pixel Burst FX Lite | Scrappy Studio | cc0 | `planned` |
| Free Magic Effects | Frakassets | cc-by | `planned` |
| SlashFX | Jason Tomlee | cc-by | `planned` |
| Godot Modular Transitions | Binbun3D | cc0 | `planned` |
| Pixel Portal FX Pack (free) | Synapse Forge | custom-commercial | `planned` |
| Free Pixel FX and Sounds for Jams | Skulitom | cc0 | `planned` |
| 8 Directional Knight | Hormelz | cc0 | `planned` |
| Bitcrawl Free Pixelart Assets | aamatniekss | custom-commercial | `planned` |
| Free Top Down Asset Pack | Sova Digital | custom-commercial | `planned` |
| Medieval NPC Pack (P1 + P2) | KBPixelArt | custom-commercial | `planned` |
| Dwarf Lands | KBPixelArt | custom-commercial | `planned` |
| Demon Door | jitsukoan | custom-commercial | `planned` |

## Licenças aceitas

O gate (`tools/verify.sh`) recusa licenças fora do conjunto:

- `cc0`
- `cc-by`
- `custom-commercial`
- `engine`

Qualquer outra licença faz o build falhar de propósito.

## Como instalar um pack novo

1. Baixe o pack da loja licenciada (geralmente itch.io ou OpenGameArt).
2. Registre a entrada em `data/assets_manifest.json` (id, autor, licença, url, `status`,
   `paths`, `requires_credit`, `modified`, `notes`).
3. Copie os arquivos para a pasta indicada por `paths` (sempre com uma subpasta por pack).
4. Importe no Godot e, se houver, crie os `.tres`/SpriteFrames.
5. Roda `tools/build_credits.gd --write` e `tools/build_credits.gd --check`.
6. Roda `tools/verify.sh` e confirme `GATE_EXIT:0`.

## Geração de créditos

```
# Gera docs/CREDITS.md com base no manifest.
godot --headless --path . res://tools/build_credits.tscn -- --write

# Verifica se docs/CREDITS.md bate exatamente com o manifest.
godot --headless --path . res://tools/build_credits.tscn -- --check
```

## Limitações atuais

- Apenas **3 packs** estão instalados; os 13 demais são `planned` e não entram no jogo.
- O áudio é sintetizado em código; arquivos `.ogg`/`.wav` reais vêm em Fase 2.
- Personagens/NPC/chefe usam o sprite do herói presente; packs de personagens vêm em Fase 3.
- O TileMapLayer está parado por falta de tileset (Fase 4b).
- A dificuldade só afeta inimigos gerados depois da escolha de personagem.
