# Marco 0.42 — Conjuntos, filtros e descarte de inventário

Concluído no Godot 4.7.2 (parte 2 do Marco 0.4).

## Entregas

### Conjuntos (`scripts/data/item_set_data.gd`, `resources/items/sets/`)
- `ItemSetData` (Resource) com `set_id`, `set_name`, `piece_total` e degraus em `bonuses`
  (`{"pieces": N, "damage": int, "health": int, "defense": int}`).
- `bonus_for(peças)` soma todos os degraus alcançados; `next_threshold(peças)` devolve o próximo
  degrau (0 = conjunto completo); `load_all()` lê a pasta de sets.
- Dois conjuntos iniciais: **Guarda do Abismo** (2 peças +8 vida; 4 peças +1 dano, +2 defesa) e
  **Vigília de Brasa** (2 peças +2 dano; 4 peças +2 dano, +10 vida).
- `ItemData.set_id` identifica a peça; loot Raro+ tem 25% de chance de virar peça de conjunto
  (`LootGenerator.roll(..., sets)`), sempre sorteando entre os sets carregados.
- `GameState.set_bonuses()` entra em `derived()`; `equipped_set_counts()`, `set_progress()` e
  `set_name_for()` alimentam a UI.

### Inventário
- Filtros por slot na ficha (Todos / Armas / Armaduras / Amuletos / Anéis), com o filtro atual
  desabilitado e “Nenhum item deste slot.” quando vazio.
- Descarte em dois cliques (botão `X` vira `?`): `GameState.discard_item()` só remove itens do
  inventário — item equipado é recusado.
- Peças de conjunto mostram o nome do set no botão (`• Guarda do Abismo`).

### Ficha e vitrine
- Seção **CONJUNTOS** com peças equipadas, próximo degrau, “completo” e o bônus ativo.
- Atributos em duas colunas, painel 680×656 e `ScrollContainer` (“SheetScroll”) como segurança
  para inventários cheios.
- `tools/capture_sheet.tscn` equipa duas peças do conjunto e mostra conjuntos, filtros,
  comparação e descarte em `screenshots/sheet.png`.

## Validação
- `tools/verify.sh`: **309 verificações, 0 falhas** (piso `MIN_CHECKS = 300`).
- Novos testes: sets carregados dos resources, contagem de peças, degrau de 2 peças e próximo
  degrau, bônus do conjunto em `derived()`, seção CONJUNTOS/bônus na ficha, `set_id` no save,
  geração de peças só em raridade Rara+, descarte de item do inventário e recusa de item equipado.
- Correção de flakiness: o teste de tecla remapeada agora faz `flush_buffered_events()` e espera
  um quadro de física + um de processo antes de checar `Input.is_action_pressed`.

## Limitações
- Crafting, encantamento e desmontagem saíram no Marco 0.43.
- Não há ordenação de inventário nem comparação por “hover”.
- Afixos e bônus de conjunto cobrem apenas dano, vida e defesa.
- O resumo da ficha mostra 6 itens; o restante aparece como “… e mais N”.
