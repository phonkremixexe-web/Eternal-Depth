# Marco 0.40 — Balanceamento em Resource e telemetria de sessão

Implementação concluída no Godot 4.7.2. A sessão manual roteirizada tem checklist pronto
(`docs/SESSAO_QA.md`) e ainda depende de uma pessoa jogando no editor.

## Entregas

### Resource único de balanceamento
- `scripts/data/balance_data.gd` (`BalanceData`) concentra arquétipos, chefe, elites e a
  escala por andar. O arquivo editável é `resources/balance/default_balance.tres`, aberto no
  inspetor como qualquer Resource.
- Arquétipos: Rastejante, Saqueador, Cultista e Atirador (com `ranged`), cada um com vida,
  velocidade, dano, XP e cor. Chefe com os mesmos campos.
- Crescimento por andar configurável: `floor_health_growth` (0,18), `floor_damage_growth`
  (0,18) e `floor_xp_growth` (0,10); elites com multiplicadores próprios e `elite_chance`.
- `dungeon_world.gd` não tem mais números de inimigo nem `_scale_enemy`: `_spawn_enemy` e
  `_spawn_boss` consultam `GameState.balance`; `GameState.difficulty_scale()` também vem do
  Resource (fim da duplicação da constante 0,18).
- Se o `.tres` faltar, `BalanceData.load_default()` usa os mesmos valores embutidos e avisa.
- `DungeonEnemy.make_elite()` recebe os multiplicadores, em vez de fixar 2×/1,4×/1,5×.

### Telemetria local (`scripts/autoload/run_stats.gd`, autoload `RunStats`)
- Conta por andar: tempo (só com o jogo despausado), tempo por sala, mortes, dano tomado,
  ouro e XP ganhos.
- `GameState` emite `gold_gained`, `xp_gained` e `damage_taken`; o dano é o realmente perdido
  (overkill não infla o contador).
- `world.get_floor_summary()` inclui os campos de telemetria; o resumo mostra
  “Dano tomado / Salas / Média por sala”.
- Ao derrotar o chefe, o mundo imprime uma linha
  `[TELEMETRIA] andar N | tempo | mortes | dano tomado | ouro | xp | salas | média/sala`,
  pronta para copiar no checklist de QA.

### QA de sessão
- `docs/SESSAO_QA.md`: roteiro de sessão (seleção → andar → ficha → pausa → chefe → descida),
  pontos de observação e onde anotar bugs/sensação. É o item que falta para fechar o 0.40.

## Validação
- `tools/verify.sh`: **236 verificações, 0 falhas** (piso `MIN_CHECKS` atualizado).
- Novos testes: Resource carrega 4 arquétipos e o chefe; vida/dano/XP escalam e velocidade não;
  `GameState.difficulty_scale()` espelha o Resource; elite usa os multiplicadores; chefe escala
  no andar 2; telemetria zera por andar, conta dano/ouro/XP/mortes, registra tempo por sala e
  produz média e linha de log; resumo exibe “Dano tomado”.

## Correção pós-marco — mira pelo mouse
- `PlayerCharacter` passou a derivar `facing` do cursor a cada quadro (`aim_direction_from`), com
  `aim_point_override` para testes/capturas e mira desligada em headless.
- A animação 8 direções segue a mira mesmo parado ou andando para outro lado, e o golpe resolve
  no alvo apontado (era a causa do arco sair para trás enquanto o sprite olhava para frente).
- Rolamento continua travando a direção na esquiva; sem cursor válido, volta a seguir o movimento.
- Testes: cursor vira o herói, animação acompanha, andar não sobrescreve a mira e o ataque acerta
  o alvo do cursor. Captura: `screenshots/aim.png` (`tools/capture_aim.tscn`).
- Capturas antigas passaram a fixar a mira (`aim_point_override`/`aim_with_mouse`) para não
  dependerem da posição real do cursor.

## Limitações
- Telemetria é local e de sessão: não é gravada no save nem enviada para lugar nenhum.
- Tempo por sala conta o andar inteiro, inclusive visitas repetidas (somadas por sala).
- O balanceamento continua sendo uma primeira tabela; os números ainda não foram calibrados com
  sessão humana — é exatamente o que o checklist do 0.40 coleta.
- Remapeamento de teclas foi entregue no Marco 0.41; falta trocar os sons placeholder por assets finais.
