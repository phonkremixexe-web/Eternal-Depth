# Marco 0.31 — Exploração e leitura de combate

Primeiro marco validado com o próprio motor (Godot 4.7.2, headless + captura de tela), não apenas escrito.

## Entregue

### Masmorra com grafo ramificado e walls reais
- `scripts/world/dungeon_generator.gd` (novo): grafo determinístico por seed, 7–9 salas em grade,
  garantia de conectividade, 25% de chance de rota alternativa entre salas vizinhas.
- Salas com colisão de verdade: `StaticBody2D` com segmentos de parede e vãos de porta
  (camada física 4). Jogador e inimigos agora colidem com paredes.
- Corredores são pisos retangulares alinhados às portas (sem sobreposição de salas).
- Tipos de sala: entrada, combate, câmara do tesouro e santuário do chefe.

### Portas com bloqueio por combate
- Ao entrar numa sala com inimigos, as portas fecham (barra vermelha + colisão) e reabrem
  quando a sala é limpa. O santuário do chefe segue a mesma regra.
- Sala de tesouro tem baú melhor e, às vezes, um guarda.

### Leitura de combate
- Armadilhas viraram nós (`scripts/world/dungeon_trap.gd`) com estados
  repouso → telegraph (anel pulsante + "!") → dano → recarga.
- Armadilhas podem ser desarmadas com **F** enquanto estão em repouso (de fora do raio de disparo).
- Chefe com padrões telegrafados: investida e Nova Abissal, desbloqueadas por fase
  (fase 2 em 65% e fase 3 em 30% de vida), com janela de recuo após cada golpe.
- Linha de visão: ataques do jogador, dano de contato e AoE do chefe não atravessam paredes.
- Feedback: flash branco ao acertar inimigo, arco de golpe do jogador, piscada de invulnerabilidade.

### Minimapa gráfico e HUD
- `scripts/ui/minimap.gd` (novo): salas desenhadas com fog of war, fronteira revelada,
  marcador do jogador com cone de câmera, ícones de chefe/tesouro e seed exibida.
- HUD substitui o minimapa textual e mantém XP, nível, ouro, pontos e vida.

### Correções de bugs encontrados na validação
- Morte do jogador teleportava para `Vector2.ZERO` (fora da masmorra); agora renasce na entrada com vida cheia.
- Chefe não tinha `room_index` e não participava do bloqueio de sala.
- HUD com indentação inválida em `info_label.text`.
- `Player.revive_full()` e invulnerabilidade curta após dano/renascimento.

## Validação executada
- `tools/verify.sh`: import + `tools/smoke_test.tscn` (43 verificações, 0 falhas).
- Captura real de tela em `screenshots/gameplay.png` (1280×720) com checagem de conteúdo.

## Limitações que continuam
- Ainda não há salas secretas, portas com chave nem altares.
- Layout em grade sem salas de tamanhos variados; sem salas em L.
- Pontos de atributo acumulam, mas ainda não há tela para distribuí-los (Marco 0.4).
- Inimigos comuns usam perseguição simples, sem ataques próprios.
- Sprites continuam placeholders desenhados por código.
