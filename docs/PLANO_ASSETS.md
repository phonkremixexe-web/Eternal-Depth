# Plano de implementação — assets (Fases 0 a 7)

Plano de execução para integrar o que passou na análise de
[ASSETS_REPORT.md](ASSETS_REPORT.md). Ordem de commit: assets + manifest + créditos
(primeiro, sem código), código + resources, docs no final. Cada fase entrega um snapshot
rotulado (`tools/backup.sh <label>`) e um gate verde (`tools/verify.sh` com `GATE_EXIT:0`).

## 0. Status (22/11/2026)

| Fase | Status |
| --- | --- |
| 0 — fundação/licenças | **concluída** |
| 1 — `Fx` + ganchos | **concluída** (arte pendente) |
| 2 — áudio com fallback | **concluída** (arquivos pendentes) |
| 3 — personagens/NPC/chefe | **concluída** (arte pendente) |
| 4a — props | **concluída** (PNGs pendentes) |
| 4b — TileMapLayer | bloqueada por tileset |
| 5 — transição/UI | **concluída** (fallback sem shader) |
| 6 — chefe/status | bloqueada por arte |
| 7 — créditos/gate | **concluída** |

Detalhes em [MILESTONE_048.md](MILESTONE_048.md).

## 1. Princípios

1. **Nada entra sem licença registrada.** O pack só vira asset do jogo depois de existir uma
   entrada em `data/assets_manifest.json` (autor, licença, URL, crédito obrigatório).
2. **O gate manda.** Cada fase sobe `MIN_CHECKS` em `tools/smoke_test.gd` logo abaixo do novo
   total, e nenhuma fase é considerada pronta sem `tools/verify.sh` com `GATE_EXIT:0`.
3. **Placeholders continuam sendo fallback.** Áudio sintetizado e desenhos `_draw` só são
   removidos quando o substituto está validado por captura; até lá, os dois caminhos coexistem.
4. **Uma fase = um snapshot rotulado.** `tools/backup.sh <label>` antes de começar, para
   rollback cirúrgico (`tools/rollback.sh snapshot_<data>_<label>`).
5. **Escala e leitura antes de beleza.** Nenhum VFX pode esconder o telegraph nem o arco do
   golpe; nenhum personagem entra sem passar por `capture_characters.tscn`.

## 2. O que entra nesta leva

| Fase | Pacotes | Sistemas tocados |
| --- | --- | --- |
| 0 | — | manifest, créditos, backups rotulados |
| 1 | Dotplays Pixel Burst/Explosions, Northleaf, Scrappy, Frakassets, Jasontomlee SlashFX | `Fx` autoload, combate, projéteis, morte |
| 2 | Skulitom, Cyberleaf | `AudioDirector`, música/ambiente |
| 3 | Hormelz, SmallScale (novos arquétipos), KBPixelArt NPCs (após verificação), Sova | classes, inimigos, NPCs, chefe |
| 4 | Bitcrawl, Sova, Dwarf Lands, Demon Door | props e chão/paredes |
| 5 | Binbun Modular Transitions (CC0), UI SFX, Synapse Forge Portal | descida, morte, portal, UI |
| 6 | Xunkal (se licenciado) / variante SmallScale, Vivid Motion (se pixel) | chefe, status, novos arquétipos |
| 7 | todos | créditos, build, release |

**Fica fora** (ver §10): packs 3D, Unity/Unreal/Ren'Py, side-view puro, isométrico, licença
desconhecida e CC-BY-ND.

## 3. Arquitetura-alvo

```
assets/
  vfx/<pack>/...            spritesheets + SpriteFrames (.tres)
  audio/sfx|music/...       OGG/WAV
  characters/hero|enemies|npcs|bosses/<folder>/   folhas 8 (ou 4) direções
  tilesets/dungeon/...      TileSet + atlas
  props/...                 PNGs avulsos

resources/fx/*.tres         FxDefinition (id, frames, fps, escala, som)
scripts/effects/fx_director.gd   autoload `Fx`: pool, play(), preload_all()
scripts/world/prop_placement.gd  props determinísticos por seed
scripts/ui/transition.gd         fade/shader de descida e morte
data/assets_manifest.json        pack → licença → autor → URL → crédito
```

### Interfaces propostas

