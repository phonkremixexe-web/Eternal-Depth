# Marco 0.37 — Atributos, inventário e equipamento

O jogo tinha pontos que acumulavam sem uso e loot que virava contador. Agora existe ficha,
quatro slots de equipamento e atributos derivados de verdade.

![Ficha do personagem](screenshots/sheet.png)

## Entregue

- **`GameState`**: bases da classe (`class_base_health/damage/speed`), `derived()` (vida, dano,
  defesa e velocidade finais), `spend_point()`, `equip()`, `unequip()`, `equip_slots()` e sinais
  `equipment_changed` / `derived_changed`. Equipamento e bases entram no save.
- **`PlayerCharacter`**: `apply_derived()` recalcula vida, dano, defesa e velocidade; escuta
  `derived_changed`; o dano do golpe usa o valor derivado (a força não é somada duas vezes) e a
  redução de dano usa a defesa derivada (com armadura).
- **Ficha do personagem** (`scenes/ui/character_sheet.tscn` + `scripts/ui/character_sheet.gd`):
  abre com **Tab**, pausa o jogo, mostra derivados, distribui pontos com `+`, equipa/desequipa
  nos slots Arma/Armadura/Amuleto/Anel e lista o inventário. Instanciada na `main.tscn`.
- **Loot** já nasce com `type` igual ao slot (`weapon`, `armor`, `amulet`, `ring`) e `power`,
  então pode ser equipado direto.
- **Isolamento de save**: `SaveManager.save_path` é configurável; smoke test e capturas usam
  arquivos próprios (`user://smoke_test_save.json`, `user://capture_save.json`) e nunca tocam o
  save do jogador. O teste também fixa `GameState.dungeon_seed` para não depender do andar salvo.

## Validação

`tools/verify.sh`: **118 verificações, 0 falhas**. Novas cobrem:
- gastar ponto em vitalidade aumenta a vida máxima e consome o ponto;
- equipar arma aumenta o dano e o item sai do inventário;
- trocar de arma devolve a anterior ao inventário;
- save → load preserva equipamento e o dano do jogador segue os derivados;
- a ficha abre pausando o jogo e fecha despausando.

Captura `tools/capture_sheet.tscn` → `screenshots/sheet.png` (`vida=185 dano=48`).

## Limitações

- Itens continuam em dicionários (`ItemData` não é usado ainda); a migração fica para o 0.38/0.40.
- Não há comparação lado a lado com o item equipado nem limite de inventário.
- Armas/armaduras não têm aparência no sprite (sem troca visual).
- Sem afixos, conjuntos ou crafting (Marco 0.4).
