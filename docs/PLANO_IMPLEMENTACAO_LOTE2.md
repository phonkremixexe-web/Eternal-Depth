# Plano de implementação — lote 2 de assets

Plano de execução para o que é **compatível** do [relatório do lote 2](ASSETS_REPORT_LOTE2.md):
16 packs adotados + o pack já importado como base. O que é incompatível com o pipeline
(4 direções, side-view, 3D, isométrico) fica fora, e o que é compatível mas redundante ou
depende de licença fica em espera com gatilho definido.

Estado de partida: `CHECKS: 488`, piso `MIN_CHECKS = 487`, gate verde em
`GODOT_BIN=/c/Users/PC/tools/godot/Godot_v4.7.2-stable_win64_console.exe tools/verify.sh`.

## 1. Escopo

### 1.1 Adotados nesta leva (apenas packs gratuitos)

> **Nota:** packs pagos (Atomic Realm PLUS, Devkidd Fire 2, Brackeys VFX Bundle, Crusenho completo,
> HD Pack 1, Hormelz, Xzany NPC) **não serão adquiridos**. O plano usa apenas packs gratuitos
> (free tiers) e arte já importada. Os itens abaixo marcados como "pago" estão descartados.

| Categoria | Packs | Papel |
| --- | --- | --- |
| Áudio | TomMusic 200 SFX, Chequered Ink 400+ Sounds, SquigglyFish (só os 30 WAV) | 10 cues + ambiente + cliques de UI |
| Ícones | jfranciPX 90 ícones, Glionox 1244 itens | Árvore de habilidades e inventário |
| UI | Crusenho Complete UI Book (free tier / TravelBook Lite) | Painéis 9-slice da HUD, ficha, pausa e resumo |
| UI (descartado) | Crusenho pack completo (US$ 3,51) | **Não adquirido** — free tier suficiente |
| VFX | Pimen Fire 02, Pimen Water 02, Devkidd Fire 1 | Fogo, água, projétil e tocha (free tiers) |
| VFX (descartado) | Devkidd Fire 2, Brackeys VFX Bundle | Variações de cor e flipbooks — **não adquiridos** |
| Personagens | (nenhum pack pago) | Usar arte já importada (SmallScaleInt base, Northleaf) |
| Personagens (descartado) | SmallScaleInt HD Pack 1, Hormelz Knight, Xzany NPC Pack | **Não adquiridos** |
| Cenário | Atomic Realm Mini Dungeon (free tier) | Piso em `TileMapLayer` (4 tilesets 16×16); props/chefes não disponíveis no free tier |
| Extra | Wenrexa Magic Cursors (cc0) | Cursor de mira (opcional, 1 arquivo) |

### 1.2 Em espera (compatíveis, mas fora desta leva)

| Pack | Gatilho para entrar |
| --- | --- |
| ansimuz Magic 9 | Autor confirmar licença por escrito |
| Duelyst | Licença do repositório confirmada **e** decisão de adotar retratos |
| Sscary Adventurer | Suporte a 6 direções (Onda 5.5, opcional) |
| Character Creator Modern | Guarda-roupa de fantasia disponível no tool |
| Foozle RPG UI, Toffeecraft Fantasy/Elegant, zLizard, Gizmo, RhosGFX | Troca de tema decidida; hoje redundantes com Crusenho/Glionox/jfranci |

### 1.3 Fora do pipeline

Xzany Adventurer (4 direções, 22×34), Szadiart (side-view), Max Parata (3D FBX),
Binbun Status FX (3D), Aquanoctis (isométrico), Wenrexa UI Kit #4 (HD sci-fi).
A página de tag do itch.io é fonte de busca, não pack.

## 2. Decisões de arquitetura

1. **Uma UI só.** Crusenho é a base (32×32, 9-slice, tema de livro); nada de misturar
   quatro kits. `UiSkin` centraliza os `StyleBoxTexture` e cai em `StyleBoxFlat` quando o
   pack não estiver instalado.
