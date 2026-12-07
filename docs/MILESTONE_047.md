# Marco 0.47 — Eventos de andar e tarefas diárias locais

Concluído no Godot 4.7.2 (Marco 0.5 — Automação e eventos, parte local).

## Entregas

### Eventos de andar
- `GameState.EVENTS`: Fúria Abissal (+15% dano), Guarda Antiga (+3 defesa), Vigor Antigo (+15 vida)
  e Névoa Densa (−12% velocidade).
- O mundo sorteia o evento de forma determinística pela seed (`seed + 4242`) em
  `_roll_floor_event()`, mostra a mensagem “Evento do andar: …” e o HUD exibe “Evento: …”.
- `floor_event_bonuses()` entra em `derived()`; o evento persiste no save e é limpo ao descer.
- `set_floor_event()` normaliza ids desconhecidos para vazio e recalcula os derivados.

### Tarefas diárias locais
- `GameState.DAILY_TASKS`: limpar 3 salas (+8 essência), derrotar 15 inimigos (+10) e coletar
  5 itens (+6), com recompensa automática uma única vez por dia.
- `daily_progress` (progresso/claimed por id) e `daily_date` (AAAA-MM-DD) no save; a troca de dia
  reinicia tudo. `date_override` permite testes/capturas sem depender do relógio.
- Progresso alimentado pelos caminhos reais de gameplay: morte de inimigo, sala limpa e coleta
  (manual ou automática) de loot.
- Menu de pausa ganhou “Tarefas diárias” com a lista, progresso e recompensa; o estado também
  pode ser lido em `daily_task_lines()`.

## Validação
- `tools/verify.sh`: **365 verificações, 0 falhas** (piso `MIN_CHECKS = 355`).
- Novos testes: eventos definidos, rótulo, bônus de dano/defesa/vida/velocidade, id inválido,
  persistência do evento; criação/reset das tarefas por data, conclusão e recompensa única,
  progresso no save e menu de pausa com “TAREFAS DIÁRIAS”.
- Captura `screenshots/pause.png` regenerada e inspecionada: HUD com “Evento: Fúria Abissal” e o
  botão “Tarefas diárias” sem estourar o painel.

## Limitações
- Tarefas semanais não existem; só diárias locais (sem servidor).
- Não há rotinas de combate automáticas (decisão de design pendente).
- Os eventos são só de estatística; não há eventos de sala com escolhas/eventos narrativos.
- Sessão manual de `docs/SESSAO_QA.md` continua pendente para calibrar eventos e recompensas.
