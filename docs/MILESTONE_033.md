# Marco 0.33 — Arte real integrada (Knight, Thug e Survivor)

Os packs fornecidos em `Downloads/caracter` foram analisados e importados para o projeto.
O herói agora é o **HD Knight** e os dois vilões são o **Thug 16-bit** e o **HD Survivor**
(chefe). Nenhum placeholder é usado quando os arquivos estão presentes.

## O que foi analisado

| Arquivo | Personagem | Folhas | Frame | Papel |
| --- | --- | --- | --- | --- |
| `2D HD Character Knight.zip` | Knight HD | 1920×1024 | 128×128 | herói |
| `FREE Character 16-bit Thug Outlined.zip` | Thug | 512×512 | 64×64 | vilão |
| `FREE Character HD Survivor W Bike.zip` | Survivor HD | 1792×1024 | 128×128 | chefe |

Animações copiadas de cada pack: `Idle`, `Walk`, `Attack1` (o `Melee.png` do Knight
renomeado), `Die` e `TakeDamage`. A versão "With shadows" do Knight foi escolhida porque é a
única incluída na edição gratuita.

## Ordem real das linhas

Os packs ordenam as linhas como **`e, se, s, sw, w, nw, n, ne`** (leste no topo,
45° por linha, sentido horário). A ordem anterior (`s, sw, w, ...`) deixava o personagem
virado para o lado errado. Agora `CharacterSpriteSet.row_directions` guarda a ordem das
linhas e `CharacterSpriteSet.sector_name()` converte o setor do jogo (0 = sul) para o nome
da animação — as animações continuam se chamando `walk_se`, `idle_n`, etc.

## Correções de renderização

- **Escala:** `target_height` passou a significar a altura do **personagem**, medida pela
  caixa de pixels opacos do primeiro frame de `Idle.png` — antes a escala era calculada sobre
  o frame inteiro (128 px), o que deixava o personagem com 1/3 do tamanho desejado.
- **Pivô:** o `offset` local do `AnimatedSprite2D` é multiplicado pela escala do nó; a primeira
  versão multiplicava de novo, e todos os personagens flutuavam dezenas de pixels acima do
  próprio nó. Agora o pé do sprite cai exatamente na origem (teste de regressão no smoke test).
- **Filtro:** frames de até 64 px usam `TEXTURE_FILTER_NEAREST` (pixel art nítida); 128 px usam
  linear.
- **Facing com câmera girada:** inimigos agora convertem a direção do mundo para a direção de
  tela usando a rotação da câmera, igual ao jogador (antes só funcionava com a câmera em 0°).

## Combate com a arte nova

- Herói: `idle`, `walk`, `attack` e `hurt` por direção; o arco do golpe continua desenhado.
- Vilões: `idle`/`walk`, `attack` ao encostar no jogador e animação de `die` antes de liberar o
  nó (o nó sai do grupo `enemies` no mesmo instante, então salas destrancam sem atraso).
- Chefe: `attack` na resolução da investida/Nova Abissal, barra de vida e placa de fase
  desenhadas sobre o sprite, telegraph mantido.
- Flash de dano agora usa `modulate` no sprite (o `_draw` não desenha mais por cima da arte).

## Ferramentas

- `tools/capture_characters.tscn` → `screenshots/characters.png`: grade com as 8 direções de
  cada personagem. É a conferência visual de ordem de linhas, escala e pivô.
- `tools/verify.sh` agora falha se o smoke test não imprimir `SMOKE RESULT: PASS`; antes o
  motor saía com 0 mesmo quando o script do teste não carregava.
- `tools/smoke_test.gd`: **75 verificações**, incluindo ordem de linhas (leste = linha 0,
  sul = linha 2, oeste = linha 4, norte = linha 6), carregamento das folhas reais, altura final,
  pivô nos pés, morte animada do vilão e descoberta das pastas de inimigos.

## Limitações

- O Thug é 16-bit (64 px) e o chefe é HD (128 px); a mistura de estilos é do material enviado.
- A ordem das linhas foi validada visualmente nas 8 direções dos três personagens; se um pack
  novo usar outra ordem, basta editar `row_directions`.
- O Survivor está sozinho no sheet normal (`RideIdle`/`RideRun` não foram usados) — a moto não
  aparece.
- Sem sessão manual de jogo para avaliar sensação de combate; validação headless + capturas.
