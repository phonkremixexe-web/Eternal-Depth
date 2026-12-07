# Checklist de sessão manual — Eternal Depths

Rode com janela (`godot --path . -- --seed=12345`) para reproduzir o andar. Use um save de teste
(ou apague `user://eternal_depths_save.json`) e registre o que sentiu, não só o que quebrou.

## Antes de jogar
- [x] `tools/verify.sh` verde (último gate: 581 verificações, 0 falhas, piso 580; Godot 4.7.2).
- [x] Abrir `resources/balance/default_balance.tres` e conferir os números que serão testados.
- [x] Anotar seed, classe escolhida e versão do Godot.

## Registro manual rápido — build Windows atualizado (06/12/2026)

O usuário abriu o atalho `Eternal Depths - Teste` e informou que tudo parece funcionar. A captura mostra uma partida ativa, sem a spritesheet espalhada, com o personagem Kael na sala 2.

| Build/plataforma | Seed | Classe | Estado visível | Observação |
| --- | --- | --- | --- | --- |
| `build/eternal_depths.exe` / Windows | 589504 | Kael | Nível 1, 189/195 vida, 89/100 stamina, 11 ouro, inventário 1/24 | Entrada em partida confirmada; sem bug visual reportado. Overlay de monitoramento externo cobre parte superior esquerda da captura. |

Este registro comprova inicialização e uma checagem curta de gameplay, **não** substitui o roteiro completo de aproximadamente 15 minutos por classe. As notas de sensação e testes de chefe/segredos/descida ainda estão pendentes.

## Dados de telemetria automática (Marco 0.49 — bridge)

Coletados via `tools/telemetry_run.sh --seed=12345` (headless, fixed-fps 120). Cada classe jogou sozinha
por 60 s no andar 1. Os números servem de referência para a sessão humana.

| Classe | Andar | Tempo | Salas | Mortes | Kills | Dano dado | Dano tomado | Ouro | XP | DPS | Nível |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Kael | 1 | 60.0s | 1 | 1 | 1 | 82 | 221 | 0 | 38 | 1.4 | 1 |
| Lyra | 1 | 60.0s | 2 | 1 | 1 | 176 | 220 | 0 | 38 | 2.9 | 1 |
| Eldrin | 1 | 60.0s | 1 | 0 | 3 | 322 | 99 | 0 | 127 | 5.4 | 2 |
| Ragnor | 1 | 60.0s | 2 | 0 | 1 | 172 | 111 | 0 | 38 | 2.9 | 1 |

### Observações da telemetria

Os resultados acima são a linha de base histórica anterior aos ajustes do Marco 0.55; não descrevem o balanceamento atual.

- **Eldrin** é a classe mais forte no andar 1: 3 kills, 0 mortes, DPS 5.4, nível 2. Pode precisar de nerf ou os inimigos de alcance são fracos demais.
- **Kael** morreu 1 vez com apenas 1 kill e DPS 1.4 — o mais fraco. Pode precisar de buff ou a IA agressiva demais para melee.
- **Lyra e Ragnor** empatados em DPS (2.9) e XP (38), mas Lyra morreu e Ragnor não.
- **Dano tomado** alto para Kael (221) e Lyra (220) vs Eldrin (99) — inimigos de curto alcance (Kael/Lyra) sofrem mais.
- **Ouro = 0** em todas as classes no andar 1 — pode ser normal (primeiro andar, sem baús?) ou bug de drop.
- **Tempo de 60s** é o timeout do telemetry_run; a sessão humana pode levar mais.

### Ajustes aplicados no Marco 0.55 (pendentes de validação humana)

1. Kael: vida base 145→155 e velocidade 175→180; dano base 22 foi mantido.
2. Eldrin: dano base 34→30. Multiplicador e cooldown de `arcane_bolt` foram mantidos (1.65 e 1.8 s).
3. Ouro: chance de drop 0.35→0.60 e faixa 4–18→5–12.

## Telemetria automática adicional — duas seeds (Godot 4.7.2, 60 s por corrida)

Executada após os ajustes documentados no Marco 0.55. São corridas de bot e não substituem o teste humano.

| Seed | Classe | Salas | Mortes | Kills | Dano dado | Dano tomado | Ouro | XP | DPS | Nível |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 54321 | Kael | 1 | 1 | 2 | 144 | 204 | 0 | 62 | 2.4 | 1 |
| 54321 | Lyra | 2 | 1 | 2 | 190 | 230 | 0 | 72 | 3.2 | 1 |
| 54321 | Eldrin | 1 | 2 | 4 | 288 | 231 | 5 | 134 | 4.8 | 2 |
| 54321 | Ragnor | 1 | 1 | 4 | 296 | 244 | 5 | 134 | 4.9 | 2 |
| 98765 | Kael | 1 | 0 | 2 | 164 | 0 | 16 | 72 | 2.7 | 1 |
| 98765 | Lyra | 1 | 0 | 2 | 176 | 0 | 16 | 72 | 2.9 | 1 |
| 98765 | Eldrin | 1 | 0 | 2 | 164 | 0 | 16 | 72 | 2.7 | 1 |
| 98765 | Ragnor | 1 | 0 | 2 | 172 | 0 | 16 | 72 | 2.9 | 1 |