```gdscript
# scripts/effects/fx_definition.gd
extends Resource
class_name FxDefinition

@export var id: String = ""
@export var frames: SpriteFrames
@export var fps: float = 18.0
@export var frame_scale: float = 1.0
@export var offset: Vector2 = Vector2.ZERO
@export var rotate_to_direction: bool = true
@export var z_index: int = 6
@export var sound_cue: String = ""
@export var one_shot_lifetime: float = 0.0   # 0 = duração da animação
```

```gdscript
# autoload Fx (scripts/effects/fx_director.gd)
func play(id: String, at: Vector2, direction: Vector2 = Vector2.ZERO,
		parent: Node = null) -> AnimatedSprite2D
func has(id: String) -> bool
func active_count() -> int
func preload_all() -> int            # devolve quantas definições carregaram
```

```gdscript
# AudioDirector: cue -> arquivo, com fallback para a síntese atual
const CUE_PATHS := {
  "slash": "res://assets/audio/sfx/slash.ogg",
  ...
}
func play_music(track: String, fade: float = 0.8) -> void
```

Ponto importante: **todo som já passa por `GameState.play_cue`**, então integrar áudio real
não mexe em nenhum chamador — só no mapa de caminhos do `AudioDirector`.

## 4. Fases

### Fase 0 — Fundação, licenças e backup rotulado (0,5 dia)

**Entregas**
- Pastas `assets/vfx/`, `assets/audio/sfx/`, `assets/audio/music/`, `assets/props/`,
  `assets/characters/npcs/`, `assets/characters/bosses/`, `assets/tilesets/dungeon/` com
  `README.md` explicando o que entra e o que não entra.
- `data/assets_manifest.json` com: `path`, `pack`, `author`, `license`, `url`,
  `requires_credit`, `modified`.
- `docs/CREDITS.md` gerado a partir do manifest por `tools/build_credits.gd` (headless).
- `tools/backup.sh <label>`: sufixo opcional no nome do snapshot
  (`snapshot_20261122_051004_plano-assets`) — **já entregue e testado** com rollback; resta
  apenas usar o rótulo em cada fase.
- Teste novo no smoke: todo diretório de pack em `assets/` tem entrada no manifest; toda
  entrada tem licença não vazia e URL `itch.io` ou `opengameart.org`.

**Aceite**
- `tools/verify.sh` → `GATE_EXIT:0`, `SMOKE RESULT: PASS`, **408 verificações, 0 falhas**.

---

### Fase 1 — `Fx` + VFX de combate (2 dias)

**Assets:** Dotplays Pixel Burst, Northleaf (hit spark), Scrappy (poeira/morte), Frakassets
(escudo/cura), Jasontomlee SlashFX (arco; CC-BY).

**Entregas**
- `FxDefinition` + autoload `Fx` com pool fixo de 32 `AnimatedSprite2D`
  (`PROCESS_MODE_PAUSABLE`, `top_level`, auto-free ao terminar, filtro nearest).
- `resources/fx/`: `slash_arc`, `hit_spark`, `hurt_flash`, `death_burst`, `magic_impact`,
  `muzzle`, `heal`, `shield_break`.
- Ganchos (sem alterar a lógica de dano):
  - `player.try_attack()` → `Fx.play("slash_arc", ...)` na direção de `facing` (substitui
    `_draw_attack_arc` **só depois** da captura aprovada).
  - `player._resolve_attack()` e `enemy.take_damage()` → `hit_spark` na posição do alvo.
  - `enemy._die()` → `death_burst`.
  - `enemy._fire_projectile()` e `projectile.gd` no impacto → `muzzle`/`magic_impact`.
  - `player.break_block()` → `shield_break`.
- Tremor de câmera opcional, com deslocamento máximo de 3 px e duração ≤ 0,12 s (não pode
  atrapalhar a leitura do telegraph).

**Aceite**
- `capture_combat.tscn`, `capture_aim.tscn`, `capture_dodge.tscn`; inspeção visual do arco,
  do número de dano e do telegraph.
- Smoke: `Fx.preload_all() == 8`, `play()` devolve nó ativo, `active_count() <= 32`,
  `z_index` do FX < HUD.

**Rollback:** `tools/backup.sh fase1-fx`

---

### Fase 2 — Áudio real (1 dia)

**Assets:** Skulitom (CC0: SFX, VFX, música), Cyberleaf (cliques de UI).

**Entregas**
- `CUE_PATHS` no `AudioDirector`, carregando OGG/WAV e caindo na síntese quando o arquivo não
  existe (mantém `has_stream` e todos os testes atuais válidos).
- Música: `assets/audio/music/explore.ogg` e `boss.ogg` em loop, com
  `play_music(track, fade)` e crossfade de 0,8 s na sala do chefe.
