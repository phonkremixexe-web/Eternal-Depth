# Marco 0.4 (parte 1) — ItemData, afixos, limite e comparação

Concluído no Godot 4.7.2.

## Entregas

### `ItemData` (`scripts/data/item_data.gd`)
- Resource com `item_name`, `slot`, `rarity` (Normal→Mítico), `base_power`, `item_level` e
  `affixes` (dano/vida/defesa).
- `bonuses()` concentra os bônus: arma → dano, armadura → defesa (metade do poder), amuleto →
  vida (2× poder), anel → dano (⅓ do poder); afixos somam por cima.
- `summary()`, `affix_text()`, `rarity_color()` e `comparison(outro)` para a UI.
- `to_dict()`/`from_dict()` para o save e `from_legacy()` para ler itens do formato antigo
  (dicionário com `type`/`power`/raridade em texto).

### `LootGenerator` (`scripts/data/loot_generator.gd`)
- Rolagem determinística com `RandomNumberGenerator`: raridade por peso (Normal 45% … Mítico 2%),
  chefe sempre Lendário/Mítico.
- Afixos por raridade: 0/1/2/3/4; valores crescem com nível e raridade.
- Nomes por slot e `slot_hint` opcional.

### `GameState`
- `inventory: Array[ItemData]` e `equipment: Dictionary` (slot → `ItemData`); métodos aceitam
  `ItemData` e ainda convertem dicionários antigos.
- Limite `INVENTORY_LIMIT = 24`: `add_item()` devolve `false` e avisa “Inventário cheio”;
  desequipar também falha com inventário cheio.
- `compare_with_equipped(item)` devolve o delta de dano/vida/defesa contra o item do slot.
- Save serializa itens via `to_dict()` e relê com `from_dict()`; saves antigos continuam válidos.
- `derived()` passou a somar `item.bonuses()` (fim do `match` por dicionário).

### Mundo e UI
- Drops, baús e chefe usam `LootGenerator`; o círculo do drop pinta pela cor da raridade.
- Coleta só remove o drop se o inventário aceitar o item.
- Ficha (Tab): equipamento com afixos e cor de raridade, “INVENTÁRIO (n/24)”, resumo do item
  no botão e comparação ao lado (“+8 Dano +10 Vida +3 Defesa”, “slot vazio” ou “igual”).
- HUD mostra “Inventário: n/24”.
- Captura: `screenshots/sheet.png` atualizada.

## Validação
- `tools/verify.sh`: **294 verificações, 0 falhas** (piso `MIN_CHECKS = 288`).
- Novos testes: bônus por slot com afixos, rótulos/resumo, serialização e conversão do formato
  antigo, loot determinístico por seed, slot pedido, garantia de lendário no chefe, contagem de
  afixos por raridade, delta de comparação, limite de inventário + aviso + falha ao desequipar,
  coleta real de drop (e drop que permanece no chão com inventário cheio), conversão de um save
  antigo com dicionários, persistência de item/afixos no save e ficha com limite/comparação.

## Limitações
- Conjuntos (sets), crafting/encantamento/desmontagem e comparação “hover” ainda não existem.
- O limite é fixo em 24 e não há descarte rápido nem ordenação/filtros de inventário.
- Afixos usam apenas dano/vida/defesa (sem chance de crítico, velocidade ou resistências).
- O resumo da ficha mostra 6 itens; o restante aparece como “… e mais N”.