Leitura cautelosa: a seed 54321 produziu combates mais longos e mortes para todas as classes; na 98765, todas limparam duas ameaças sem dano recebido. Essa variação mostra que duas seeds não bastam para concluir equilíbrio por classe. Nenhum número foi alterado com base apenas nessas amostras.

## Correção de identidade das classes — 07/12/2026

O relato manual de que os quatro personagens pareciam ter os mesmos ataques e status levou à revisão do fluxo. A vida final já era diferente, mas a fórmula produzia dano quase igual (36–38); e o ataque básico era um golpe corpo a corpo comum para todos. “Projétil Arcano” e “Tiro Certeiro” também causavam dano instantâneo; agora viajam até o alvo, aplicando seus status no impacto.

| Classe | Vida inicial derivada* | Dano inicial derivado* | Ataque básico |
| --- | ---: | ---: | --- |
| Kael | 195 | 36 | Corpo a corpo, alcance 92, intervalo 0,58 s |
| Lyra | 120 | 45 | Corpo a corpo rápido, alcance 68, intervalo 0,28 s |
| Eldrin | 110 | 48 | Projétil arcano, alcance 340, intervalo 0,72 s |
| Ragnor | 140 | 41 | Projétil, alcance 300, intervalo 0,48 s |

*Sem equipamento, bônus de andar ou progressão; atributos iniciais aplicados. A seleção e o HUD agora identificam tipo de ataque, dano e habilidades 1/2. O gate pós-correção passou com 596 verificações, zero falhas (piso 580); o build Windows foi reexportado. As verificações exercitam configuração real do jogador para as quatro classes. O usuário ainda precisa validar visualmente os ataques e sentir o balanceamento no build atualizado.

## Hierarquia de texto — RichTextLabel nativo (07/12/2026)

Sem importar o addon RichText3D, a ficha passou a usar texto rico nativo para cabeçalhos e valores de atributos; a seleção destaca stats, ataque e teclas de habilidades; o HUD destaca nível, recursos, vida e ataques. `screenshots/sheet.png` foi capturada com janela para revisão visual. `tools/verify.sh`: 601 verificações, 0 falhas, piso 580. Nenhuma lógica de atributos, inventário ou combate foi alterada nesta etapa.

## Roteiro (≈15 min)
1. **Seleção e entrada** — escolher classe, confirmar que o HUD mostra vida/stamina e que a
   entrada é reconhecível no minimapa.
2. **Movimento e câmera** — WASD, Q/E e zoom; a leitura do cenário continua boa com a câmera girada?
3. **Combate comum** — telegraph dá para esquivar andando? Rolamento (Shift) e bloqueio (botão
   direito) respondem? Stamina volta rápido/lento demais?
4. **Atirador e elite** — projétil telegrafado é justo? Elite se destaca à distância?
5. **Ficha (Tab)** — distribuir um ponto, equipar/desequipar, fechar; o jogo despausa certo?
6. **Pausa (Esc)** — abrir/fechar, mexer nos volumes (som muda na hora?), sair e voltar à seleção.
7. **Chave, altar e segredo** — porta trancada avisa? Custo do altar é sentido? Parede secreta
   é encontrável sem sorte absurda?
8. **Chefe** — fases telegrafadas, leitura da barra, dificuldade percebida.
9. **Fim de andar** — resumo (tempo, mortes, dano tomado, ouro, XP) faz sentido? Escadas com F.
10. **Andar 2** — inimigos mais fortes são notados? Algum bug de estado ao recarregar a cena?

## Sensação (marque 1–5)
- [ ] Velocidade do herói ( )  •  [ ] Justiça dos telegraphs ( )  •  [ ] Custo da stamina ( )
- [ ] Dano dos inimigos no andar 1 ( ) e no andar 2 ( )
- [ ] Clareza do resumo de andar ( )  •  [ ] Volume de SFX/música ( )

## Bugs e ajustes
| # | Onde | O que aconteceu | Esperado | Severidade |
|---|------|-----------------|----------|------------|
|   |      |                 |          |            |

## Telemetria para colar aqui
Copie a linha `[TELEMETRIA]` impressa ao derrotar o chefe:

```
[TELEMETRIA-AUTO] seed=12345 classe=kael andar=1 tempo=60.0s salas=1 mortes=1 kills=1 dano_dado=82 dano_tomado=221 ouro=0 xp=38 dps=1.4 nivel=1
[TELEMETRIA-AUTO] seed=12345 classe=lyra andar=1 tempo=60.0s salas=2 mortes=1 kills=1 dano_dado=176 dano_tomado=220 ouro=0 xp=38 dps=2.9 nivel=1
[TELEMETRIA-AUTO] seed=12345 classe=eldrin andar=1 tempo=60.0s salas=1 mortes=0 kills=3 dano_dado=322 dano_tomado=99 ouro=0 xp=127 dps=5.4 nivel=2
[TELEMETRIA-AUTO] seed=12345 classe=ragnor andar=1 tempo=60.0s salas=2 mortes=0 kills=1 dano_dado=172 dano_tomado=111 ouro=0 xp=38 dps=2.9 nivel=1
```
