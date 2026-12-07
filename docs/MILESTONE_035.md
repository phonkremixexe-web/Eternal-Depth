# Marco 0.35 — Esquiva, bloqueio e stamina

O combate tinha telegraph; agora tem resposta do jogador. Rolar é a defesa contra o golpe
armado e o escudo segura o dano pagando stamina.

![Esquiva](screenshots/dodge.png)

## Entregue

- Ações novas em `project.godot`: `dodge` (Shift / gamepad B) e `block` (botão direito / LB),
  e gamepad A no `attack`. Conferido com `InputMap.action_get_events`.
- Duas folhas novas do pack do Knight: `Rolling.png` (rolamento) e `ShieldBlockMid.png`
  (guarda), integradas como estados `roll` e `block` do `DirectionalSprite`
  (`CharacterSpriteSet.roll_candidates` / `block_candidates`).
- `PlayerCharacter`:
  - **Stamina** (100): regenera 20/s após 0,9 s sem gastar.
  - **Esquiva**: 22 de stamina, 0,32 s de rolamento, **0,22 s de i-frames**, cooldown de 0,55 s
    e velocidade 2,7×. A direção vem do input (ou do `facing` se parado).
  - **Bloqueio**: mantém a guarda, anda a 45% da velocidade, drena 9/s, reduz o dano para 30%
    e custa 12 de stamina por golpe absorvido. Sem stamina, a guarda quebra (`GUARDA QUEBRADA`)
    com 0,7 s de trava.
  - Atacar fica bloqueado durante esquiva e guarda; o golpe pendente é cancelado.
  - `take_damage` ignora dano durante os i-frames da esquiva e aplica a redução da guarda.
- HUD: linha e barra de stamina (fica alaranjada abaixo de 30%) e novo texto de controles.

## Validação

`tools/verify.sh`: **94 verificações, 0 falhas**. Novas cobrem:
- herói tem animação `roll_*` e `block_*`;
- esquiva inicia com stamina cheia, gasta stamina, concede i-frames (dano ignorado), não pode ser
  repetida em sequência, termina no tempo e o i-frame acaba junto;
- fora do i-frame o dano volta a valer;
- bloqueio reduz o dano em mais da metade e consome stamina;
- stamina regenera depois do atraso.

Captura `tools/capture_dodge.tscn` → `screenshots/dodge.png` (`iniciou=true rolando=true
stamina=78`).

## Limitações

- Não há animação de bloqueio inicial (`ShieldBlockStart`); a guarda entra direto no loop `Mid`.
- A guarda não reflete projéteis (ainda não existem projéteis — ver Marco 0.36).
- Sem som de esquiva/bloqueio (Marco 0.39).
- Balanceamento (custos, i-frames, redução) validado headless; falta sessão manual.
