# Marco 0.53 — Fechamento do 0.5 e dívida de inventário

Objetivo: completar o marco 0.5 (tarefas semanais) e remover atritos de sessão longa
(receitas com materiais, ordenação e custo de instanciar inimigos).

## Entregas

### Tarefas semanais
- `GameState.WEEKLY_TASKS`: descer 2 andares (+25 essência), derrotar 1 chefe (+30) e
  derrotar 3 elites (+20).
- Chave de semana por época (`int(unix / 604800)`), com `week_override` para testes;
  `ensure_weekly_tasks()` reinicia o progresso na virada e paga a recompensa uma vez.
- Hooks: `DungeonEnemy._die()` registra chefe/elite; `DungeonWorld.descend()` registra
  o andar concluído.
- Menu de pausa → Tarefas mostra diárias e semanais com data/semana.

### Receitas com materiais
- `fragments` (fragmentos) é ganho ao desmontar qualquer item e persistido no save.
- `GameState.RECIPES` com três receitas (Lâmina de Brasa, Placa da Vigília e Anel do
  Abismo) que cobram essência + fragmentos e criam o item via `LootGenerator`.
- Botões de receita na seção FORJA da ficha, desabilitados sem material.

### Ordenação e cache
- `GameState.sort_inventory()` agrupa por slot, raridade (maior primeiro) e poder base;
  botão **Ordenar** no cabeçalho do inventário.
- `DirectionalSprite` mantém cache estático de `SpriteFrames` por pasta/direções/fps:
  inimigos do mesmo arquétipo compartilham as animações em vez de remontar centenas de
  `AtlasTexture` por spawn.

## Validação

- `tools/verify.sh`: `CHECKS: 441  FAILURES: 0`, `SMOKE RESULT: PASS`, `GATE_EXIT:0`.
- Testes novos (`_test_weekly_and_recipes`): criação/reset semanal, pagamento único,
  receita consome fragmentos e essência, recusa sem material, ordenação por slot,
  fragmento ao desmontar e save/load da semana.

## Limitações

- Receitas são fixas e não usam afixos exclusivos; fragmentos não têm tipos.
- Tarefas semanais contam apenas descidas, chefes e elites (sem PvP/online).
- O cache de `SpriteFrames` é por processo; não há invalidação em tempo de execução
  (os packs são lidos na inicialização).
