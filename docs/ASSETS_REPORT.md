# Relatório de assets gratuitos — Eternal Depths

Análise dos 84 links de `Assets.txt` para um ARPG 2D top-down em Godot 4.7.2, pixel art,
personagens de 64–128 px, masmorra, VFX e áudio. Cada página foi aberta e conferida; quando a
página não declara licença/formato, o relatório marca **desconhecida** em vez de presumir.

## Resumo executivo

- **23 packs de alta prioridade**, **35 de média** e **32 de baixa/incompatível** (contagem por veredito nas tabelas; alguns packs aparecem em mais de uma categoria).
- **Melhor encaixe imediato (personagens/ambiente):** SmallScaleInt (já usado no jogo),
  Hormelz 8-Directional Knight (CC0), Bitcrawl (tiles + personagens) e Sova Digital (pacote
  top-down com cenas Godot 4).
- **Melhor encaixe imediato (VFX):** Dotplays Pixel Burst (`.tres`/SpriteFrames Godot 4.7),
  Northleaf, Frakassets (CC-BY + instruções Godot 4), Miraforge, Synapse Forge (portal),
  QFXLAB (VFX+SFX com cenas Godot 4) e os packs da BDragon1727 (atenção à licença da versão
  gratuita).
- **Áudio:** Skulitom (CC0, VFX+SFX+música) é o pacote mais seguro; Cyberleaf (UI SFX) é útil,
  mas moderno demais para a fantasia sombria. Evite os packs sem licença comercial clara.
- **Maior parte dos 84 links é 3D, Unity/Unreal ou side-view** — não serve para o pipeline atual
  sem retrabalho e deve ficar fora do projeto.
- **Risco principal:** inconsistência de escala/perspectiva. O jogo usa sprites 8 direções de
  64/128 px em ordem fixa (`e, se, s, sw, w, nw, n, ne`). Qualquer personagem novo precisa passar
  por `tools/capture_characters.tscn` antes de entrar.

## Como o jogo consome assets (restrições práticas)

- `DirectionalSprite`/`CharacterSpriteSet` detectam frames de **128 px** (chefe/herói) e **64 px**;
  sprites de 16/32 px exigem upscale e quebram a coerência visual.
- A ordem das linhas do pack precisa ser declarada/reordenada; a vitrine de personagens é o teste.
- VFX entram como spritesheets/`SpriteFrames` em `Node2D`/`AnimatedSprite2D`; packs com cenas
  Godot prontas reduzem o trabalho.
- O jogo é 2D `gl_compatibility`: shaders 3D, `WorldEnvironment` pesado e partículas GPU 3D não
  são o alvo.
- Todo asset CC-BY exige crédito em `docs/CREDITS.md` (a criar) e na tela de créditos/Steam.

## 1. Personagens, NPCs, inimigos e chefes

