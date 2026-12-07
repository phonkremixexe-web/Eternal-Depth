# Agent notes — Eternal Depths (Godot 4)

## Godot skills (installed)

`.claude/skills/` contains 22 domain skills from
[godot-skills](https://github.com/vl4dt/godot-skills) (MIT, v1.0.0), following the
Agent Skills Open Standard (`<skill>/SKILL.md` with `name` + `description` frontmatter).

Load the relevant `SKILL.md` on demand before touching that area of the codebase:

| Skill | Use when |
| --- | --- |
| `godot-project-setup` | scaffolding, folder layout, export presets, `.gdignore` |
| `godot-architecture` | overall structure, ECS vs node composition, autoloads |
| `godot-brainstorming` | design decisions, genre/scene layout, feature planning |
| `godot-gdscript-patterns` | writing/reviewing GDScript, signals, resources |
| `godot-csharp-patterns` | C#/Mono code |
| `godot-code-review` | reviewing changes, leak/performance checklist |
| `godot-debugging` | runtime/export errors, profiling |
| `godot-headless-workflow` | headless validation, gdUnit4, CI export |
| `godot-physics` | bodies, layers/masks, character controllers |
| `godot-animation` | AnimationPlayer/Tree, blend spaces, root motion |
| `godot-ui` | Control layout, themes, containers |
| `godot-input` | input maps, remapping, gamepad |
| `godot-audio` | buses, positional audio, music |
| `godot-save-systems` | save/load, persistence |
| `godot-state-management` | state machines, game state flow |
| `godot-inventory-economy` | items, loot, currencies, balancing |
| `godot-dialog-systems` | dialogue graphs and data |
| `godot-shaders-vfx` | shaders, particles, post-processing |
| `godot-i18n` | translations, localization |
| `godot-networking` | multiplayer, RPCs, authority |
| `godot-performance` | profiling and optimization |
| `godot-47-migration` | upgrading from 4.3 to 4.7 features |

Each skill may ship `references/` (deep dives) and `agents/` (per-agent tool
permissions). Read those files only when the SKILL.md points to them.

## Project conventions

- Pinned engine: **Godot 4.7.2 stable** (GDScript only, `gl_compatibility` renderer).
- Verify changes headlessly before claiming they work:
  - `tools/verify.sh` (import + `tools/smoke_test.tscn`) — set `GODOT_BIN` if Godot isn't on PATH.
  - Vitrine do jogo: `godot --path . res://tools/capture_screenshot.tscn` grava `screenshots/gameplay.png`.
  - Vitrine de personagens: `godot --path . res://tools/capture_characters.tscn` grava `screenshots/characters.png` (8 direções de cada sprite — conferir ordem de linhas, escala e pivô).
  - Vitrine de Excelência: `godot --path . res://tools/capture_excellence.tscn` grava `screenshots/excellence.png` (nível 60, pontos e dificuldade na ficha).
  - Vitrine de combate: `godot --path . res://tools/capture_combat.tscn` grava `screenshots/combat.png` (arco do golpe, número de dano e telegraph do vilão).
  - Vitrine de esquiva: `godot --path . res://tools/capture_dodge.tscn` grava `screenshots/dodge.png` (rolamento e barra de stamina).
  - Vitrine de ameaça à distância: `godot --path . res://tools/capture_ranged.tscn` grava `screenshots/ranged.png`.
  - Vitrine da ficha: `godot --path . res://tools/capture_sheet.tscn` grava `screenshots/sheet.png`.
  - Vitrine de segredos: `godot --path . res://tools/capture_secrets.tscn` grava `screenshots/secrets.png` (parede quebrável, altar ativo no HUD e chave).
  - Vitrine de menus: `godot --path . res://tools/capture_ui.tscn` grava `screenshots/pause.png` (pausa com opções) e `screenshots/floor_summary.png` (chefe, escadas e resumo do andar).
  - Vitrine da mira: `godot --path . res://tools/capture_aim.tscn` grava `screenshots/aim.png` (andando para um lado e golpeando o alvo do cursor).
  - Capturas precisam de janela: com `--headless` o `RenderingServer.frame_post_draw` não dispara e o processo fica pendurado. Use `timeout` ao rodá-las por script.
  - Testes e capturas usam `SaveManager.save_path` próprio; nunca grave no save do jogador.
  - `--check-only` is not used: it runs without autoloads and reports `GameState`/`SaveManager` as missing.
- Mira: o mouse manda na direção (`facing`) e na animação do herói; em testes headless a mira fica desligada (`DisplayServer.get_name() == "headless"`) e capturas usam `player.aim_point_override` para direção determinística.
- Reproduza um andar com `godot --path . -- --seed=12345`.
- `godot` fora do PATH? Exporte `GODOT_BIN` apontando para o executável 4.7.2 antes de rodar `tools/verify.sh` ou as capturas.
- O smoke test tem piso de verificações (`MIN_CHECKS`): ao adicionar testes, suba o piso para logo abaixo do total, para que um erro de script não passe como PASS.
- Números de combate (vida, dano, velocidade, XP, elites, chefe e escala por andar) vivem em `resources/balance/default_balance.tres` (`BalanceData`); não volte a espalhá-los em `dungeon_world.gd`.
- Telemetria de sessão: autoload `RunStats` (tempo, tempo por sala, mortes, dano tomado, ouro e XP por andar); o resumo e o log imprimem a linha `[TELEMETRIA]`.
- Autoloads: `GameState`, `SaveManager`, `AudioDirector`, `Fx`, `Transition`, `RunStats`, `InputBindings`.
- VFX: `Fx.play(id, pos, direção, parent)` com `FxDefinition` em `resources/fx/*.tres`; sem `.tres` é no-op e o `_draw` procedural continua valendo. Áudio: `AudioDirector.CUE_PATHS` procura `.ogg`/`.wav` por cue e cai na síntese; música via `play_music(track, fade)`.
- Novos personagens: `CharacterClassData.sprite_set` > `sprite_folder`; arquétipos usam `sprite_id` (pasta em `assets/characters/enemies/`), chefe prioriza `assets/characters/bosses/`, NPCs ficam em `assets/characters/npcs/` (`DungeonNpc`).
- Antes de importar um pack: `tools/inspect_sprite_pack.tscn -- --pack=res://assets/...` para frame/linhas; props são determinísticos e nunca no centro da sala nem sobre portas (`PropPlacement`).
- Itens são `ItemData` (`scripts/data/item_data.gd`): inventário `Array[ItemData]` e equipamento slot→`ItemData`, limite `GameState.INVENTORY_LIMIT`; não crie dicionários de loot novos (o save antigo é convertido por `ItemData.from_legacy`).
- Progressão: `GameState.MAX_LEVEL = 60`; XP extra vira Excelência (`excellence_level`, `excellence_points`, trilhas em `EXCELLENCE_TRACKS` somadas em `derived()`). Dificuldades (`DIFFICULTY_SCALE`) só depois do nível 60 e aplicadas via `GameState.apply_difficulty()` no spawn.
- Eventos de andar: `GameState.EVENTS`/`floor_event` (sorteio determinístico em `_roll_floor_event`), bônus em `derived()` e save; limpos ao descer.
- Tarefas diárias: `DAILY_TASKS`, `daily_date`/`daily_progress`, `register_daily()` e reset por data; testes/capturas fixam `GameState.date_override`. UI em `Esc > Tarefas diárias`.
- Filtro de loot: `GameState.loot_filter` (índice em `LOOT_FILTER_LABELS`) e `loot_allowed(item)`; `DungeonWorld._auto_collect_loot()` coleta drops próximos no `_physics_process` respeitando o filtro.
- Status: `scripts/effects/status_effect.gd` (tabela `poison`/`burn`/`slow`/`stun`, carregada por `preload` — não tem `class_name`). Inimigos guardam `statuses` e expõem `apply_status(id, duração, intensidade)`, `has_status`, `is_stunned` e `effective_speed()`; habilidades aplicam via `SkillData.status_id`.
- Habilidades de classe: `PlayerCharacter` registra todos os `.tres` de `resources/skills/`; as teclas 1/2 usam `CharacterClassData.starting_skill_ids`. Árvore em `GameState.SKILL_TREE` (dois nós por degrau 5/12/20, 6 nós por classe), `skill_points` (1 ponto por nível via `skill_point_levels()`, então o jogador escolhe 1 de 2) e `skill_nodes` no save; bônus em `derived()` por `skill_bonuses()`. UI em Tab → HABILIDADES.
- Build: `export_presets.cfg` (preset **Windows Desktop**, saída em `build/`, ignorada pelo git) e `tools/export_build.sh`; o smoke valida o preset com `ConfigFile`.
- Telemetria automática: `tools/telemetry_run.{gd,tscn}`/`telemetry_run.sh` jogam sozinhos em headless e imprimem `[TELEMETRIA-AUTO]`; não substituem a sessão humana do 0.49. `RunStats` expõe `kills` e `damage_dealt` além de tempo/dano tomado/ouro/XP.
- Save: `GameState.SAVE_VERSION` no arquivo, backup `.bak` antes de sobrescrever e fallback de JSON corrompido em `SaveManager` (`last_load_used_backup`).
- Chefe: andares pares usam a variante `reaver` de `BalanceData.boss_alt` (Ceifadora, arremetida/salva); `DungeonEnemy.configure_boss_kind()` troca ataques e placa.
- Tarefas semanais: `WEEKLY_TASKS`, `weekly_key`/`weekly_progress`, `ensure_weekly_tasks()` com reset por época (`week_override` fixa a semana em testes); hooks em `DungeonEnemy._die()` (chefe/elite) e `DungeonWorld.descend()` (andares). Lista na pausa junto das diárias.
- Receitas e materiais: `GameState.RECIPES` consome essência + `fragments` (1 fragmento por desmontagem); `craft_recipe(id)`. `sort_inventory()` ordena por slot/raridade/poder (botão Ordenar na ficha).
- `DirectionalSprite` usa cache estático de `SpriteFrames` por pasta/direções/fps; não remonte frames por inimigo.
- Forja: `GameState.craft_item(slot, raridade)` cobra `CRAFT_COST` e usa `LootGenerator.create`; `enchant_item(item, preferred_stat)` garante o afixo pedido. A UI fica na seção FORJA da ficha (Tab).
- Essência de craft: `GameState.essence` (no save); desmontar usa `SALVAGE_ESSENCE` e encantar usa `ENCHANT_COST` + `LootGenerator.reroll_affixes`. Itens do inventário apenas — equipado não pode ser desmontado nem descartado.
- Conjuntos são `ItemSetData` em `resources/items/sets/` (bônus por `pieces`); o bônus entra em `derived()` por `set_bonuses()` e a ficha usa `set_progress()`/`equipped_set_counts()`.
- Teclas remapeáveis: `InputBindings` (autoload) mantém `GameState.keybindings` no save e o teclado do `InputMap` sincronizado; UI em `Esc > Controles`. Não adicione teclas direto no `project.godot` para ações remapeáveis sem incluir a ação em `InputBindings.BINDABLE`.
- Backup/rollback: `tools/backup.sh` cria snapshot + zip em `../Eternal_Depths_backups`; `tools/rollback.sh <snapshot> [--yes]` restaura (gera `pre_rollback_*` antes). Ver `docs/BACKUP.md`. Rode um backup antes de mexer em assets/cenas/balanceamento.
- Assets de terceiros: consulte `docs/ASSETS_REPORT.md` antes de importar um pack (licença, perspectiva, escala) e registre no `data/assets_manifest.json`; `docs/CREDITS.md` é gerado por `godot --headless --path . res://tools/build_credits.tscn`. O smoke test exige manifest válido e cobre cada subpasta de `assets/` (licenças aceitas: `cc0`, `cc-by`, `custom-commercial`, `engine`).
- Docs live in `docs/` (PT-BR): `ROADMAP.md`, `PROMPT_MESTRE.md`, `ASSETS_REPORT.md`, `PLANO_ASSETS.md`, `BACKUP.md`, `CREDITS.md`.
- Prefer typed GDScript and existing patterns over new abstractions.
