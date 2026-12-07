# Marco 0.44 — Excelência pós-60 e dificuldades

Concluído no Godot 4.7.2 (Marco 0.4 — Progressão).

## Entregas

### Excelência
- `GameState.MAX_LEVEL = 60`: ao chegar ao nível 60, o XP extra passa a valer Excelência
  (`excellence_level`, teto `EXCELLENCE_MAX = 10`).
- `excellence_required(n)` = 600 + 150 × (n − 1); cada nível dá 1 `excellence_points`.
- `EXCELLENCE_TRACKS`: Dano (+2 por ponto), Vida (+10) e Defesa (+1), somados em `derived()`.
- `spend_excellence(track)` desconta o ponto, atualiza os derivados e avisa o jogador.
- HUD mostra “Excelência N | XP x/y” no nível 60 em vez de “Nível 60”.
- Ficha ganha a seção **EXCELÊNCIA** (só no nível 60) com pontos e as três trilhas.

### Dificuldades
- `DIFFICULTY_LABELS` (Normal, Pesadelo, Tormento, Infernal) e
  `DIFFICULTY_SCALE` (1,0 / 1,35 / 1,7 / 2,1).
- Liberadas no nível 60 (`can_choose_difficulty()`), escolhidas na ficha e persistidas no save.
- `difficulty_scale()` multiplica a escala do andar; `apply_difficulty(stats)` escala vida e dano
  de inimigos e chefes no spawn (XP não muda). A escolha vale para o próximo andar.
- HUD mostra a dificuldade atual quando não é Normal.

### Save e validação
- `excellence_level`, `excellence_points`, `excellence` e `difficulty` no `to_save_data`, com
  `clampi` na leitura (saves antigos continuam válidos).
- Captura nova: `tools/capture_excellence.tscn` grava `screenshots/excellence.png`.
- `tools/verify.sh`: **333 verificações, 0 falhas** (piso `MIN_CHECKS = 325`).

## Limitações
- A dificuldade vale para inimigos/chefes gerados depois da escolha, sem reescalar a sala atual.
- Excelência não tem árvore, escolhas exclusivas nem custo de respec; pontos são permanentes.
- Recompensa (XP/ouro) não aumenta com a dificuldade.
- A sessão manual de `docs/SESSAO_QA.md` continua pendente para calibrar esses números.
