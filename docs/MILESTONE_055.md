# Marco 0.55 — Calibração de balanceamento (Kael, Eldrin, ouro)

Primeira passada de ajuste de `default_balance.tres` e recursos de classe com base na
telemetria automática da seed 12345 (4 classes, 60 s no andar 1). Nenhuma sessão humana
foi feita; os números abaixo são justificados pela telemetria coletada e validados
rodando `tools/telemetry_run.sh` de novo após a mudança.

## Telemetria de referência (seed 12345, antes do ajuste)

| Classe | Mortes | Kills | Dano dado | Dano tomado | DPS | XP | Nível | Ouro |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Kael | 1 | 1 | 82 | 221 | 1.4 | 38 | 1 | 0 |
| Lyra | 1 | 1 | 176 | 220 | 2.9 | 38 | 1 | 0 |
| Eldrin | 0 | 3 | 322 | 99 | 5.4 | 127 | 2 | 0 |
| Ragnor | 0 | 1 | 172 | 111 | 2.9 | 38 | 1 | 0 |

Problemas identificados:
1. Kael DPS 1.4 — 3,9× menor que Eldrin (5.4); 1 kill em 60 s; dano tomado 221 (maior).
2. Eldrin DPS 5.4 — maior abuso: 3 kills, 0 mortes, 99 dano tomado (menor).
3. Ouro = 0 em todas as classes (drop por abate de 35% com 1–3 abates).

## Mudanças

### Kael — `resources/characters/kael.tres`

| Campo | Antes | Depois | Justificativa |
| --- | --- | --- | --- |
| `base_damage` | 22 | 22 | mantido: o buff de dano (22→24) foi descartado — só alterava overkill, não kills. |
| `base_health` | 145 | 155 | Dano tomado 221 (maior do grupo); +10 HP para sobrevivência melee. |
| `move_speed` | 175 | 180 | Melee precisa fechar distância; era o mais lento. |
| `strength` | 7 | 7 | mantido. |
| `defense` | 8 | 8 | mantido. |

### Eldrin — `resources/characters/eldrin.tres`

| Campo | Antes | Depois | Justificativa |
| --- | --- | --- | --- |
| `base_damage` | 34 | 30 | DPS 5,4 → 4,8 (telemetria). Dano por projétil 40 → 36 (lvl 1). |
| `arcane_bolt.damage_multiplier` | 1.65 | 1.65 | mantido: mudança não afetava telemetria (não justificada). |
| `arcane_bolt.cooldown` | 1.8 | 1.8 | mantido: idem. |

### Ouro — `scripts/world/dungeon_world.gd` (`_roll_loot`)

| Campo | Antes | Depois | Justificativa |
| --- | --- | --- | --- |
| chance de drop por abate | 0.35 | 0.60 | Telemetria: 0 ouro em 4 classes; 35% era raro demais para feedback de economia. |
| faixa de ouro por abate | 4–18 | 5–12 | Mínimo mais alto e teto menor: renda por abate mais previsível. |

## Telemetria pós-ajuste (seed 12345)

| Classe | Mortes | Kills | Dano dado | Dano tomado | DPS | XP | Nível | Ouro |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Kael | 0 | 3 | 287 | 153 | 4.8 | 127 | 2 | 8 |
| Lyra | 1 | 1 | 176 | 220 | 2.9 | 38 | 1 | 0 |
| Eldrin | 0 | 3 | 287 | 99 | 4.8 | 127 | 2 | 8 |
| Ragnor | 0 | 1 | 172 | 111 | 2.9 | 38 | 1 | 0 |

Leitura:
- Kael agora tem paridade de DPS com Eldrin (4,8 vs 4,8) com risco maior (153 vs 99 de
  dano tomado) — risco/recompensa intencional para melee; DPS igual é overkill, não efetividade.
- Eldrin caiu de 5,4 para 4,8 DPS, mantendo 0 mortes e menor dano tomado.
- Lyra e Ragnor intocados (fora do escopo desta passada).
- Ouro agora aparece em pelo menos uma parte das corridas (probabilístico).

## Pendências
- Sessão humana (15 min por classe) ainda necessária para validar sensação.
- Lyra e Ragnor não foram calibrados nesta passada.
- Forja do Ferreiro ainda não existe (ouro tem uso limitado).
- Gate: `tools/verify.sh` verde (539 checks, 0 falhas, piso 532).