2. **Ícone não vai para o save.** `ItemData` não ganha campo persistido: `ItemIcons.icon_for(item)`
   resolve por palavra-chave + slot em tempo de exibição. Save continua na versão 2.
3. **Áudio por arquivo, com síntese intacta.** `AudioDirector` passa a registrar quais cues
   vieram de arquivo (`has_asset_stream`); sem arquivo, a síntese atual continua valendo.
4. **Personagem novo = `CharacterSpriteSet`.** Nada de pasta solta: frame 128×128, ordem de
   linhas conferida por `inspect_sprite_pack` e validada em `capture_characters.tscn`.
5. **Tileset é visual.** Colisão continua nos corpos atuais (`WALL_THICKNESS = 18`); o piso
   entra como `TileMapLayer` abaixo do `_draw`, que perde só os preenchimentos de sala/corredor.
6. **Um pack por papel.** Glionox para itens, jfranci para habilidades, Crusenho para UI;
   os concorrentes ficam registrados como alternativas, não instalados.

## 3. Ondas

Cada onda termina com: snapshot `tools/backup.sh lote2-ondaN`, manifest `imported` com paths
reais, `docs/CREDITS.md` regerado, `MIN_CHECKS` elevado, `verify.sh` verde e captura conferida.
Nenhuma onda mexe em balanceamento.

### Onda 0 — Fundação e licenças (0,5 dia)

- `tools/backup.sh lote2-onda0`.
- Registrar os packs gratuitos em `data/assets_manifest.json` como `planned` (id, nome, autor,
  licença, URL, `requires_credit`, paths futuros). Packs pagos não são registrados. Mapeamento: TomMusic/Pimen/Devkidd/
  Crusenho/Glionox/jfranci/Xzany NPC/HD Pack/Atomic = `custom-commercial`;
  Chequered Ink/Brackeys/Wenrexa cursors/SquigglyFish = `cc0`; Hormelz = `cc0` (já existe).
- **Não criar pastas vazias**: o smoke acusa pasta sem path importado. As pastas nascem
  junto com os arquivos, na onda correspondente.
- Testes (+3): manifest tem os 16 ids; toda licença nova é aceita; todo `planned` tem URL.
- Aceite: `VALIDATE EXIT: 0`, gate verde com piso 490.

### Onda 1 — Áudio real (1 dia)

**Arquivos**
- `assets/audio/sfx/{slash,hit,death,chest,door,trap,altar,boss,level,secret}.wav|ogg`
  (TomMusic para fantasia/combate; Chequered Ink para metal, UI e passos).
- `assets/audio/sfx/{ui_click,equip}.wav` (novos cues) e
  `assets/audio/music/ambient.ogg` (loop do TomMusic).
- `scripts/autoload/audio_director.gd`: `asset_streams: Dictionary`,
  `has_asset_stream(cue)`, `_load_asset_streams()` preenchendo o dicionário; `CUE_PATHS`
  ganha `ui_click` e `equip`; `_build_ambient()` tenta o arquivo em loop antes da síntese.
- `scripts/ui/pause_menu.gd` e `character_sheet.gd`: `GameState.play_cue("ui_click")` nos
  botões; equipar/desequipar usa `equip`.
- 30 WAV do SquigglyFish: usar só como variação de impacto/cast se faltar material.

**Testes (+5)**
- Todo cue de `CUE_PATHS` tem stream (arquivo ou síntese).
- `has_asset_stream("slash")` e `has_asset_stream("chest")` verdadeiros após a importação.
- `ambient` em loop; `ui_click` e `equip` existem e tocam.
- Volumes continuam persistindo (`apply_volumes`).

**Aceite:** nenhum aviso de stream ausente no gate; checklist auditivo de 5 itens em
`docs/SESSAO_QA.md`; piso 495. Música continua pendente do Skulitom (não é deste lote).

