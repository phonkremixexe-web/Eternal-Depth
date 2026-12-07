# Marco 0.51 — Áudio, VFX e transição reais (parcial)

Objetivo: trocar os placeholders pelos arquivos dos packs, um de cada vez, sem depender de
download novo quando o pack já está no projeto.

## Entregue nesta sessão (VFX)

- `FxDefinition.animation`: escolhe qual animação do `SpriteFrames` tocar (antes o `Fx`
  sempre pegava a primeira, o que faria `hit_spark` tocar a explosão).
- `FxDirector._animation_for()` respeita o campo e mantém o fallback antigo.
- Três definições reais usando o pack Northleaf já instalado:
  - `resources/fx/hit_spark.tres` — impacto no inimigo;
  - `resources/fx/death_burst.tres` — explosão de morte;
  - `resources/fx/magic_impact.tres` — impacto de projétil na parede/alvo.
- Correção no `vfx_free_frames.tres` do pack: as texturas apontavam para
  `res://Northleaf-Pixel-VFX-FREE/...` (sem `assets/vfx/`) e o recurso não carregava.
- O arco do golpe (`slash_arc`), o flash de dano e a quebra de guarda continuam no desenho
  procedural: os packs atuais não têm folha de arco pronta.

## Escala dos VFX (medida)

Medição feita carregando o `SpriteFrames` no Godot headless (célula e retângulo opaco por
frame), não por olhômetro:

| Id | Animação | Célula | Pico visível | `frame_scale` | Efeito | `offset` |
| --- | --- | --- | --- | --- | --- | --- |
| `hit_spark` | `hit_spark` (5) | 32×32 | 27×27 | 0.5 | ~14 px | (0, 6) |
| `death_burst` | `explosion` (8) | 32×32 | 24×23 | 1.0 | ~24 px | (0, 8) |
| `magic_impact` | `explosion` (8) | 32×32 | 24×23 | 1.0 | ~24 px | (0, 0) |

- Referências do mundo: herói 58 px, inimigo 44 px, chefe 78 px, halo do projétil ~19 px.
  Nenhum efeito passa do corpo do inimigo, e o impacto mágico acompanha o halo do projétil.
- `offset` antes era negativo (−12 e −18) e se somava ao ponto que `enemy.gd` já passa no
  meio do corpo (`-visual_height * 0.5`), então o efeito subia acima da cabeça. Agora fica
  entre 0 e 8 px, dentro do corpo.
- `FxDirector` passou a aplicar `TEXTURE_FILTER_NEAREST` no nó do efeito: o pack usa
  dithering e o filtro linear borrava o padrão.
- Escalas 0.5 e 1.0 (inteiras ou metade exata) mantêm o pixel art sem pixels de tamanhos
  diferentes; a célula de 32 px não é reduzida a 0.4 como estava o `magic_impact` (9,6 px).

## Pendente (depende de download/compra)

| Item | Pack | Por que falta |
| --- | --- | --- |
| SFX e música reais | `skulitom_fx_sounds` (cc0) | precisa baixar em `assets/audio/{sfx,music}/skulitom` |
| Transição por shader | `binbun_transitions` (cc0) | pack ainda não baixado; `Transition` segue com `ColorRect` |
| Arco do golpe com arte | `jasontomlee_slashfx` (cc-by) | exige crédito e importação da folha |
| Impactos mágicos extras | `frakassets_magic` (cc-by) | exige crédito |

## Validação

- `tools/verify.sh`: 441 verificações, sem falhas; smoke confirma que `hit_spark` e
  `death_burst` carregam do disco (`Fx.has`).
- Com as pastas de pack vazias o jogo continua com o visual procedural (testes antigos
  seguem passando).

## Limitações

- Sem os packs de áudio, `AudioDirector` continua sintetizando os cues.
- O VFX compartilha o mesmo `SpriteFrames` do pack; trocar de pack significa trocar o
  `ext_resource` das três definições.
