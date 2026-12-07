# Marco 0.46 — Filtro de loot e coleta automática

Concluído no Godot 4.7.2 (primeiro item do Marco 0.5 — Automação e eventos).

## Entregas

### Filtro
- `GameState.loot_filter` (índice em `LOOT_FILTER_LABELS`: Tudo, Mágico+, Raro+, Lendário+,
  Mítico+) persistido no save.
- `GameState.loot_allowed(item)` compara a raridade do `ItemData` com o filtro.

### Coleta automática
- `DungeonWorld._auto_collect_loot()` roda a cada `_physics_process`: drops a até
  `AUTO_PICKUP_RADIUS = 30 px` do jogador entram no inventário se passarem no filtro.
- Drops abaixo do filtro continuam no chão e a coleta manual por `F` continua valendo.
- Com inventário cheio a coleta falha sem perder o drop (o `add_item` recusa e o drop fica).
- Ficha (seção FORJA) ganhou o seletor “Coletar:” ao lado de “Encantar buscando:”.

## Validação
- `tools/verify.sh`: **345 verificações, 0 falhas** (piso `MIN_CHECKS = 340`).
- Novos testes: filtro deixa item abaixo da raridade no chão, coleta automática pega item
  permitido, e a ficha mostra `FORJA`, “Encantar buscando:” e “Coletar:”.
- Nenhuma regressão nos testes de loot/coleta já existentes (o drop continua no chão com
  inventário cheio).

## Limitações
- A automação cobre só coleta de loot; rotinas de combate e tarefas diárias seguem pendentes.
- Não há exceção por slot nem lista de itens protegidos — só raridade mínima.
- Ordenação/hover de inventário e receitas com materiais continuam pendentes.
- Sessão manual de `docs/SESSAO_QA.md` segue pendente (calibragem de raio, filtro e dificuldades).