### Onda 2 — Ícones na ficha e no inventário (1,5 dia)

**Arquivos**
- `assets/ui/icons/skills/` (24 ícones jfranci, 16×16) e `assets/ui/icons/items/`
  (Glionox, subconjunto por slot: arma, armadura, amuleto, anel, poção, chave, livro).
- `scripts/data/skill_data.gd`: `@export var icon: String = ""` (não persistido).
- `scripts/autoload/game_state.gd`: cada nó de `SKILL_TREE` ganha `"icon"` (6 por classe).
- `scripts/data/item_icons.gd` (`class_name ItemIcons`): regras por palavra-chave
  (`sword`/`blade`/`axe`/`bow`/`staff`/`ring`/`amulet`/`armor`/`potion`/`key`), fallback por
  slot, `rarity_border(item)` reaproveitando `ItemData.rarity_color()`.
- `scripts/ui/character_sheet.gd`: `TextureRect` 32×32 (nearest) antes do nome do nó;
  `Aprendida` fica colorida, bloqueada em cinza; linhas de inventário ganham ícone 24×24
  com borda de raridade.
- `tools/capture_sheet.gd`: incluir `--level=20 --skills` na captura de referência.

**Testes (+6)**
- Todo nó de toda classe resolve `icon` e o arquivo existe.
- `ItemIcons.icon_for` devolve textura para os 4 slots e para item sem palavra-chave.
- Item Normal/Mítico usa bordas diferentes; nenhum retorna `null` em 20 itens gerados.

**Aceite:** `screenshots/sheet_skills_l20.png` com ícones legíveis e sem corte; piso 501.

### Onda 3 — UI 9-slice (1,5 dia)

**Arquivos**
- `assets/ui/crusenho/travelbook/` (PNGs do TravelBook Lite; pack completo não será adquirido).
- `scripts/ui/ui_skin.gd` (`class_name UiSkin`): carrega atlas, monta `StyleBoxTexture`
  com margens 9-slice (`panel`, `panel_dark`, `button`, `button_hover`, `bar_bg`, `bar_fill`),
  cache estático, fallback `StyleBoxFlat` quando o PNG não existe.
- Aplicar em `hud.gd` (painel 300×216), `character_sheet.gd` (680×700), `pause_menu.gd`,
  `floor_summary.gd` e `character_select.gd`; `texture_filter = NEAREST` no painel.
- Fonte: manter a padrão. Alagard só entra se a licença da fonte for confirmada.

**Testes (+4)**
- `UiSkin.style("panel")` e `("button")` não nulos; margens de 9-slice > 0.
- Fallback funciona com o diretório ausente (teste com path falso).
- Painéis aplicados continuam com `custom_minimum_size` e layout atuais.

**Aceite:** `pause.png`, `sheet.png`, `floor_summary.png` e `character_select` sem borda
cortada em 1280×720 e em 1600×900; piso 505.

### Onda 4 — VFX 2D (2 dias)

**Lacuna atual:** `player.gd` chama `slash_arc`, `hurt_flash` e `shield_break`, mas só
existem `hit_spark`, `death_burst` e `magic_impact` em `resources/fx/`.

**Arquivos**
- `resources/fx/slash_arc.tres` (Brackeys/CodeManu ou arco próprio),
  `hurt_flash.tres`, `shield_break.tres`, `fire_impact.tres`, `water_bolt.tres`,
  `fire_loop.tres` (Devkidd, para tocha/altar).
- Reaproveitar Pimen Fire 02 em `fire_impact` e Pimen Water 02 em `water_bolt` (projétil +
  impacto); Devkidd 2 nas variações de cor (azul/roxo) para magia.
- `scripts/world/prop_placement.gd`: tochas passam a usar `fire_loop` como `AnimatedSprite2D`
  em vez de PNG estático (quando o pack estiver presente).
- Ajustar `frame_scale`, `offset` e `sound_cue` por definição; nada de cobrir o telegraph.