| Pack | Licença | Uso no jogo | Veredito |
| --- | --- | --- | --- |
| [SmallScaleInt 8-Directional](https://smallscaleint.itch.io/8-directional-top-down-character-pack) | Custom comercial (já licenciado no projeto) | Herói/vilões/chefe atuais; novos personagens do mesmo pack | **ALTA** — mesmo pipeline 8 dir., 64 px, 30+ animações |
| [Hormelz 8-Directional Knight](https://hormelz.itch.io/8-directional-knight) | CC0 | Herói alternativo / cavaleiro NPC, 33 animações, canvas 256 px | **ALTA** — CC0 e 8 direções; reduzir escala/pivô |
| [Bitcrawl](https://aamatniekss.itch.io/bitcrawl-free-pixelart-assets) | Custom, crédito apreciado | Tiles 16 px, itens, 6 personagens (só idle 4 quadros) | **ALTA** — ótimo para props/tiles; personagens sem caminhada |
| [Sova Digital Top-Down Pack](https://sovdigital.itch.io/free-top-down-asset-pack) | Custom (`LICENSE.txt`), crédito apreciado | Personagens, tiles, VFX, UI e cenas Godot 4 | **ALTA** — pacote amplo; arte HD, não pixel art estrita |
| [Rancic Martial Arts Fighter](https://rancic.itch.io/martial-arts-fighter) | CC-BY 4.0 (atribuição) | Inimigo/NPC lutador top-down 4 direções, 50 px | **MÉDIA** — só 4 direções e escala menor |
| [GameGland Isometric Set](https://gamegland.itch.io/gg-complete-isometric-character-set) | Custom, comercial | 12 personagens 8 direções isométricos | **MÉDIA** — isométrico não casa com top-down |
| [Elf Fighter Female](https://pixel-magic.itch.io/elf-fighter-female-2d-sprite) | CC-BY (versão não informada) | Personagem feminina de fantasia, 32 px | **MÉDIA** — pequena e direções não declaradas |
| [Axe Warrior](https://helianthus-games.itch.io/axe-warrior) | Custom, sem atribuição | Guerreiro ~64 px, animações de machado | **MÉDIA** — tamanho bom; direções não confirmadas |
| [Heosphorus Character Template](https://heosphorus.itch.io/pixel-art-character-template) | Custom (uso comercial autorizado em comentário) | Base 64×64 editável (Aseprite) | **MÉDIA** — template, não personagem final |
| [MinZinn Placeholder](https://minzinn.itch.io/free-character-placeholder) | CC-BY 4.0 (atribuição) | 6 placeholders 32 px | **MÉDIA** — só protótipo |
| [Julius](https://im-auguste.itch.io/animated-sprites-julius) | Custom, comercial | Um personagem medieval animado | **MÉDIA** — pack pequeno |
| [Xzany NPC Pack](https://xzany.itch.io/npc-characters-2d-pixel-art) | Custom, comercial | 3 NPCs de vila (7–8 quadros) | **MÉDIA** — perspectiva não confirmada |
| [KBPixelArt Medieval NPC P1](https://kbpixelart.itch.io/medieval-npc-pack-p1) | Custom, comercial | NPCs medievais 32 px | **MÉDIA** — download externo, direções não confirmadas |
| [KBPixelArt Medieval NPC P2](https://kbpixelart.itch.io/medieval-npc-pack-part-2) | Custom, comercial | NPCs e props de ofícios | **MÉDIA** — mesma ressalva |
| [KBPixelArt Ninja Enemy](https://kbpixelart.itch.io/ninja-enemy-pack) | Custom, comercial | 4 ninjas 32 px + projétil | **MÉDIA** — conferir direções |
| [KBPixelArt Main Knight](https://kbpixelart.itch.io/main-character-knight) | Custom, comercial | Cavaleiro com muitas animações/VFX | **MÉDIA** — provável plataforma; verificar |
| [KBPixelArt Dwarf Lands](https://kbpixelart.itch.io/dwarf-lands) | Custom, comercial | NPCs, tiles 48 px e props | **MÉDIA** — bom para ambientação, não para herói |
| [KBPixelArt Xunkal](https://kbpixelart.itch.io/xunkal-the-bloodbound-champion) | **Desconhecida** | Chefe com ataques/projétil de sangue | **MÉDIA** — ótimo conceito, mas licença ausente |
| [Demon Door](https://jitsukoan.itch.io/demon-door) | Custom (crédito a TheRealFusion) | Porta-prop com luz | **MÉDIA** — prop, não personagem |
| [Batareya 500 Fantasy](https://batareya.itch.io/500-free-pixel-art-fantasy-character-pack) | Custom, comercial | 500 personagens estáticos 64×96 | **BAIXA** — sem animação e fundo preto |
| [Evil Wizard 3](https://luizmelo.itch.io/evil-wizard-3) | CC0 | Mago side-view | **BAIXA** — perspectiva |
| [Gabo’s Adventurers I](https://oisougabo.itch.io/gap-i) | Custom, comercial | 4 aventureiros side-view | **BAIXA** — perspectiva |
| [Skeleton Warrior](https://hsdsz.itch.io/skeleton-warrior-fantasy-rpg-004-2d-animated-character-pack) | Custom, comercial | Esqueleto animado side-view | **BAIXA** — perspectiva |
| [Skeleton Platformer](https://dotto-e.itch.io/skeleton-platformer) | CC-BY-ND 4.0 (conflito com “permite editar”) | Esqueleto side-view | **BAIXA** — ND impede adaptar; evitar |
| [Skeleton Knight Enemy](https://idiostaide.itch.io/skeleton-knight-enemy) | Custom, comercial | Cavaleiro esqueleto side-view | **BAIXA** — perspectiva |
| [Hooded Knight Boss](https://ozanoyunbozan.itch.io/pixel-art-hooded-knight) | Custom, comercial | Chefe encapuzado (2 quadros) | **BAIXA** — sem animação de movimento |
| [Liz Cheong Final Boss](https://lizcheong.itch.io/pixel-art-final-boss) | Custom, crédito | Chefe 4 formas side-view | **BAIXA** — perspectiva |
| [Black Knight](https://pixel-moon-studio.itch.io/black-knight-pixel-art) | Custom, comercial | Cavaleiro side-scroller | **BAIXA** — perspectiva |
| [Barbarian](https://pixel-moon-studio.itch.io/barbarian-pixel-art) | Custom, comercial | Bárbaro side-scroller | **BAIXA** — perspectiva |
| [KayKit Spooktober](https://kaylousberg.itch.io/kaykit-spooktober) | CC0 | Modelos 3D de Halloween | **BAIXA** — 3D, não pixel art |

## 2. Tiles, cenário e props

| Pack | Licença | Uso | Veredito |
| --- | --- | --- | --- |
| [Bitcrawl](https://aamatniekss.itch.io/bitcrawl-free-pixelart-assets) | Custom | Tiles 16 px, itens, baús, inimigos | **ALTA** — paleta de masmorra imediata |
| [Sova Top-Down Pack](https://sovdigital.itch.io/free-top-down-asset-pack) | Custom | Tiles, props, UI e cenas Godot | **ALTA** — checar coerência com pixel art |
| [Dwarf Lands](https://kbpixelart.itch.io/dwarf-lands) | Custom | Tiles 48 px + props + NPCs | **MÉDIA** — estilo pode destoar |
| [Demon Door](https://jitsukoan.itch.io/demon-door) | Custom | Porta mágica com luz | **MÉDIA** — bom para sala secreta/chefe |

## 3. VFX 2D (combate, magia, portal, status)

| Pack | Licença | Uso | Veredito |
| --- | --- | --- | --- |
| [Dotplays Pixel Burst VFX](https://dotplays.itch.io/pixel-burst-vfx) | Custom, comercial, sem redistribuir | Explosões, magias, impactos, cura, portais; `.tres` Godot 4.7 | **ALTA** — pronto para o engine |
| [Dotplays Explosions](https://dotplays.itch.io/pixel-burst-explosions) | Custom, comercial | Explosões, destroços, decals | **ALTA** — combate e cenário |
| [Northleaf Explosion + Hit Spark](https://northleafstudio.itch.io/free-pixel-vfx-explosion-hit-spark) | Custom, comercial | Impacto/explosão 32 px + SpriteFrames Godot 4 | **ALTA** — direto no combate |
| [Frakassets Free Magic](https://frakassets.itch.io/free-magic-effects) | CC-BY 4.0 (crédito “Frakassets”) | Escudo, cura, projétil, teleporte; instruções Godot 4 | **ALTA** — melhor doc/engine do lote |
| [Mira Forge Pixel VFX](https://miraforge.itch.io/free-pixel-spell-effects) | Custom, comercial | Feitiços e projéteis; import documentado Godot 4 | **ALTA** |
| [Synapse Forge Portal](https://synapse-forge.itch.io/pixel-portal-fx-pack-free-2d-animated-portal-asset) | Custom, comercial | Portal animado | **ALTA** — ideal para escadas/portal de descida |
| [Skulitom Free Pixel FX + Sounds](https://skulitom.itch.io/free-pixel-fx-and-sounds-for-jams) | CC0 (música: aviso MIT do soundfont) | VFX, SFX e música; `.tres`/OGG Godot 4 | **ALTA** — pacote completo para jam |
| [QFXLAB 60 Lit Combat VFX](https://qfxlab.itch.io/pixelfx-60-lit-combat-vfx) | Custom “Commercial Game License” | VFX + SFX com cenas `.tscn` Godot 4 | **ALTA** — confirmar termos antes de publicar |
| [Thundersnow Magic VFX 1](https://thundersnowpixel.itch.io/magic-vfx-pack-1) | Custom, comercial | Magias/ataques pixel art | **ALTA** — configurar animação |
| [Foozle Lucifer Effects](https://foozlecc.itch.io/lucifer-effects) | CC0 | Coleta, equipamento, ataques | **ALTA** — CC0 explícito |
| [Scrappy Pixel Burst Lite](https://scrappystudio.itch.io/pixel-burst-fx-lite) | CC0 | Explosão/faísca/corte/magia/coleta | **ALTA** — CC0 |
| [BDragon FX Pixel 1](https://bdragon1727.itch.io/effect-and-fx-pixel-part-1) | Custom: pacote pago comercial; grátis exige contribuição para uso comercial | Explosões, cortes, magia 64×64 | **ALTA (condicional)** — resolver licença antes de publicar |
| [BDragon FX Pixel 6](https://bdragon1727.itch.io/effect-and-fx-pixel-part-6) | Custom (mesmo esquema do pack 1) | Explosões/impactos 64×64 | **ALTA (condicional)** — mesma ressalva |
| [BDragon FX Pixel 7](https://bdragon1727.itch.io/effect-and-fx-pixel-part-7) | Custom (mesmo esquema do pack 1) | Cortes/magias 64×64 | **ALTA (condicional)** — mesma ressalva |
| [BDragon FX Pixel 10](https://bdragon1727.itch.io/effect-and-fx-pixel-part-10) | Custom (mesmo esquema do pack 1) | Efeitos variados 64×64 | **ALTA (condicional)** — mesma ressalva |
| [Pimen Holy Spell](https://pimen.itch.io/holy-spell-effect) | Custom, comercial | Magia sagrada/level-up | **MÉDIA** |
| [Pimen Wood Spell](https://pimen.itch.io/wood-spell-effect) | Custom, comercial | Magia da natureza | **MÉDIA/ALTA** — bom para druida |
| [Pipoya Light Pillar](https://pipoya.itch.io/pipoya-free-vfx-light-pillar) | Custom, comercial | Coluna de luz (altar/level-up) | **MÉDIA** |
| [Hey Sambie Effects Pack](https://heysambie.itch.io/effects-pack) | **Desconhecida** | Impactos, brilhos, fumaça | **MÉDIA** — sem licença declarada |
| [Vivid Motion Status Effects](https://vivid-motion-assets.itch.io/vivid-motion-23universal-status-effects) | Custom, comercial | 23 efeitos de status | **MÉDIA** — estilo pixel não confirmado |
| [Frostwindz Paladin VFX](https://frostwindz.itch.io/pixel-art-animations-paladin) | **Desconhecida** | VFX de paladino | **MÉDIA** — resolver licença |
| [Frostwindz Impacts](https://frostwindz.itch.io/pixel-art-vfx-impacts-free-version) | **Desconhecida** | Impactos pixel art | **BAIXA** — sem licença |
| [Sh4rk Spell VFX](https://sh4rkdev.itch.io/spell-vfx-free) | Custom, comercial | Golpes mágicos; pacote completo Godot 4 | **MÉDIA** — pixel não confirmado |
| [Seamproof VFX Sampler](https://seamproof.itch.io/free-vfx-sampler) | Custom, comercial | Fumaça/água/fogo/aura; auxiliar Godot 4 | **MÉDIA** — imagens grandes |
| [Munchkin 2D VFX Basics](https://munchkin-jonesy.itch.io/cute-2d-vfx-free) | Custom, comercial | Explosão/fumaça/cura/golpe | **MÉDIA** — estilo “cute” |
| [CS5475 Retro 3D Effects](https://cs5475.itch.io/free-retro-3d-effects) | CC0 | Flipbooks pixel (3D, sprites usáveis em 2D) | **MÉDIA** — aproveitar só sprites |
| [CS5475 Christmas](https://cs5475.itch.io/pixel-christmas-effects) | Custom, comercial | 3 efeitos sazonais pixel art Godot 4 | **MÉDIA** — tema fora do jogo |
| [Synapse/others portal variants] | — | — | ver acima |
| [Brick Battle Soundtrack](https://lookasupernova.itch.io/brick-battle-soundtrack) | **Desconhecida** | Música de outro jogo | **BAIXA** — licença e tamanho |
| [Abstract Noise](https://screamingbrainstudios.itch.io/abstract-noise-pack) | CC0 | Texturas para partículas/shader | **MÉDIA** — auxiliar, não VFX pronto |
| [Jellyfish Textures 3](https://jellyfish0.itch.io/textures-for-particles-3) | **Desconhecida** | Texturas 512 px | **BAIXA** — sem licença comercial |
| [Cartoon Smoke](https://free-game-assets.itch.io/free-2d-cartoon-smoke-effects-pack) | **Desconhecida** | Fumaça cartoon | **BAIXA** — estilo/licença |
| [Emberset](https://jv18creator.itch.io/emberset) | Custom, comercial | VFX 3D procedurais | **BAIXA** — 3D |
| [K-Storm Transition Mask](https://k-storm-studio.itch.io/essential-transition-mask-for-k-engine) | **Desconhecida** | Máscaras 2D para K-Engine | **BAIXA** — engine/formato |
| [Feniks Ren’Py VFX](https://feniksdev.itch.io/immersive-particle-vfx-for-renpy) | Código MIT + imagens CC-BY | Partículas para Ren’Py | **BAIXA** — só imagens aproveitáveis |

## 4. Áudio, UI, transições e integrações

| Pack | Licença | Uso | Veredito |
| --- | --- | --- | --- |
| [Skulitom](https://skulitom.itch.io/free-pixel-fx-and-sounds-for-jams) | CC0 (+aviso MIT do soundfont) | SFX/música/VFX | **ALTA** — melhor custo/benefício |
| [QFXLAB](https://qfxlab.itch.io/pixelfx-60-lit-combat-vfx) | Custom comercial | VFX+SFX de combate Godot 4 | **ALTA** (condicional) |
| [SquigglyFish Hit/Impact Sampler](https://squigglyfish.itch.io/godot-hit-impact-vfx-sfx-sampler) | CC0 | VFX+SFX 3D Godot 4.4+ | **MÉDIA** — SFX aproveitáveis; VFX 3D |
| [Cyberleaf Modern UI SFX](https://cyberleaf.itch.io/modern-ui-sfx) | Royalty-free/custom | Sons de interface WAV 24-bit | **MÉDIA** — estética moderna |
| [Stab and Slice](https://makotohiramatsu.itch.io/stab-and-slice) | Royalty-free, comercial **não esclarecido** | Facadas/cortes/ossos | **MÉDIA** — resolver licença |
| [Binbun Godot Modular Transitions](https://binbun3d.itch.io/godot-modular-transitions) | CC0 | Shader de transição 2D Godot 4 | **MÉDIA** — útil para descida/morte |
| [Binbun Portal VFX](https://binbun3d.itch.io/godot-portal-vfx) | CC0 | Portal 3D Godot | **BAIXA** — 3D |
| [Binbun Flame](https://binbun3d.itch.io/flame-fx) | CC0 | Fogo 3D Godot 4 | **BAIXA** — 3D |
| [Binbun Explosion](https://binbun3d.itch.io/explosion-fx) | CC0 | Explosão 3D Godot 4 | **BAIXA** — 3D |
| [Binbun Electric](https://binbun3d.itch.io/electric-fx) | CC0 | Eletricidade 3D Godot 4 | **BAIXA** — 3D |
| [Binbun Magic Projectiles](https://binbun3d.itch.io/magic-projectiles-vfx) | CC0 | Projéteis mágicos 3D Godot 4 | **BAIXA** — 3D |
| [Binbun Elemental Magic](https://binbun3d.itch.io/elemental-magic-fx) | CC0 | Magia elemental 3D Godot 4 | **BAIXA** — 3D |
| [Binbun Muzzle Flash](https://binbun3d.itch.io/muzzle-flash-vfx) | CC0 | Clarão de disparo 3D | **BAIXA** — 3D |
| [Jasontomlee SlashFX](https://jasontomlee.itch.io/slashfx) | CC-BY 4.0 (crédito) | Cortes/slash para combate | **MÉDIA** — ótimo para arco do golpe, exige crédito |
| [Pixogen Pixel RPG VFX Lite](https://pixogenassets.itch.io/pixel-art-rpg-vfx-lite) | Custom (verificar termos) | VFX RPG pixel art | **MÉDIA** — bom tema; licença a confirmar |
| [Gabriel Aguiar Projectiles 4](https://gabrielaguiarprod.itch.io/unique-projectiles-vol4) | **Desconhecida** | Projéteis Unity | **BAIXA** |
| [Vefects Fire (Unity)](https://vefects.itch.io/free-fire-vfx-unity-urp) | **Desconhecida** | Fogo 3D Unity | **BAIXA** |
| [Vefects Fire (Unreal)](https://vefects.itch.io/free-fire-vfx-unreal-engine) | **Desconhecida** | Fogo 3D Unreal | **BAIXA** |
| [Gabriel Aguiar Projectiles 3/4](https://gabrielaguiarprod.itch.io/unique-projectiles-vol-3) | **Desconhecida** | Projéteis Unity | **BAIXA** |
| [Wallcoeur Movement VFX](https://wallcoeur.itch.io/demo) | **Desconhecida** | Unity | **BAIXA** |
| [Pixel Dreamer Nature/Druid](https://pixeldreamerstudio.itch.io/nature-druid-vfx-godot-4) | Custom, comercial | Partículas 3D Godot | **BAIXA** |
| [Ubermensch Energy Beams](https://ubermensch71.itch.io/energy-beams-fx-godot) | **Desconhecida** | Feixes 3D Godot | **BAIXA** |

## 5. Lista curta recomendada (ordem de adoção)

1. **VFX de combate:** Dotplays Pixel Burst + Northleaf + Scrappy (impacto, hit spark, morte).
2. **Magia/altar/level-up:** Frakassets (CC-BY) + Pimen Holy/Wood + Pipoya Light Pillar.
3. **Portal/descida:** Synapse Forge Portal (+ shader CC0 de transição da Binbun).
4. **Áudio:** Skulitom (CC0) para SFX e faixa de teste; Cyberleaf para cliques de UI.
5. **Personagens:** Hormelz (CC0) como cavaleiro alternativo/NPC; SmallScale para novos
   inimigos/chefe (mesma folha 64/128 px).
6. **Ambientação:** Bitcrawl (tiles 16 px) e Sova (tiles/props/UI Godot) para variar salas.
7. **Chefe futuro:** solicitar licença/termos do Xunkal antes de usar.

## 6. Licenças e créditos

- **CC0 (sem atribuição):** Hormelz, Foozle, Scrappy, Skulitom, CS5475 retro, binbun (3D),
  KayKit (3D), Abstract Noise.
- **CC-BY (atribuição obrigatória):** Rancic, MinZinn, Jasontomlee SlashFX, Frakassets, Feniks
  (imagens), Frostwindz? (não declarada).
- **Custom com comercial permitido:** SmallScale, Sova, Bitcrawl, Dotplays, Northleaf, Miraforge,
  Synapse, QFXLAB, Thundersnow, Cyberleaf, etc.
- **Evitar sem contato:** Xunkal, Brick Battle Soundtrack, Hey Sambie, Frostwindz, Sh4rk (pixel
  incerto), Jellyfish, Cartoon Smoke, K-Storm, Vefects/Gabriel/Wallcoeur, Ubermensch.
- **Atenção:** Dotto-e é CC-BY-**ND** (não adaptar) e a BDragon1727 grátis exige contribuição para
  uso comercial; a versão paga tem termos próprios.

Criar `docs/CREDITS.md` com autor, link, licença e alterações antes de qualquer release; o Steam
exige créditos acessíveis no jogo.

## 7. Plano de integração sugerido

**Fase A — VFX sem risco legal (1–2 dias)**
1. Importar Dotplays/Northleaf/Scrappy em `assets/vfx/`.
2. Trocar o placeholder procedural de impacto/ataque/morte por `AnimatedSprite2D` com os packs.
3. Capturas: `tools/capture_combat.tscn` e `capture_aim.tscn`; validar escala/velocidade.

**Fase B — Áudio (1 dia)**
1. Skulitom em `assets/audio/sfx/` e `assets/audio/music/`; mapear em `AudioDirector`.
2. Manter volumes/persistência; testar `verify.sh` (checa streams ausentes).

**Fase C — Personagens/ambientação (3–5 dias)**
1. Hormelz → `assets/characters/hero/` ou nova pasta de NPC; mapear linhas e pivô.
2. Bitcrawl/Sova → novos tiles/props; cuidado com escala 16 px vs 64 px.
3. `capture_characters.tscn` obrigatório; comparação lado a lado com o Knight atual.

**Fase D — Chefe/conteúdo**
1. Licenciar Xunkal ou usar variante do SmallScale.
2. Novos eventos de sala com portal (Synapse) e props do Bitcrawl.

## 8. Critérios de aceite do relatório

- Nenhum pack sem licença clara entra no build público.
- Toda captura de personagem novo passa por `capture_characters.tscn` (8 direções, pivô, escala).
- VFX novos não podem reduzir a legibilidade do telegraph (teste de combate).
- `docs/CREDITS.md` atualizado no mesmo commit da integração.
