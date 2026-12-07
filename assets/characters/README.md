# Personagens (sprites 8 direções)

Sprites reais dos packs da [SmallScaleInt](https://smallscaleint.itch.io/) já integrados.
O carregador também aceita substituições: se faltar arquivo, cada personagem volta ao
placeholder desenhado por código (sem erro, sem tela vazia).

## Estado atual

```
assets/characters/
├── hero/                         # HD Knight (pack HD, frames 128x128)
│   ├── Idle.png  Walk.png  Attack1.png   (Attack1 = Melee.png do pack)
│   └── Die.png   TakeDamage.png
└── enemies/
    ├── 1_thug/                   # FREE Character 16-bit Thug (frames 64x64)
    │   └── Idle.png  Walk.png  Attack1.png  Die.png  TakeDamage.png
    └── 2_survivor/               # FREE Character HD Survivor (frames 128x128) — chefe
        └── Idle.png  Walk.png  Attack1.png  Die.png  TakeDamage.png
```

- **Herói:** Knight HD (`assets/characters/hero`) — a classe Kael (Guardião) é a mais alinhada;
  qualquer classe usa estas folhas enquanto `CharacterClassData.sprite_folder` estiver vazio.
- **Vilões:** `1_thug` (corpo a corpo) e `2_survivor`. As pastas são distribuídas em ordem
  alfabética entre os três arquétipos e a **última** vira o chefe — por isso o survivor é o chefe.
- Nomes reconhecidos: `Idle.png`, `Walk.png` (ou `Run.png`), `Attack1.png` (ou `Melee.png`,
  `Attack.png`, `Special1.png`), `Die.png`, `TakeDamage.png`.
- Subpastas (ex.: `Spritesheets/With shadows/`) também são aceitas.

## Formato

- Uma linha por direção (8 linhas) e N colunas de frames; frame deduzido da altura (`altura / 8`).
- **Ordem real das linhas dos packs:** `e, se, s, sw, w, nw, n, ne`
  (leste no topo, girando no sentido horário). Definida em `CharacterSpriteSet.row_directions`;
  as animações no jogo são nomeadas por direção (`walk_se`, `idle_n`, ...).
- Escala: `target_height` é a altura final **do personagem**, não do frame. A altura real dos
  pixels opacos é medida no primeiro frame de `Idle.png` e o pé do sprite é ancorado na origem
  do nó (então o personagem pisa no chão em vez de flutuar).
- Ajustes por pack: `target_height`, `offset`, `*_fps` e `nearest_filter` em
  `scripts/data/character_sprite_set.gd`. Frames até 64 px usam filtro nearest automaticamente
  (pixel art nítida); 128 px usam linear.
- Alturas atuais: herói 58 px (`player.gd`), vilão 44 px e chefe 78 px (`dungeon_world.gd`).
- Depois de adicionar/trocar arquivos rode `godot --headless --path . --import` (ou abra o editor).

## Conferir visualmente

```
godot --path . res://tools/capture_characters.tscn   # screenshots/characters.png
godot --path . res://tools/capture_screenshot.tscn   # screenshots/gameplay.png
```

A primeira gera uma grade com as 8 direções de cada personagem — é a forma rápida de ver
se a ordem das linhas, a escala e o pivô estão certos.

## Licença e distribuição

Os packs são de [SmallScaleInt](https://smallscaleint.itch.io/): uso comercial e modificação
permitidos, **sem necessidade de crédito**, mas **não é permitido redistribuir os arquivos
brutos** (nem zip, nem sprites soltos) como asset pack. Uso dentro do jogo é permitido.

Portanto: não versione os zips dos packs neste repositório; mantenha apenas os PNGs que o
projeto consome e não publique os arquivos originais como pack.

- Pack principal (HD, 128×128): https://smallscaleint.itch.io/hd-8-directional-top-down-character-pack-1
- Pack de inimigos (64×64): https://smallscaleint.itch.io/8-directional-top-down-character-pack