**Testes (+5)**
- Os 6 ids novos carregam em `Fx.preload_all()`; `has()` verdadeiro.
- `play()` devolve nó ativo e `active_count() <= MAX_ACTIVE`.
- `fire_loop` tem animação em loop; one-shots não loopam.
- Nenhum id usado no código fica sem definição (lista fixa no teste).

**Aceite:** `combat.png`, `aim.png` e `dodge.png` com arco/impacto visíveis e telegraph
legível; piso 510.

### Onda 5 — Personagens (2,5 dias)

**Arquivos**
- `assets/characters/bosses/hd_dark_lord/`, `assets/characters/enemies/hd_archer/`,
  `assets/characters/npcs/hd_knight/` (128×128, 8 direções, folhas do HD Pack 1).
- `resources/characters/sprite_sets/hd_dark_lord.tres`, `hd_archer.tres`, `hd_knight.tres`:
  `frame_size = 128`, `row_directions` conferido por `inspect_sprite_pack`, `target_height`
  72 (chefe), 46 (arqueiro/NPC), `nearest_filter = true`.
- `scripts/data/balance_data.gd` / `default_balance.tres`: `sprite_id` do arquétipo à
  distância aponta para `hd_archer`; `boss_alt` e o chefe padrão ganham `sprite_id`
  opcional (mesmos números, só arte).
- **Seleção de chefe explícita:** hoje `_sprite_folder_for_boss()` pega a última pasta de
  `bosses/` em ordem alfabética. Trocar por `boss_sprite_folder(variant)`: usa
  `sprite_id` do `boss_alt`/`boss`; sem `sprite_id`, mantém o comportamento antigo. Assim a
  Ceifadora continua com o sprite do Survivor e o chefe padrão pode usar `hd_dark_lord`
  sem sobrescrever os dois.
- `assets/characters/npcs/hormelz_knight/` + `CharacterSpriteSet` (~46 px, ordem
  `dir1..dir8` = SO, O, NO, N, NE, L, SE, S — diferente da ordem do SmallScaleInt).
- `scripts/world/npc.gd`: `setup(folder, name, config: CharacterSpriteSet = null)` para
  aceitar a ordem de linhas do Hormelz, e `setup_static(texture_path, name)` com
  `Sprite2D`/`NEAREST` para os 3 NPCs do Xzany (ferreiro, alquimista, encantador).
- `tools/capture_characters.tscn`: incluir as 3 folhas novas lado a lado.

**Testes (+5)**
- Cada `CharacterSpriteSet` novo resolve `idle` e `walk` com 8 direções.
- `boss_sprite_folder` respeita o `sprite_id` da variante e não muda o chefe padrão.
- NPC com `config` próprio anima na ordem certa; NPC estático não quebra `interact()`.
- Nenhuma classe do jogador muda de sprite (Kael/Lyra/Eldrin/Ragnor intactos).

**Aceite:** `characters.png` com pivô nos pés e escala coerente com o herói atual;
chefe novo em `combat.png`; piso 515.

### Onda 5.5 (opcional) — 6 direções do Sscary

- `CharacterSpriteSet.direction_count` + `mirror_horizontal`; `DirectionalSprite` mapeia
  8 setores para a linha mais próxima e espelha o lado oeste.
- Só entra se a Onda 5 estiver verde e a captura mostrar simetria aceitável; caso contrário,
  Sscary continua em espera.

### Onda 6 — Cenário (3,5 dias)

**Arquivos**
- `assets/tilesets/dungeon/atomic/` (atlas de piso/parede 16×16) e
  `assets/props/atomic/` (15 props + baús).
- `scripts/world/floor_painter.gd`: monta `TileSet`/`TileSetAtlasSource` em runtime,
  preenche salas e corredores em células de 16 px com `scale = 2` (32 px no mundo) e
  `texture_filter = NEAREST`; determinístico pela seed; devolve nº de células.
