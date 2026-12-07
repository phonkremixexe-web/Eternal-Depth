# Marco 0.32 — Personagens com sprites 8 direções

Integração pronta para receber os packs da SmallScaleInt. **Os arquivos licenciados não
foram incluídos** (não é permitido redistribuí-los e o download exige a conta de quem baixa).
Enquanto eles não estiverem em `assets/characters/`, o jogo segue com placeholders.

## Entregue

- `scripts/data/character_sprite_set.gd`: configuração de um conjunto de spritesheets
  (pasta, tamanho de frame, ordem das direções, FPS por estado, altura final, offset).
- `scripts/visuals/directional_sprite.gd`: `AnimatedSprite2D` que monta `SpriteFrames` em
  tempo de execução a partir de folhas com uma linha por direção, gerando animações
  `idle_<dir>`, `walk_<dir>`, `attack_<dir>`, `die_<dir>` e `hurt_<dir>`.
  - Detecta o tamanho do frame pela altura da folha (128×128 do pack HD, 64×64 do pack normal).
  - Procura PNGs na pasta e em uma subpasta (ex.: `Spritesheets/`).
  - Converte a direção no mundo para a direção de tela considerando a rotação da câmera.
- Jogador: usa `assets/characters/hero/` (ou `sprite_folder` do `CharacterClassData`);
  mantém o arco do golpe e o flash de invulnerabilidade por cima do sprite.
- Inimigos: `assets/characters/enemies/<personagem>/` distribuídos por arquétipo em ordem
  alfabética; a última pasta vira o chefe. Telegraphs do chefe continuam desenhados por cima
  do sprite.
- Sem arquivos: `DirectionalSprite.apply()` retorna `false` e o desenho placeholder continua.
- Fotografia/estado de animação por movimento, ataque, idle e direção relativa à câmera.

## Validação

- `tools/smoke_test.tscn` gera folhas sintéticas em `user://sprite_test` (8 linhas × N colunas),
  aplica no herói e em um inimigo e verifica: animações por direção, contagem de frames,
  mapeamento de setores (sul = 0, noroeste = 3, leste = `walk_e`) e fallback sem sprites.
- `CHECKS: 54  FAILURES: 0`.

## Limitações

- A ordem real das linhas de direção dos packs precisa ser conferida visualmente na primeira
  execução; se estiver trocada, ajuste `direction_names` (padrão `s, sw, w, nw, n, ne, e, se`).
- Escala/offset (`target_height`, `offset`) podem precisar de ajuste fino com a arte real.
- Os nomes de pasta dos inimigos são livres; a distribuição por arquétipo é automática.
- Nenhum arquivo de arte de terceiros foi baixado, versionado ou redistribuído.