- Jitter de pitch (±4%) e volume por cue para não repetir som idêntico em sequência.
- `stop_all()` liberando streams de arquivo também.

**Aceite**
- Smoke: todo cue usado no código tem stream (arquivo ou síntese); `ambient` em loop; volume
  do bus preservado em `apply_volumes`.
- Checklist auditivo em `docs/SESSAO_QA.md` (5 itens: golpe, dano, morte, baú, chefe).

**Rollback:** `tools/backup.sh fase2-audio`

---

### Fase 3 — Personagens, NPCs e chefe (2–3 dias)

**Assets:** Hormelz 8-Directional Knight (CC0), SmallScale (novos arquétipos), KBPixelArt
NPCs (após confirmar direções), Sova (props de personagem).

1. **Pipeline de pack** (0,5 dia): script `tools/inspect_sprite_pack.gd` (headless) que lê as
   folhas do pack e imprime altura/frames/ordem provável, para preencher `row_directions` sem
   tentativa e erro. Valida com `capture_characters.tscn`.
2. **Knight alternativo / NPC**: `assets/characters/npcs/hormelz_knight/` +
   `resources/characters/sprite_sets/hormelz_knight.tres` (`target_height` ~46 px,
   `nearest_filter = true`). Usar primeiro como NPC da sala inicial; depois avaliar como
   classe.
3. **`CharacterClassData`**: novo campo opcional `@export var sprite_set: CharacterSpriteSet`;
   `player.gd` prefere o resource e mantém `sprite_folder` como fallback (zero quebra de save).
4. **Inimigos**: novos arquétipos em `BalanceData` ganham `sprite_id` explícito em vez do
   índice alfabético atual (`_sprite_folder_for_archetype`). Isso desacopla balanceamento de
   nome de pasta — mudança pequena e definitiva.
5. **Chefe**: `assets/characters/bosses/` com prioridade sobre `enemies/` (128 px), e abertura
   de luta com portal + rugido (Fase 5/6).
6. **NPCs**: `scripts/world/npc.gd` (ocioso 8 direções, sem colisão, `interact()` vazio para o
   futuro sistema de diálogo), 2–3 por andar na sala inicial.

**Aceite**
- `capture_characters.tscn` para cada conjunto novo; conferir 8 direções, pivô e escala.
- Smoke: cada `CharacterClassData` resolve `idle` + `walk`; cada pasta em `enemies/` produz ao
  menos uma animação; nenhum `sprite_id` órfão.

**Rollback:** `tools/backup.sh fase3-personagens`

---

### Fase 4 — Cenário: props agora, TileMap depois (1 dia + 2–3 dias opcionais)

**4a — Props (baixo risco, 1 dia)**
- `scripts/world/prop_placement.gd`: posiciona tochas (com `PointLight2D` e flicker),
  escombros, estandartes e vasos em `props_root`, determinístico pela seed, longe do centro
  das salas e das portas. Sem colisão, sem efeito de gameplay.
- Assets: Bitcrawl (props/baús), Sova, Dwarf Lands, Demon Door (porta do chefe).

**4b — TileMapLayer (opcional, 2–3 dias)**
- `assets/tilesets/dungeon/dungeon.tres` (TileSet com autotile de parede/piso) +
  `scripts/world/floor_painter.gd` pintando a partir de `rooms`/`corridors`/`wall_rects`.
- `dungeon_world._draw` fica só com marcadores (portas, altares, escadas, rótulos).
- Colisão não muda: paredes continuam sendo corpos físicos da camada 4.
- Medir antes/depois: `Performance.get_monitor(OBJECT_NODE_COUNT)` e tempo de geração no log.

**Aceite**
- `capture_screenshot.tscn` e `capture_secrets.tscn`; minimapa idêntico; `_test_generator_determinism`
  e `_test_floor_puzzles` seguem passando (layout não pode mudar).

**Rollback:** `tools/backup.sh fase4-props` / `fase4-tiles`

---

### Fase 5 — UI, portal e transições (1 dia)

- `scripts/ui/transition.gd` com shader CC0 da Binbun + fallback `ColorRect` para
  `gl_compatibility`; usada na descida (substitui o reload seco) e na morte.
- Portal do Synapse Forge na escada/chefe e no altar.
- UI SFX da Cyberleaf nos botões de pausa/ficha; sem trocar layout.
- Se o estilo da Sova combinar, painéis de ficha/pausa ficam para o marco 0.6 de UI.

