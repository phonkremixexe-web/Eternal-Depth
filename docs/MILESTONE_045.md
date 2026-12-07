# Marco 0.45 — Forja de itens e encantamento dirigido

Concluído no Godot 4.7.2 (fecha as pendências de craft do Marco 0.4).

## Entregas

### Forja
- `GameState.craft_item(slot, raridade)` cria um item do slot/raridade pedidos pagando essência;
  recusa slot inválido, raridade Normal (sem afixos) e essência/inventário insuficientes.
- `CRAFT_COST = [0, 0, 20, 32, 48]` (Normal/Mágico/Raro/Lendário/Mítico); só Mágico ou melhor.
- `LootGenerator.create(rng, nível, slot, raridade, sets)` gera item de raridade fixa com os
  afixos da raridade e a mesma chance de peça de conjunto do loot normal; `roll()` reusa
  `_build()`, sem duplicar a montagem do item.

### Encantamento dirigido
- `GameState.enchant_item(item, preferred_stat)` mantém o custo por raridade e, quando um stat é
  pedido (`damage`/`health`/`defense`), garante o **primeiro afixo** nesse stat usando
  `LootGenerator.roll_affix_for()`; sem preferência, é o reroll completo anterior.
- `LootGenerator._affix_value()` centraliza o cálculo do valor por stat.

### Ficha
- Seção **FORJA** com `Essência`, seletores de slot e raridade, botão “Forjar (custo)” e seletor
  “Encantar buscando:” (Aleatório/Dano/Vida/Defesa) usado pelos botões `✦` de cada item.
- Painel 680×700 com margens de 12 e `ScrollContainer` para caber atributos + conjuntos + forja +
  inventário; `content` com separação 4.
- `tools/capture_sheet.tscn` mostra a forja habilitada (`Essência: 30`).

## Validação
- `tools/verify.sh`: **343 verificações, 0 falhas** (piso `MIN_CHECKS = 335`).
- Novos testes: forja cria slot/raridade e afixos corretos, cobra essência, falha sem essência,
  com slot inválido e com Normal; encantamento dirigido põe o stat escolhido no primeiro afixo sem
  mudar a quantidade; ficha mostra `FORJA` e “Encantar buscando:”.
- Captura `screenshots/sheet.png` inspecionada visualmente (forja, botão desabilitado por essência
  insuficiente e lista de itens sem cortes).

## Limitações
- A forja usa o nível do personagem para o poder base; não há receitas com materiais nem escolha de
  nome/afixos múltiplos na criação.
- Encantamento dirigido fixa só o primeiro afixo; os demais continuam aleatórios.
- Sem reescalonamento da sala atual ao trocar dificuldade e sem recompensa extra por dificuldade.
- Sessão manual de `docs/SESSAO_QA.md` continua pendente para calibrar custos e multiplicadores.
