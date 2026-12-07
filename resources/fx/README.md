# Definições de VFX (`FxDefinition`)

Um `.tres` por efeito, carregado automaticamente pelo autoload `Fx` na inicialização.
Sem arquivo aqui, `Fx.play()` é no-op e o jogo mantém o desenho procedural atual.

Campos: `id`, `frames` (`SpriteFrames`), `frame_scale`, `offset`, `rotate_to_direction`,
`z_index`, `sound_cue`, `negative_z`.

Ids previstos pelos ganchos do jogo:

| Id | Quando | Direcional |
| --- | --- | --- |
| `slash_arc` | golpe do herói | sim |
| `hit_spark` | dano em inimigo/parede | não |
| `hurt_flash` | dano no herói | não |
| `death_burst` | morte de inimigo/chefe | não |
| `magic_impact` | projétil acerta | não |
| `muzzle` | disparo inimigo | sim |
| `heal` | cura/altar | não |
| `shield_break` | guarda quebrada | não |
| `level_up` | nível/Excelência | não |
| `portal` | escada/chefe | não |

Criar `SpriteFrames`: importar o spritesheet, novo `SpriteFrames` no inspetor, uma animação
por sequência, filtro nearest e frames de 64×64 (ou 32×32) para não destoar dos personagens.

## Medidas reais (pack Northleaf)

`assets/vfx/Northleaf-VFX-Godot4-FREE/vfx_free_frames.tres` usa células de 32×32 px
(`explosion_strip8.png` 256×32, `hit_spark_strip5.png` 160×32), mas o desenho não ocupa a
célula inteira:

| Id | Animação | Frames | Pico visível p/ frame | `frame_scale` | Efeito no mundo |
| --- | --- | --- | --- | --- | --- |
| `hit_spark` | `hit_spark` | 5 | 5×5 → 27×27 | 0.5 | ~14 px |
| `death_burst` | `explosion` | 8 | 8×8 → 24×23 | 1.0 | ~24 px |
| `magic_impact` | `explosion` | 8 | 8×8 → 24×23 | 1.0 | ~24 px |

Referência no mundo: herói 58 px, inimigo 44 px (chefe 78 px), projétil com halo de ~19 px.

`offset` é somado ao ponto que o chamador já manda no meio do corpo
(`global_position + Vector2(0, -visual_height * 0.5)`), então valores grandes levantam o
efeito acima da cabeça. Mantenha entre 0 e 8 px; só o `magic_impact`, que nasce no ponto
do projétil/parede, fica em zero.

`FxDirector` aplica `TEXTURE_FILTER_NEAREST` no nó do efeito: a arte usa dithering e
qualquer filtro suave borra o padrão.
