# Inimigos — pastas por personagem

```
enemies/
├── 1_thug/        FREE Character 16-bit Thug Outlined (frames 64x64)
│   └── Idle.png  Walk.png  Attack1.png  Die.png  TakeDamage.png
└── 2_survivor/    FREE Character HD Survivor W Bike (frames 128x128) — chefe
    └── Idle.png  Walk.png  Attack1.png  Die.png  TakeDamage.png
```

- As pastas são atribuídas em ordem alfabética aos arquétipos (Rastejante, Saqueador,
  Cultista) e a **última** pasta vira o chefe. Com duas pastas: arquétipos 0 e 2 → thug,
  arquétipo 1 → survivor, chefe → survivor.
- Cada pasta precisa de `Idle.png` no mínimo; `Walk.png`, `Attack1.png`, `Die.png` e
  `TakeDamage.png` habilitam as animações correspondentes.
- 8 linhas por folha, ordem `e, se, s, sw, w, nw, n, ne`. Frames de 64 px usam filtro
  nearest automaticamente.
- Alturas: 44 px para vilões e 78 px para o chefe (`dungeon_world.gd`).
- Para adicionar outro vilão, crie `3_nome/` — ele passa a ser o novo chefe.
