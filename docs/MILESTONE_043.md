# Marco 0.43 — Essência, desmontagem e encantamento

Concluído no Godot 4.7.2 (parte 3 do Marco 0.4).

## Entregas

### Economia de craft
- `GameState.essence` (moeda de craft) persistida no save (`to_save_data`/`reset_from_save`) e
  sinal `essence_changed` para a UI.
- `SALVAGE_ESSENCE = [1, 2, 4, 7, 11]` (Normal → Mítico): desmontar rende essência pela raridade.
- `ENCHANT_COST = [0, 6, 9, 13, 18]`: encantamento custa essência pela raridade; item Normal não
  tem afixos para rerolar.

### Ações
- `salvage_item(item)`: remove só itens do inventário (equipado é recusado com aviso), soma a
  essência e emite mensagem/`inventory_changed`/`essence_changed`.
- `enchant_item(item)`: gasta a essência, rerola os afixos com `LootGenerator.reroll_affixes()`
  mantendo raridade e poder base; falha com aviso quando falta essência ou o item é Normal.
- `LootGenerator.reroll_affixes(rng, item)` limpa e regera a quantidade de afixos da raridade.
- RNG do encantamento é exposto (`GameState.item_rng`) para testes determinísticos.

### Ficha e vitrine
- Cabeçalho do inventário mostra `Essência: N`.
- Cada item tem `✦` (encantar, desabilitado sem essência/sem afixos) e `♻` (desmontar em dois
  cliques, com o valor no tooltip), além do `X` de descarte; os três botões são mutuamente
  exclusivos na confirmação.
- `tools/capture_sheet.tscn` define essência inicial e mostra os botões em `screenshots/sheet.png`.

## Validação
- `tools/verify.sh`: **320 verificações, 0 falhas** (piso `MIN_CHECKS = 310`).
- Novos testes: valor de desmontagem por raridade, ganho de essência e remoção do item, recusa de
  item equipado, encantamento sem essência falhando, custo descontado, número de afixos mantido,
  item Normal recusado, essência no save e “Essência:” na ficha.

## Limitações
- Não há receitas de crafting (criar item do zero) nem escolha de afixo desejado; o encantamento é
  um reroll completo.
- Essência não tem outro uso além de encantar e não entra na telemetria/resumo do andar.
- Ordenação de inventário e comparação por “hover” continuam pendentes.