- `scripts/world/dungeon_world.gd`: cria `floor_layer` em `z_index = -10`; `_draw()` pula
  os preenchimentos de sala/corredor quando o piso existe e mantém portas, altares, baús,
  escadas, textos e drops.
- `scripts/world/prop_placement.gd`: `prop_scale` (2×) e âncora no pé; props continuam
  longe do centro e das portas.
- Chefes do pack (aranha, verme, dragão, golem): inspecionar direções; se 8 direções,
  criar variante `boss_alt` só de arte; se 4, ficam como estátua/prop de sala.
- Fase 4b não altera colisão nem o grafo: `rooms`, `corridors`, `wall_rects` e `doors`
  continuam os mesmos.

**Testes (+5)**
- Mesma seed → mesmas células e mesmo nº de props.
- `floor_layer` existe e tem células > 0; fallback `_draw` intacto sem o pack.
- Contagem de salas/portas/chaves idêntica antes/depois para `--seed=12345`.
- Props não caem no centro nem sobre portas (teste existente ampliado para escala).

**Aceite:** `gameplay.png` e `secrets.png` com piso coerente e personagem ainda legível;
`--seed=12345` com layout idêntico; piso 520.

## 4. Testes e piso

| Onda | Verificações novas | Total estimado | `MIN_CHECKS` |
| --- | --- | --- | --- |
| Partida | — | 488 | 487 |
| 0 | +3 | 491 | 490 |
| 1 | +5 | 496 | 495 |
| 2 | +6 | 502 | 501 |
| 3 | +4 | 506 | 505 |
| 4 | +5 | 511 | 510 |
| 5 | +5 | 516 | 515 |
| 6 | +5 | 521 | 520 |

Regra da casa: o piso fica **um abaixo** do total real. Se uma onda não fechar o gate, ela
não avança e o snapshot correspondente é restaurado com `tools/rollback.sh`.

## 5. Cronograma

| Onda | Esforço | Acumulado | Depende de |
| --- | --- | --- | --- |
| 0 — fundação | 0,5 d | 0,5 d | — |
| 1 — áudio | 1 d | 1,5 d | 0 |
| 2 — ícones | 1,5 d | 3 d | 0 |
| 3 — UI | 1,5 d | 4,5 d | 2 (ficha já com ícones) |
| 4 — VFX | 2 d | 6,5 d | 0 |
| 5 — personagens | 2,5 d | 9 d | 0 |
| 6 — cenário | 3,5 d | 12,5 d | 4 e 5 (capturas de combate/personagem) |

Ondas 1, 2 e 4 podem rodar em paralelo; 3 depende de 2; 6 é a última e a mais arriscada.

## 6. Riscos e mitigação

| Risco | Onda | Mitigação |
| --- | --- | --- |
| Pack 32×32 com 9-slice cortando borda | 3 | Testar 3 tamanhos de painel; margens por tema; fallback `StyleBoxFlat` |
| Ícone 16 px borrado | 2 | Escala inteira 2× e `NEAREST`; captura da ficha antes de fechar |
| VFX cobrindo telegraph | 4 | Limite de alpha/escala; `capture_combat` obrigatória; comparar antes/depois |
| 128 px com pivô errado | 5 | `inspect_sprite_pack` + `capture_characters`; `target_height` explícito |
| Piso 16 px desalinhado da parede de 18 px | 6 | Piso só visual; testar 2× e 3×; parede continua no corpo atual |
| Props 16 px minúsculos | 6 | `prop_scale = 2`, âncora no pé; captura de sala |
| Chefe do tileset em 4 direções | 6 | Inspecionar antes; se 4, usar como prop/estátua e manter chefe atual |
| Download grande (TomMusic 317 MB, HD 673 MB) | 1/5 | Packs pagos descartados; usar apenas free tiers |
| Licença "royalty-free" | 1 | Registrar `custom-commercial` e guardar comprovante |
| Save quebrar com campo novo | 2 | `ItemData` sem campo persistido; save continua v2 |