**Aceite**
- `capture_ui.tscn` (`pause.png`, `floor_summary.png`), transição cronometrada ≤ 0,6 s e
  input bloqueado durante o fade; nenhum `SCRIPT ERROR` no log.

**Rollback:** `tools/backup.sh fase5-transicoes`

---

### Fase 6 — Conteúdo: chefe, status e arquétipos (2–3 dias)

- Licenciar Xunkal (ou usar variante do SmallScale) e montar o chefe com sprite 128 px,
  intro (portal + rugido) e fase 2 com VFX de sangue/sombras.
- VFX de status (Vivid Motion) só se confirmar pixel art; caso contrário, ícones próprios.
- Novos arquétipos + eventos de andar com escolha (porta do Demon Door como prop de decisão).
- Balanceamento das novas ameaças em `default_balance.tres`.

**Aceite**
- `capture_combat.tscn` com chefe; `capture_ranged.tscn` com projétil novo; telemetria
  `[TELEMETRIA]` sem queda de FPS perceptível em 3 andares seguidos.

**Rollback:** `tools/backup.sh fase6-chefe`

---

### Fase 7 — Créditos e release (0,5–1 dia)

- Tela de créditos no jogo lendo o manifest (mesma fonte de `docs/CREDITS.md`).
- Gate de licença no `verify.sh`: manifest completo, sem licença vazia, sem pack "desconhecida".
- Conferir que nenhum arquivo-fonte de pack é redistribuído fora do build do jogo.
- Checklist de Steam: créditos acessíveis, atribuições CC-BY visíveis.

## 5. Cronograma

| Fase | Esforço | Acumulado |
| --- | --- | --- |
| 0 | 0,5 d | 0,5 d |
| 1 | 2 d | 2,5 d |
| 2 | 1 d | 3,5 d |
| 3 | 2–3 d | 6–6,5 d |
| 4a | 1 d | 7–7,5 d |
| 4b (opcional) | 2–3 d | 9–10,5 d |
| 5 | 1 d | 8–11,5 d |
| 6 | 2–3 d | 10–14,5 d |
| 7 | 0,5–1 d | 11–15,5 d |

Fases 1 e 2 podem rodar em paralelo; 4b pode ficar para depois de 6 sem bloquear nada.

## 6. Testes por fase (o que sobe o `MIN_CHECKS`)

| Fase | Verificações novas | Efeito no piso |
| --- | --- | --- |
| 0 | manifest completo, licença preenchida, backup com label | +7 |
| 1 | 8 definições carregam, pool ≤ 32, `play` devolve nó, z-order | +6 |
| 2 | todos os cues têm stream, música em loop, volumes | +5 |
| 3 | cada classe resolve idle+walk, pastas de inimigos válidas, `sprite_id` sem órfão | +8 |
| 4a | props não colidem com portas/centro | +3 |
| 5 | transição bloqueia input e volta ao normal | +3 |
| 6 | arquétipos novos mapeados, chefe tem sprite | +4 |

Regra da casa: o piso fica **logo abaixo** do total real, então um erro de script que pule
uma etapa falha em vez de passar como PASS.

## 7. Riscos e mitigação

| Risco | Impacto | Mitigação |
| --- | --- | --- |
| Pack com ordem de linhas diferente | personagem anda para o lado errado | `inspect_sprite_pack.gd` + `capture_characters` antes de qualquer commit |
| Escala/pivô inconsistentes | personagens "flutuando" ou gigantes | `target_height` por resource, comparação lado a lado na vitrine |
| VFX cobrindo telegraph | combate ilegível | limite de alpha/tamanho, captura obrigatória, teste manual |
| Licença ambígua (Xunkal, BDragon) | bloqueio de release | manifest recusa `unknown`; licenciar ou descartar |
| TileMap mudar layout | salas/portas quebradas | fase 4b só visual; testes de geração intocados |
| Reimport do Godot pesado | ciclo lento | importar em lotes por fase; `.godot` fora do backup |
| Assets 3D/Unity por engano | retrabalho | lista de exclusão no manifest + revisão de PR |

## 8. Ordem de commit por fase

1. assets + manifest + créditos (sem código) → `verify.sh` verde.
2. código + resources → `verify.sh` + capturas → commit.
3. docs (marco, README, `SESSAO_QA`) → commit final da fase.

## 9. Definição de pronto (por fase)

