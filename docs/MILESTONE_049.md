# Marco 0.49 — Sessão de QA e calibração

## Estado

Implementado parcialmente: telemetria automática coletada via `tools/telemetry_run.sh` para as 4 classes
no andar 1 com seed 12345. A sessão humana completa (15 min por classe) ainda depende do usuário.

## Telemetria coletada

| Classe | Mortes | Kills | Dano dado | Dano tomado | DPS | XP | Nível |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Kael | 1 | 1 | 82 | 221 | 1.4 | 38 | 1 |
| Lyra | 1 | 1 | 176 | 220 | 2.9 | 38 | 1 |
| Eldrin | 0 | 3 | 322 | 99 | 5.4 | 127 | 2 |
| Ragnor | 0 | 1 | 172 | 111 | 2.9 | 38 | 1 |

## Ajustes sugeridos (pendente de validação humana)

1. Kael DPS muito baixo (1.4) — considerar aumentar dano base ou reduzir cooldown de ataque
2. Eldrin DPS muito alto (5.4) — considerar reduzir dano do projétil ou aumentar cooldown
3. Kael dano tomado alto (221) — pode indicar que melee é muito punido no andar 1
4. Ouro = 0 em todas as classes — verificar se é normal (primeiro andar) ou bug de drop

## O que foi feito

- `docs/SESSAO_QA.md` preenchido com dados de telemetria automática
- Telemetria para todas as 4 classes coletada
- Ajustes sugeridos documentados (pendentes de validação humana)

## O que falta (sessão humana)

- Jogar 15 min por classe com janela
- Preencher sensação (1-5) e bugs
- Ajustar `default_balance.tres` com justificativa
- Marcar 0.40 como concluído no roadmap

## Aceite parcial

- Telemetria coletada e documentada
- Ajustes sugeridos listados
- `verify.sh` verde (524 checks, 0 falhas)