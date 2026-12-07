# Marco 0.54 — Build, telemetria, variedade e dívidas (concluído)

Fecha itens que estavam destravados por código depois do 0.53, sem depender de download
(trilha B) nem da sessão humana do 0.49.

Gate: `CHECKS: 479  FAILURES: 0`, `SMOKE RESULT: PASS`, `VALIDATE EXIT: 0`, créditos OK,
exit 0. Piso único em `tools/smoke_test.gd` (`MIN_CHECKS := 478`, contando as verificações
anteriores à checagem final).

## Entregue

### 1. Build exportável
- `export_presets.cfg` com o preset **Windows Desktop** (`build/eternal_depths.exe`).
- `tools/export_build.sh` encapsula `--export-release` e falha com mensagem clara sem `GODOT_BIN`.
- Export real validado nesta máquina: `eternal_depths.exe` (109 MB) + `eternal_depths.pck`
  (3,9 MB); `build/` está no `.gitignore`.
- Smoke confere o preset via `ConfigFile` (nome, plataforma, `export_path`).

### 2. Telemetria automática headless
- `tools/telemetry_run.{gd,tscn}` + `tools/telemetry_run.sh`: um bot joga a masmorra
  (aproxima do inimigo mais próximo, ataca no alcance, esquiva com vida baixa) por N quadros de
  física e imprime uma linha real, sem janela.
- `RunStats` ganhou `kills` e `damage_dealt`, resetados por andar e somados em `floor_totals()`;
  `DungeonEnemy._die()` registra abate e `PlayerCharacter._resolve_attack()` /
  `SkillController` registram dano causado.
- `[TELEMETRIA]` do fim de andar agora inclui dano dado e abates.
- O bot navega pelo grafo do andar: escolhe o inimigo mais próximo em sala alcançável sem a
  chave, anda até a porta da sala seguinte (BFS nos corredores, ignorando atalho secreto e
  porta trancada) e contorna paredes quando fica preso.
- Exemplo medido (`--seed=12345 --class=kael --frames=1200`, 20 s de jogo):

  ```
  [TELEMETRIA-AUTO] seed=12345 classe=kael andar=1 tempo=20.0s salas=1 mortes=0 kills=1
  dano_dado=82 dano_tomado=72 ouro=0 xp=38 dps=4.1 nivel=1
  ```

Uso: `GODOT_BIN=... tools/telemetry_run.sh --seed=12345 --class=lyra --frames=3600`.
É uma **ponte** para o 0.49: não substitui a sessão humana (sensação, bugs visuais, áudio) e
não usa chave nem quebra a parede secreta, então alguns andares rendem menos abates.

### 3. Identidade visual das classes (sem asset novo)
- Aura na cor primária da classe sob os pés do herói, desenhada em `_draw` e visível também
  quando o sprite real está ativo.
- HUD mostra nome e cor da classe selecionada.
- Nenhum pack novo: a identidade usa `CharacterClassData.primary_color`.

### 4. Game feel sem assets
- Tremor de câmera determinístico (`shake(amount, duration)` em `PlayerCharacter`): 4,5 px ao
  tomar dano, 2,0 px ao acertar; offset volta a zero sozinho.

### 5. Escolha real na árvore de habilidades
- `SKILL_TREE` agora tem **dois nós por degrau** (níveis 5/12/20) em todas as classes: 6 nós,
  3 pontos até o nível 60 → o jogador escolhe 1 de 2 em cada degrau.
- Bônus reutilizam dano/vida/defesa/velocidade; nenhuma classe fica mais forte por padrão.
- Ficha (Tab → HABILIDADES) avisa “escolha 1 de 2”; `_clamp_skill_points()` continua
  descartando sobras de saves antigos.

### 6. Segundo chefe
- `BalanceData.boss_alt` + `boss_stats(andar, "reaver")` em `default_balance.tres`:
  **A Ceifadora do Abismo** (460 vida, 22 dano, 62 velocidade, 280 XP).
- Andares pares trazem a Ceifadora; ímpares (incluindo o 1º) mantêm o Guardião.
- Ataques telegrafados próprios: **arremetida** (área no chão) e **salva abissal** (3 projéteis);
  placa do chefe usa `boss_kind_label()`.
- Reaproveita o sprite do Survivor (sem asset novo) e o mesmo balanceamento por andar.

### 7. Save versionado
- `GameState.SAVE_VERSION = 2`, gravado em `to_save_data()`.
- `SaveManager` copia o save anterior para `.bak` antes de sobrescrever e, se o JSON principal
  estiver corrompido, carrega o backup (`last_load_used_backup`, `last_load_version`).
- Save de versão futura carrega com aviso, sem quebrar.

### 8. Ruído do gate
- `verify.sh` lê `MIN_CHECKS` do próprio smoke (fonte única) e imprime a contagem **real**
  (`CHECKS: 479 ... (piso 478)`) em vez de repetir o piso.
- Lista de docs `ASSET_*` inexistentes trocada pelos relatórios que existem de fato.

## Ainda bloqueado

- **0.49**: sessão humana com janela e telemetria real; `docs/SESSAO_QA.md` continua em branco.
- **0.51 áudio/transição**: Skulitom e Binbun exigem download na conta itch.io do usuário.
- **0.52**: tileset/props/NPCs dependem dos packs pagos.
- **Capturas visuais**: abrem janela; não foram rodadas nesta sessão.
- **HUD/ficha em cenas** e **i18n**: refatoração estrutural e pacote de tradução, fora deste marco.
