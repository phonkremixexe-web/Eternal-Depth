# Marco 0.38 — Chaves, altares e câmaras secretas

Objetivo: dar decisões de rota ao andar. Até aqui toda porta abria por combate e a masmorra não
tinha nada escondido.

## O que entrou

### Porta trancada e chave do andar
- `dungeon_generator.gd` escolhe uma **ponte** do grafo (um corredor cuja remoção separa o chefe
  da entrada) e marca a porta do lado bloqueado. A chave nunca fica atrás da própria porta: ela é
  sorteada entre as salas alcançáveis a partir da entrada com essa porta fechada.
- Layout determinístico por seed: mesma seed → mesma porta, mesma sala da chave.
- A porta trancada é um `StaticBody2D` próprio (`key_door`), separado das portas de combate, então
  limpar a sala não a abre. `F` perto dela chama `try_open_key_door()`.
- A chave é coletada por proximidade (46 px) e vai para `GameState.keys` (persistida no save).

### Câmara secreta
- Uma câmara menor (`SECRET_ROOM_SIZE` 300×240) é anexada a uma sala de combate em uma célula
  livre da grade, ligada por um corredor marcado como `secret`.
- O único acesso é uma **parede rachada** (`scripts/world/breakable_wall.gd`, 54 de vida): o ataque
  do herói a danifica e ela some ao chegar a zero.
- A câmara guarda um baú `secret_reward` (+90 ouro e loot de raridade alta) e aparece no minimapa
  com preenchimento próprio depois de revelada.
- `PlayerCharacter._resolve_attack()` agora considera o grupo `breakables`; só inimigos exigem
  linha de visão (a parede é o próprio alvo).

### Altares
- Um ou dois altares por andar em salas de combate/tesouro, com três bênçãos em `GameState.BUFFS`:
  **Fúria** (+30% dano), **Guarda** (+6 defesa) e **Vento** (+25% velocidade).
- Custo de risco: 20% da vida máxima, nunca abaixo de 1 de vida (`PlayerCharacter.spend_health`).
- Duração de 75 s (`tick_buffs` no `_physics_process` do mundo). O HUD mostra o efeito e o tempo.
- Buffs são limpos ao gerar um andar novo — não vazam para o andar seguinte.

## Verificação
- `tools/verify.sh`: **175 checks, 0 falhas**, `SMOKE RESULT: PASS`.
- Novos testes: porta/chave em 3 seeds fixas (chave alcançável sem a porta, sala trancada
  inalcançável sem chave e alcançável com ela), câmara secreta como beco sem saída fora do caminho
  principal, parede quebrável danificada pelo ataque, baú secreto, altar com custo de vida, derivado
  alterado, expiração do buff e limpeza ao trocar de andar.
- `tools/smoke_test.gd` agora tem um **piso de verificações** (`MIN_CHECKS`): se um erro de script
  abortar uma etapa, o teste falha em vez de passar com menos checks (foi assim que um erro de
  indentação passou batido antes de ser corrigido).
- Captura: `godot --path . res://tools/capture_secrets.tscn` → `screenshots/secrets.png`.

## Limitações
- Só existe uma porta com chave por andar e ela não tem animação de abertura.
- A parede quebrável é atingida só pelo ataque básico; habilidades não a afetam e o projétil não
  é bloqueado por ela.
- Não há indicação no minimapa de onde está a chave antes de visitar a sala.
- Sem áudio para porta, altar ou parede quebrando (Marco 0.39).