## 7. Definição de pronto

- `tools/verify.sh` com `ALL CHECKS PASSED`, `SMOKE RESULT: PASS`, `VALIDATE EXIT: 0`,
  `CREDITS CHECK OK` e `MIN_CHECKS` atualizado em cada onda.
- Manifest com `status=imported`, paths reais e créditos obrigatórios no `docs/CREDITS.md`.
- Capturas da onda conferidas visualmente (não só geradas).
- Nenhum layout de masmorra alterado para a mesma seed; nenhum número de balanceamento
  tocado sem telemetria.
- Snapshot antes e depois de cada onda; rollback documentado se algo regredir.

## 8. Status de execução (06/12/2026)

| Onda | Código | Assets | Estado |
| --- | --- | --- | --- |
| 0 — manifest | feito | — | Packs gratuitos como `planned`; `VALIDATE EXIT: 0` |
| 1 — áudio | feito | falta baixar | `asset_streams`/`has_asset_stream`, `ui_click`, `equip`, ambiente por arquivo; síntese intacta; packs pagos descartados |
| 2 — ícones | feito | falta baixar | `SkillData.icon`, `icon` nos 24 nós, `IconLibrary` com fallback e `assets/ui/icons/README.md`; ficha agrupa habilidades por degrau (níveis 5/12/20) com duas opções lado a lado e botão próprio; captura `screenshots/sheet.png` regenerada |
| 3 — UI | feito | falta baixar | `UiSkin` (9-slice + fallback `StyleBoxFlat`) aplicado em HUD, ficha, pausa, resumo e seleção |
| 4 — VFX | concluído (free) | Pimen Fire/Water + Devkidd Fire 1 importados | `slash_arc`, `hurt_flash`, `shield_break` + `fire_impact`, `water_bolt`, `fire_loop` com SpriteFrames gerados; `place_fire_loop()` em prop_placement; Brackeys/Devkidd 2 pendentes |
| 5 — personagens | parcial | packs pagos descartados | `boss_sprite_id`, `DungeonNpc.setup(config)` e `setup_static()` prontos; NPCs agora têm diálogo curto contextual; packs pagos descartados |
| 6 — cenário | concluído (free) | Atomic free importado | `FloorPainter` com atlas Atomic free (4 tilesets 16×16), `floor_layer` ativo, `_draw` condicional; capturas gameplay/secrets regeneradas e conferidas; props/chefes do tier PLUS **não adquiridos** |

Gate: **524 verificações, 0 falhas**, piso em 517. Capturas regeneradas e conferidas visualmente:
- `screenshots/sheet.png` (`--level=20 --points=2 --learn=1 --skills`): degraus 5/12/20 com duas opções lado a lado e botões próprios.
- `screenshots/gameplay.png`: piso tileado com atlas Atomic free (4 tilesets 16×16, scale 2×).
- `screenshots/secrets.png`: piso tileado, parede quebrável, altar ativo, chave.

Packs importados: Pimen Fire/Water, Devkidd Fire 1, Atomic Mini Dungeon (free tier).
Packs pagos descartados. Onda 6: `FloorPainter` com atlas Atomic free ativo. Mapa de arquivos em
[ASSETS_DOWNLOAD_LOTE2.md](ASSETS_DOWNLOAD_LOTE2.md).

Os packs gratuitos já foram baixados e importados (Pimen Fire/Water, Devkidd Fire 1,
Atomic Mini Dungeon free). Packs pagos foram descartados — o plano usa apenas free tiers
e arte já importada. O código continua funcionando com fallback quando um pack não está
presente.

## 9. Próximo passo

1. Packs gratuitos já baixados e importados (Pimen Fire/Water, Devkidd Fire 1, Atomic free).
2. Packs pagos descartados — não serão adquiridos.
3. Implementar a Onda 6 (piso visual) com o atlas free já importado; props/chefes do tier PLUS não estarão disponíveis.
