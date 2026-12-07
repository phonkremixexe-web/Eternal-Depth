# Marco 0.48 — Infraestrutura de assets (Fases 0–5 e 7 do plano)

Objetivo: deixar o jogo pronto para receber os packs gratuitos analisados em
[ASSETS_REPORT.md](ASSETS_REPORT.md), com as Fases 0, 1, 2, 3, 5 e 7 entregues e
testeável. Os assets não instalados ficam registrados em `data/assets_manifest.json`
com `status=planned`.

## Entregas

### Fase 0 — Fundação e licenças
- `data/assets_manifest.json`: 15 packs (3 `imported`, 12 `planned`) com autor, licença,
  URL, exigência de crédito, caminhos e observações.
  - `imported`: `smallscaleint_8dir`, `dotplays_pixel_burst`, `northleaf_impact`.
  - `planned`: `scrappy_pixel_burst`, `frakassets_magic`, `jasontomlee_slashfx`,
    `binbun_transitions`, `synapse_portal`, `skulitom_fx_sounds`,
    `hormelz_knight`, `bitcrawl`, `sova_topdown`, `kbpixelart_npcs`, `dwarf_lands`,
    `demon_door`.
- `tools/build_credits.gd` + `.tscn`: gera `docs/CREDITS.md` a partir do manifest;
  `-- --check` compara sem escrever (usado pelo gate).
- `docs/CREDITS.md` gerado, com seções de packs em uso, atribuições obrigatórias e
  planejados.
- Pastas `assets/vfx`, `assets/props`, `assets/audio/sfx`, `assets/audio/music`,
  `assets/characters/npcs`, `assets/characters/bosses`, `assets/tilesets/dungeon` com README.
- `tools/backup.sh <rótulo>`: snapshot com sufixo (`snapshot_..._fase0-manifest`).
- Smoke: manifest válido, licenças aceitas (`cc0`, `cc-by`, `custom-commercial`, `engine`),
  caminhos existentes, cobertura de toda subpasta de `assets/` e créditos obrigatórios presentes.

### Fase 1 — `Fx` (VFX one-shot)
- `scripts/effects/fx_definition.gd` (`FxDefinition`) e autoload `Fx`
  (`scripts/autoload/fx_director.gd`): definições em `resources/fx/*.tres`, pool de 32,
  no-op quando não há arte, contador de pedidos e `release_all()`.
- Ganchos: `slash_arc` (golpe do herói), `hit_spark` (inimigo), `hurt_flash` (herói),
  `shield_break`, `death_burst`, `magic_impact` (projétil na parede e no alvo).
- Sem `.tres` em `resources/fx/`, o jogo mantém exatamente o desenho procedural atual.

### Fase 2 — Áudio real com fallback
- `AudioDirector.CUE_PATHS`: procura `.ogg`/`.wav` por cue e mantém a síntese quando não existe.
- `play_music(track, fade)` com crossfade, loop e fallback para o drone; troca para `boss`
  ao gerar o chefe e volta para `explore` na geração do andar.

### Fase 3 — Personagens
- `CharacterClassData.sprite_set` (opcional) tem prioridade sobre `sprite_folder`.
- `BalanceData` aceita `sprite_id` por arquétipo; `sprite_id` inválido cai na escolha por
  índice (compatível com saves e com o comportamento antigo).
- Chefe usa `assets/characters/bosses/` quando existir, senão o último inimigo.
- `DungeonNpc` (`scripts/world/npc.gd`): idle 8 direções, sem colisão, `interact()` reservado;
  a sala inicial instancia até 2 quando há pack em `assets/characters/npcs`.
- `tools/inspect_sprite_pack.gd/.tscn`: informa frame sugerido e número de frames por folha.

### Fase 4a — Props
- `PropPlacement` (`scripts/world/prop_placement.gd`): props determinísticos pela seed,
  longe do centro da sala (64 px) e de portas (56 px), dentro da margem de 40 px.
- Sem PNGs em `assets/props/`, nada é instanciado.

### Fase 5 — Transição
- Autoload `Transition` (`scripts/autoload/transition.gd`): fade de descida entre andares,
  flash de morte e API `fade_to_scene()`; funciona sem shader em `gl_compatibility`.
- `descend()` usa o fade em vez de trocar a cena secamente (testes seguem sem trocar cena).

### Fase 7 — Créditos no jogo
- `AssetCredits` lê o manifest; o menu de pausa ganhou a seção "Créditos".
- `tools/verify.sh` falha quando `docs/CREDITS.md` está desatualizado (`CREDITS CHECK OK`).

## Validação

- `tools/verify.sh`: `GATE_EXIT:0`, `SMOKE RESULT: PASS`, **408 verificações, 0 falhas**;
  piso `MIN_CHECKS = 402`.
- `capture_ui.tscn`: pausa com o botão/seção de créditos sem cortes.
- `inspect_sprite_pack` conferido em `assets/characters/enemies/1_thug` (512×512, frame 64,
  8 frames).
- `snapshot_..._fase0-manifest` / snapshots rotulados por fase.

## Arte pendente (downloads necessários)

| Fase | Falta | Efeito |
| --- | --- | --- |
| 1 | packs de VFX em `assets/vfx/` + `.tres` | efeitos continuam procedurais |
| 2 | OGG/WAV em `assets/audio/{sfx,music}/` | áudio continua sintetizado |
| 3 | folhas em `characters/npcs`, `bosses`, novos inimigos | NPCs/chefe usam o que já existe |
| 4a | PNGs em `assets/props/` | nenhum prop é colocado |
| 4b | tileset em `assets/tilesets/dungeon/` | piso/paredes seguem em `_draw` |
| 6 | arte do chefe/status | conteúdo novo não entra |

Download no itch.io exige sessão/conta; depois de baixar, o fluxo é: registrar no manifest,
copiar para a pasta do pack, importar no Godot, criar os `.tres`/`SpriteFrames`, rodar
`build_credits`, `verify.sh` e as capturas da fase.

## Limitações

- `data/assets_manifest.json` e `docs/CREDITS.md` são a fonte única; editar só um dos dois
  (ou esquecer o `build_credits`) faz o gate falhar de propósito.
- `AssetCredits` lê JSON via `FileAccess`; no export, inclua `data/*.json` nos filtros de
  arquivos não-recurso do preset.
- A transição usa `ColorRect`; o shader CC0 da Binbun pode substituir o visual sem mudar a API.
- Packs marcados `planned` ainda não foram baixados; a partir desse estado podem ser
  instalados sem quebrar o gate, bastando atualizar paths, licenças e `docs/CREDITS.md`.
