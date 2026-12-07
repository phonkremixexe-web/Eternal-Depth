# Marco 0.50 — Identidade das classes, status e habilidades

Objetivo: dar a cada classe uma habilidade assinatura e uma progressão própria,
sem quebrar os controles nem o balanceamento já validado.

## Entregas

### Efeitos de status nos inimigos
- `scripts/effects/status_effect.gd`: tabela única com `poison`, `burn`, `slow` e `stun`
  (rótulo, cor, dano por tick, multiplicador de velocidade).
- `DungeonEnemy.apply_status(id, duração, intensidade)`, `has_status`, `is_stunned`,
  `status_speed_multiplier`, `active_status_ids` e `clear_statuses`.
- Tick de 1 s para veneno/queimadura dentro de `_physics_process`; lentidão reduz a
  velocidade efetiva (`effective_speed()`); atordoamento zera movimento e ações.
- Status expiram sozinhos, são renovados por uma nova aplicação e não acumulam dano.

### Habilidades por classe
| Classe | Tecla 1 | Tecla 2 |
| --- | --- | --- |
| Kael | Golpe de Escudo (atordoa 0,8 s) | Juramento do Guardião (área, atordoa 1,2 s) |
| Lyra | Corte Venenoso (veneno 4 s) | Passo Sombrio (atordoa 0,8 s) |
| Eldrin | Projétil Arcano (queimadura 2,5 s) | Nova Gélida (lentidão 3 s) |
| Ragnor | Tiro Certeiro (lentidão 3 s) | Armadilha de Lança (área, queimadura 4 s) |

- `SkillData` ganhou `status_id`, `status_duration` e `status_power`; o
  `SkillController` aplica o status em cada alvo atingido (área ou alvo único).
- `PlayerCharacter._load_starting_skills()` registra todos os `.tres` de
  `resources/skills/`; as teclas 1/2 usam `CharacterClassData.starting_skill_ids`.
- Novos `.tres`: `guardian_oath`, `quick_slash`, `shadow_step`, `quick_shot`, `spear_trap`.

### Árvore de habilidades
- `GameState.SKILL_TREE`: 3 nós por classe (níveis 5, 12 e 20) com bônus em dano,
  vida, defesa ou velocidade.
- `skill_points` ganha 1 ponto por nó, no nível do próprio nó (`skill_point_levels()`);
  `unlock_skill_node()` exige nível e ponto. Antes era 1 a cada 5 níveis: 12 pontos até o
  nível 60 para 3 nós, deixando 9 sem uso. `_clamp_skill_points()` descarta sobras de saves
  antigos ao carregar.
- Bônus entram em `derived()` via `skill_bonuses()`; `skill_nodes` e `skill_points`
  persistem no save (compatível com saves antigos).
- Seção **HABILIDADES** na ficha (Tab) lista os nós, o custo e o estado aprendido.

## Validação

- `tools/verify.sh`: `CHECKS: 441  FAILURES: 0`, `SMOKE RESULT: PASS`, `GATE_EXIT:0`.
- Testes novos em `tools/smoke_test.gd` (`_test_skills_and_status`): nó exige ponto e
  nível, bônus aparece em `derived()`, ponto é gasto uma vez, save/load preserva o nó,
  status aplica/expira/limpa e o tick de veneno tira vida.
- Piso `MIN_CHECKS` subiu para 430.

## Limitações

- Status aparecem no inimigo por comportamento (lentidão, atordoamento, dano), sem
  ícone dedicado no HUD; o jogador ainda não recebe status de inimigos.
- Os três nós por classe são bônus passivos; nenhum desbloqueia habilidade nova ainda.
- Lyra, Eldrin e Ragnor continuam usando a folha do Knight até os packs de personagem
  entrarem.