- `tools/verify.sh` com `GATE_EXIT:0` e contagem nova.
- Capturas da fase inspecionadas (não só geradas).
- Manifest e `docs/CREDITS.md` atualizados no mesmo commit dos assets.
- Snapshot rotulado criado antes e outro depois.
- Limitações documentadas em `docs/MILESTONE_0xx.md`.

## 10. Fora do plano (e por quê)

| Grupo | Packs | Motivo |
| --- | --- | --- |
| 3D | KayKit, Binbun (FX), Gabriel Aguiar, Vefects, Emberset, Pixel Dreamer, KayKit | renderer 2D `gl_compatibility`; só sprites/flipbooks aproveitáveis |
| Unity/Unreal/Ren'Py | Vefects, Gabriel Aguiar, Wallcoeur, Feniks, K-Storm | formato/engine incompatíveis |
| Side-view | Evil Wizard 3, Gabo's Adventurers, Skeleton Warrior, Black Knight, Barbarian, Final Boss, Skeleton Platformer | perspectiva não casa com top-down |
| Isométrico | GameGland | projeção diferente |
| Licença desconhecida | Xunkal, Brick Battle, Hey Sambie, Frostwindz, Jellyfish, Cartoon Smoke, Ubermensch | não entram em build público |
| CC-BY-ND | Dotto-e Skeleton Platformer | proíbe adaptação, que é o uso aqui |
| Baixo valor | placeholders 32 px, packs de 2 quadros, temas sazonais | esforço > ganho |

Voltar ao índice de análise: [ASSETS_REPORT.md](ASSETS_REPORT.md).

### Final state (this session)

- `assets_manifest.json`: 15 packs — 3 `imported` (`smallscaleint_8dir`, `dotplays_pixel_burst`, `northleaf_impact`), 12 `planned` (Cyberleaf removido: pack pago indisponível).
- `tools/verify.sh` + `tools/smoke_test.gd`: `CHECKS: 408  FAILURES: 0`, `SMOKE RESULT: PASS`, `ALL CHECKS PASSED`, `GATE_EXIT=0`.
- `docs/CREDITS.md`: regenerated; `CREDITS OK` / `CREDITS CHECK OK`.
- `docs/ASSET_RISKS.md`, `docs/ASSET_VARIANTS.md`: pac

### Final state (this session)

- `assets_manifest.json`: 15 packs — 3 `imported` (`smallscaleint_8dir`, `dotplays_pixel_burst`, `northleaf_impact`), 12 `planned` (Cyberleaf removido: pack pago indisponível).
- `tools/verify.sh` + `tools/smoke_test.gd`: `CHECKS: 408  FAILURES: 0`, `SMOKE RESULT: PASS`, `ALL CHECKS PASSED`, `GATE_EXIT=0`.
- `docs/CREDITS.md`: regenerated; `CREDITS OK` / `CREDITS CHECK 

### Final state (this session)

- `assets_manifest.json`: 15 packs — 3 `imported` (`smallscaleint_8dir`, `dotplays_pixel_burst`, `northleaf_impact`), 12 `planned` (Cyberleaf removido: pack pago indisponível).
- `tools/verify.sh` + `tools/smoke_test.gd`: `CHECKS: 408  FAILURES: 0`, `SMOKE RESULT: PASS`, `ALL CHECKS PASSED`, `GATE_EXIT=0`.
- `docs/CREDITS.md`: regenerated; `CREDITS OK` / `CREDITS CHECK OK`.
- `docs/ASSET_RISKS.md`, `docs/ASSET_VARIANTS.md`: pack risk/license/path map; Cyberleaf remains high risk and planned.
- `tools/validate_manifest_assets.gd`: new headless manifest/path/license validation; `VALIDATE_EXIT=0`.

### Final state (this session)

- `assets_manifest.json`: 15 packs — 3 `imported` (`smallscaleint_8dir`, `dotplays_pixel_burst`, `northleaf_impact`), 12 `planned` (Cyberleaf removido: pack pago indisponível).
- `tools/verify.sh` + `tools/smoke_test.gd`: `CHECKS: 408  FAILURES: 0`, `SMOKE RESULT: PASS`, `ALL CHECKS PASSED`, `GATE_EXIT=0`.
- `docs/CREDITS.md`: regenerated; `CREDITS OK` / `CREDITS CHECK OK`.
- `docs/ASSET_RISKS.md`, `docs/ASSET_VARIANTS.md`: pack risk/license/path map; Cyberleaf remains high risk and planned.
- `tools/validate_manifest_assets.gd`: new headless manifest/path/license validation; `VALIDATE_EXIT=0`.
