# Relatório de assets — lote 2 (34 links)

Segunda análise de packs para **Eternal Depths** (ARPG 2D top-down, pixel art, Godot 4.7.2,
`gl_compatibility`, 1280×720). Complementa [ASSETS_REPORT.md](ASSETS_REPORT.md), que cobre os 84
links do lote 1. Todas as páginas foram abertas em **06/12/2026**; preço e licença são os
declarados na página do pack, não uma interpretação.

## 1. Resumo executivo

- **33 packs + 1 página de listagem** analisados. Desses, **31 são novos** para o projeto:
  só `smallscaleint_8dir` (importado) e `hormelz_knight` (planejado) já estão no manifest.
- **14 packs entram agora (A)**, **13 entram com ajuste (B)** e **6 ficam fora do pipeline (C)**.
- **Melhor retorno imediato:** TomMusic (200+ SFX) e Chequered Ink (400+ SFX CC0) resolvem o
  áudio do marco 0.51 sem tocar em código; jfranci (90 ícones de habilidade) e Glionox
  (1244 ícones de item) dão cara à ficha e ao inventário; Pimen e Devkidd cobrem fogo/água
  para o `Fx` que já existe.
- **Melhor retorno estrutural:** `hd-8-directional-top-down-character-pack-1` (128 px, 8
  direções, mesmo pipeline do SmallScaleInt) e o Mini Dungeon Tileset (16 px, 740+ tiles,
  4 ambientes) — os dois destravam, respectivamente, elenco/chefes e o marco 0.52.
- **Armadilhas:** a maioria dos packs de personagem do lote é **4 ou 6 direções** (o jogo exige
  8), três pacotes de "VFX" são **3D** (Binbun, SquigglyFish, Max Parata), dois são **isométricos**
  (Aquanoctis, Duelyst) e a licença do ansimuz **não está declarada na página**.
- **Nada aqui substitui download na conta do usuário.** Todos os itens continuam com
  `status=planned` até o arquivo existir, conforme a regra de ouro de `docs/PLANO_ASSETS.md`.

## 2. Como o jogo consome assets (restrições que decidem o veredito)

| Restrição | Onde está no código | Consequência para os packs |
| --- | --- | --- |
| Top-down 8 direções, frame quadrado | `DirectionalSprite.apply()` infere `altura / row_count()` e exige frame quadrado | Folhas 4/6 direções só entram com código novo (não há espelhamento automático); 128×128 e 64×64 entram direto |
| Ordem de linhas `e, se, s, sw, w, nw, n, ne` | `CharacterSpriteSet.row_directions` | Packs com outra ordem precisam de resource próprio e passam por `capture_characters.tscn` |
| Altura final ~46 px | `CharacterSpriteSet.target_height` | Canvas 256 px (Hormelz) e 128 px (HD pack) são reduzidos; sprite 22×34 (xzany) perde detalhe |
| 1280×720, nearest, pixel snap | `project.godot` | UI 32×32 funciona em 2–3×; UI HD/pintada precisa decisão de estilo; 16 px só em múltiplo inteiro |
| HUD/ficha construídos por código | `scripts/ui/hud.gd`, `character_sheet.gd` (`PanelContainer`, fonte padrão) | Trocar por 9-slice exige `StyleBoxTexture`, não troca de cena |
| 10 cues de áudio com fallback sintetizado | `AudioDirector.CUE_PATHS` (`slash`, `hit`, `death`, `chest`, `door`, `trap`, `altar`, `boss`, `level`, `secret`) | Qualquer pacote de SFX entra só copiando arquivos com esses nomes |
| `Fx` por `FxDefinition` em `resources/fx/*.tres` | `scripts/autoload/fx_director.gd` | VFX 2D viram `.tres`; VFX 3D não têm caminho |
| Piso/paredes em `_draw`, sem `TileMapLayer` | `dungeon_generator.gd` (sala 640×460, parede 18 px) | Tileset é fase 4b e **visual**: colisão continua nos corpos atuais |
| Manifest aceita `cc0`, `cc-by`, `custom-commercial`, `engine` | `tools/validate_manifest_assets.gd` | "Royalty-free", "free for commercial" e "name your own price" entram como `custom-commercial`; licença ausente não entra |

## 3. Tabela mestra

Veredito: **A** = integrar agora (encaixe direto), **B** = integrar com ajuste ou confirmar
licença, **C** = fora do pipeline atual.

### 3.1 Personagens, NPCs e chefes

| Pack | Licença / preço | Conteúdo | Encaixe | Veredito |
| --- | --- | --- | --- | --- |
| [SmallScaleInt 8-Directional](https://smallscaleint.itch.io/8-directional-top-down-character-pack) | Custom comercial; free (Knight) / US$ 9,50 completo | 9 personagens 64×64, 30+ animações em 8 direções, 25 magias/projéteis | Base atual do herói/inimigos; mesmo autor e mesmo pipeline | **A** (já importado) |
| [SmallScaleInt HD 8-Directional Pack 1](https://smallscaleint.itch.io/hd-8-directional-top-down-character-pack-1) | Custom comercial, sem crédito; Knight grátis / US$ 7,96 completo | 9 personagens 128×128, 30+ animações em 8 direções, knight, arqueiro, mago, paladino, death knight, dark lord, projéteis | Frame 128 já é detectado; vira chefe, elite e elenco de classe sem mudar código | **A** |
| [Hormelz 8-Directional Knight](https://hormelz.itch.io/8-directional-knight) | CC0; knight-only grátis / sword US$ 1 / sword+shield US$ 1,50 | 33 animações, 8 direções, canvas 256×256 | NPC guarda / herói alternativo; reduzir para ~46 px e conferir pivô | **A** (já planejado) |
| [Xzany NPC Pack](https://xzany.itch.io/npc-characters-2d-pixel-art) | Custom comercial, sem crédito; free (ferreiro) / US$ 2,49 | 3 NPCs parados (ferreiro, alquimista, encantador) com cenário embutido (bigorna, caldeirão) | NPC de loja/forja como cena parada, sem caminhada | **B** |
| [Sscary The Adventurer – Male](https://sscary.itch.io/the-adventurer-male) | Custom comercial; demo grátis / US$ 3 premium | 6 direções, 8 frames, demo (idle/walk/jump/dash/death), premium com lança e arma de fogo | 6 direções exigem mapeamento; tema moderno só serve para bandido/NPC | **B** |
| [SmallScaleInt Character Creator 2D – Modern](https://smallscaleint.itch.io/character-creator-2d-modern) | Custom; US$ 13,99 (standalone Windows) | Ferramenta modular, 23+ animações em 8 direções, export 128 px ou 64 px, dois personagens grátis | Exporta folhas que o jogo lê, mas o guarda-roupa é pós-apocalíptico/moderno | **B** |
| [Xzany Adventurer 2D Top-Down](https://xzany.itch.io/top-down-adventurer-character) | Custom comercial; free / US$ 3 | 9 animações, **4 direções**, sprite 22×34 em canvas 96×80 | Pequeno demais e só 4 direções; exigiria upscale e código | **C** |
| [Szadiart 2D SL Character](https://szadiart.itch.io/2d-soulslike-character) | Custom comercial; name your own price | Cavaleiro **side-view** de plataforma, 48 px, 128×64 por bloco | Perspectiva incompatível | **C** |
| [Max Parata CC0 Animations](https://maxparata.itch.io/cc0-animations) | CC0 | 5 animações **3D voxel/FBX** compatíveis com os personagens monogon | 3D, não sprite 2D | **C** |
| [Duelyst Unit Animations](https://screensmith.itch.io/duelyst-unit-animations-for-unity) | Sprites do repo open-source Duelyst (licença a confirmar); grátis | 600+ unidades animadas, pacote Unity 47 MB; porte Godot citado na página | Side-view/isométrico: serve no máximo como retrato de chefe/seleção | **B** (só retrato, após checar licença) |

**Leitura:** o único pack que escala o elenco sem trabalho de pipeline é o **HD Pack 1** — mesma
autora, mesma ordem de linhas, 128 px, 8 direções. Comprar o tier completo (US$ 7,96) entrega 9
personagens e os projéteis; o tier grátis já permite validar o pipeline com o Knight.

### 3.2 VFX (combate, magia, fogo, status)

| Pack | Licença / preço | Conteúdo | Encaixe | Veredito |
| --- | --- | --- | --- | --- |
| [Pimen Fire Spell Effect 02](https://pimen.itch.io/fire-spell-effect-02) | Custom comercial, sem crédito; grátis | 2 explosões (14 frames; 5+11 com 3 em loop) | `magic_impact` / explosão de chefe; pixel art 2D | **A** |
| [Pimen Water Spell Effect 02](https://pimen.itch.io/water-spell-effect-02) | Custom comercial, sem crédito; grátis | Projétil (4+16+14) e tornado (4+7+7) | Projétil de Eldrin, impacto e hazard de sala | **A** |
| [Devkidd Pixel Fire 1](https://devkidd.itch.io/pixel-fire-asset-pack) | Custom comercial, sem crédito; grátis | Chamas idle 16×32, 32×32, 32×48; spritesheet + frames + `.aseprite` | Tocha/prop animado e queimadura; substitui `_draw` de tocha | **A** |
| [Devkidd Pixel Fire 2](https://devkidd.itch.io/pixel-fire-asset-pack-2) | Custom comercial, sem crédito; grátis | Chamas até 32×64, variações de cor (azul, verde, roxo) | Fogo mágico, altar e fase 2 do chefe | **A** |
| [Brackeys VFX Bundle](https://brackeysgames.itch.io/brackeys-vfx-bundle) | CC0 | 26 MB de texturas de partícula, flipbooks e spritesheets 2D/3D (Kenney, Picster, Thomas Iché, CodeManu) | `hit_spark`/`death_burst` em partículas; texturas HD exigem pixelar | **A** |
| [ansimuz Gothicvania Magic 9](https://ansimuz.itch.io/gothicvania-magic-pack-9) | **Não declarada na página**; grátis | 4 magias 64×64 (dark bolt, fire bomb, lightning, spark), 6–12 frames | Encaixe perfeito no grid 64, mas sem licença não entra | **B** (confirmar licença) |
| [SquigglyFish Elemental Spells Sampler](https://squigglyfish.itch.io/godot-elemental-spells-vfx-sfx-sampler) | CC0 | 6 magias **3D** em cenas Godot 4.4+ e 30 WAV | VFX 3D não servem; os 30 SFX são aproveitáveis | **B** (só SFX) |
| [Binbun Status FX](https://binbun3d.itch.io/status-fx) | CC0 | Shaders/partículas **3D** de status para Godot 4.x | Sem caminho no renderer 2D atual | **C** |

**Leitura:** Pimen + Devkidd cobrem fogo e água em pixel art com licença comercial clara e
arquivos pequenos. O ansimuz seria o melhor casamento de resolução (64×64), mas a página não
declara licença — pedir confirmação ao autor antes de registrar no manifest.

### 3.3 Áudio

| Pack | Licença / preço | Conteúdo | Encaixe | Veredito |
| --- | --- | --- | --- | --- |
| [TomMusic Free Fantasy 200 SFX](https://tommusic.itch.io/free-fantasy-200-sfx-pack) | Royalty-free, sem crédito; grátis | 200+ SFX em OGG e WAV: 20+ arco/espada, 20+ magia, 20+ loops de ambiente dia/noite/clima, 50+ passos, portas, baús, rios | `slash`, `hit`, `chest`, `door`, `trap`, `ambient`; loops de ambiente por andar | **A** |
| [Chequered Ink 400+ Sounds](https://ci.itch.io/400-sounds-pack) | CC0 | 400+ WAV (64 MB) + 96 extras (11 MB): combate, UI, passos, itens, madeira/metal, retro | `level`, `secret`, `altar`, UI de pausa/ficha, impacto em metal | **A** |

**Leitura:** os dois juntos resolvem praticamente todo o mapa de cues do 0.51 — TomMusic para
fantasia/ambiente, Chequered Ink para UI e materiais. Nenhum dos dois traz **música**; a faixa
de música continua dependendo do Skulitom (CC0) já planejado. Copiar só os arquivos usados:
317 MB e 75 MB não podem entrar inteiros no repositório.

### 3.4 UI, ícones e cursor

| Pack | Licença / preço | Conteúdo | Encaixe | Veredito |
| --- | --- | --- | --- | --- |
| [Foozle RPG UI Set 1](https://foozlecc.itch.io/rpg-ui-set-1) | CC0 | Painéis, botões, barras e moedas estilo Diablo (pintado, não pixel estrito) | HUD/ficha com cara de ARPG sombrio; usar como `StyleBoxTexture` 9-slice | **A** |
| [Crusenho Complete UI Book Styles](https://crusenho.itch.io/complete-ui-book-styles-pack) | Custom comercial; free (TravelBook Lite) / US$ 3,51 | 32×32, 5 temas, 736 assets únicos (942 com variações): molduras, barras, botões, dropdown, cursor, ícones, 9-slice | Ficha como livro (inventário/forja/habilidades) — o formato já é o da ficha atual | **A** |
| [jfranciPX Small Ability Icons](https://jfranci-px.itch.io/small-ability-icons) | Custom comercial, sem crédito; grátis | 90 ícones 16×16 de habilidade/status + molduras locked/alerta/vazio | Árvore de habilidades (6 nós/classe) e ícones de status; 16 px → 2× | **A** |
| [Glionox Items 16](https://glionox.itch.io/items16) | Custom comercial, sem crédito; grátis | 1244 ícones 16×16: armas, armaduras, consumíveis, chaves, livros, drops | Ícone por `ItemData`/slot e raridade no inventário | **A** |
| [Toffeecraft Fantasy UI](https://toffeecraft.itch.io/fantasy-ui-user-interaface) | Custom comercial; free (30 kB) / US$ 1,20 | UI 32×32 medieval/fantasia, página única de elementos | Alternativa mais barata ao Crusenho para painéis e botões | **B** |
| [Toffeecraft UI Elegant](https://toffeecraft.itch.io/ui-user-interface-pack-elegant) | Custom comercial; free (botões) / US$ 1,40 | UI 32×32 "elegante", conjunto menor | Bom para menus, menos completo que o Fantasy | **B** |
| [zLizard Ornate Retro UI (sample)](https://z-spider.itch.io/ornate-retro-ui-free-sample) | Custom comercial, sem crédito; grátis | 2 painéis 9-slice, botões, sliders, scrollbars, corações, ícones; fonte Alagard; `.unitypackage` com PNGs | Protótipo rápido de HUD; sample pequeno, 3 cores | **B** |
| [Gizmo Pixel Art](https://lht-hhh.itch.io/gizmo-pixel-art) | Custom comercial, sem crédito; grátis | 88 ícones 16×16 (poções, livros, gemas, ferramentas) | Alternativa ao Glionox — escolher **um** para manter coerência | **B** |
| [Wenrexa Magic Cursors 4](https://wenrexa.itch.io/cursors4) | CC0 | 77 cursores mágicos em 7 tamanhos (128 → 24 px), desenho à mão | Cursor de mira/UI; estilo HD destoa do pixel art | **B** |
| [RhosGFX Vector Ranks](https://rhosgfx.itch.io/vector-ranks) | CC0 | 750+ insígnias de rank, 64/256 px, SVG/PNG, cartoon vetorial | Rank de dificuldade/conquista; estilo vetorial, não pixel | **B** |
| [Wenrexa UI Kit #4](https://wenrexa.itch.io/ui-different02) | CC0 | 57 elementos PNG + PSD 1800×1080 (barras, ícones, botões) | HD e sci-fi/roxo: não combina com fantasia sombria | **C** |
| [itch.io — free UI (tag)](https://itch.io/game-assets/free/tag-user-interface) | — | **Não é pack**: listagem com Sprout Lands, Cozy UI, JDSherbert UI SFX etc. | Fonte para uma próxima busca; nada a integrar | **—** |

**Leitura:** a ficha atual é uma pilha de `PanelContainer` com fonte padrão. O caminho de menor
risco é **Crusenho** (32×32, 9-slice, tema de livro que já é a metáfora da ficha) + **jfranci**
(ícones de habilidade com molduras de estado) + **Glionox** (itens). Foozle é a opção se a
direção de arte for HUD pintada estilo Diablo em vez de pixel.

### 3.5 Cenário

| Pack | Licença / preço | Conteúdo | Encaixe | Veredito |
| --- | --- | --- | --- | --- |
| [Atomic Realm Mini Dungeon Tileset](https://atomicrealm.itch.io/mini-dungeon-tileset) | Custom comercial, sem redistribuir; free 702 kB (recorte) / US$ 7,99 PLUS / US$ 8,99 SOURCE | 16×16 top-down, 740+ tiles e props, 4 ambientes (pedra, madeira, jardim, lava) com tiles animados, 4 chefes (aranha, verme, dragão, golem), slime, baús, poções, cavaleiro 4 direções | Fase 4b (TileMapLayer visual) + props + chefe; escala 2×/3× a decidir | **B** (ótimo conteúdo, escala 16 px) |
| [Aquanoctis IsoSlice Dungeon](https://aquanoctis.itch.io/isoslicedungeonassets) | Custom comercial; grátis | 70+ sprites isométricos para sprite stacking | Projeção isométrica incompatível | **C** |

**Leitura:** o Mini Dungeon é o pack mais completo de cenário do lote e resolve 0.52 quase
inteiro (tiles, props, 4 chefes). O download grátis é um recorte: o conteúdo completo (e os
quatro chefes) está no tier PLUS de US$ 7,99. O ponto de atenção é a escala: 16 px em 1280×720
pede 3× (48 px) ou 4× (64 px); como a colisão continua nos corpos atuais (parede de 18 px), o
tileset é só visual e a escolha pode ser feita por captura, sem mexer no gerador.

## 4. Mapa de encaixe no código

| Ativo | Onde entra | Teste obrigatório |
| --- | --- | --- |
| TomMusic / Chequered Ink | `assets/audio/sfx/<cue>.ogg` ou `.wav`; `AudioDirector.CUE_PATHS` já procura os 10 nomes | `verify.sh` (stream ausente quebra o gate) + escuta dos 5 cues do `SESSAO_QA.md` |
| Pimen / Devkidd / Brackeys / ansimuz | `resources/fx/*.tres` (`FxDefinition`) e props animados | `capture_combat.tscn` (arco e telegraph legíveis) |
| jfranci | Ícones dos 6 nós de `GameState.SKILL_TREE` e status na ficha | `capture_sheet.tscn` nível 20 |
| Glionox | Ícone por `ItemData` no inventário/equipamento | `capture_sheet.tscn` + smoke de inventário |
| Crusenho / Foozle | `StyleBoxTexture` 9-slice nos `PanelContainer` de HUD/ficha | `capture_ui.tscn`, `capture_sheet.tscn` |
| HD Pack 1 / Hormelz | Pasta em `assets/characters/` + `CharacterSpriteSet` com `row_directions` e `target_height` | `capture_characters.tscn` (8 direções, pivô, escala) |
| Mini Dungeon | `TileMapLayer` visual na fase 4b; props via `PropPlacement` | `--seed=12345` antes/depois (layout idêntico) |

## 5. Ordem de adoção sugerida

**Onda 1 — áudio e ícones (fecha o 0.51 e melhora a ficha sem código estrutural)**
1. TomMusic + Chequered Ink: copiar só os cues usados, registrar `custom-commercial` e `cc0`,
   regenerar `docs/CREDITS.md`, rodar `verify.sh`.
2. jfranci (habilidades) e Glionox (itens): mapear ícones no resource de skill e no `ItemData`;
   conferir 16 px em 2× na ficha.

**Onda 2 — VFX 2D (substitui placeholders do `Fx`)**
3. Pimen Fire/Water + Devkidd Fire 1/2: criar `slash_arc`, `magic_impact`, `hit_spark`,
   `death_burst` e prop de tocha; captura de combate.
4. Brackeys: usar como textura de partícula para impacto/morte; pixelar antes de comparar.
5. ansimuz só depois de o autor confirmar a licença.

**Onda 3 — personagens (elenco e chefes)**
6. Comprar o tier completo do HD Pack 1 (US$ 7,96), validar o Knight grátis primeiro em
   `capture_characters.tscn`, depois montar `CharacterSpriteSet` 128 px para chefe/elite.
7. Hormelz como NPC/guarda na sala inicial; 33 animações dão margem para diálogo e idle.

**Onda 4 — cenário (0.52)**
8. Mini Dungeon free: testar 2× e 3× em `capture_screenshot.tscn`, escolher o múltiplo inteiro,
   depois ligar o `TileMapLayer` visual e comparar `--seed=12345`.

Cada onda segue o fluxo já documentado: baixar → inspecionar → copiar só o necessário →
`status=imported` + paths no manifest → `build_credits --write` → `verify.sh` verde → captura.

## 6. Riscos e pendências

| Risco | Packs afetados | Mitigação |
| --- | --- | --- |
| Licença não declarada | ansimuz, Duelyst | Não registrar no manifest até confirmação escrita; usar alternativa Pimen/Brackeys |
| "Royalty-free" não é CC0 | TomMusic, Foozle (este é CC0) | Registrar como `custom-commercial` e guardar o comprovante |
| 4 ou 6 direções | xzany Adventurer, Sscary | Não entram sem espelhamento/mapeamento novo; hoje o `DirectionalSprite` cai no idle da direção |
| Escala 16 px vs personagem 46 px | Atomic Realm, Glionox, jfranci, Gizmo | Múltiplo inteiro (2×/3×/4×) e captura antes de fixar |
| Estilo HD/pintado vs pixel | Foozle, Wenrexa, Rhos, Brackeys, Duelyst | Decidir por camada: HUD pode ser pintado, mundo não |
| 3D disfarçado de VFX | Binbun Status FX, SquigglyFish, Max Parata | Fora do renderer `gl_compatibility` 2D; aproveitar só WAV quando houver |
| Peso e redistribuição | TomMusic (317 MB), HD Pack (673 MB) | Copiar apenas o consumido; fontes ficam fora do repositório |
| AI disclosure | SquigglyFish (código com auxílio de IA, marcado no itch) | Se a política do projeto evitar, usar só como referência |
| Personagens modernos | Character Creator Modern | Só se houver guarda-roupa de fantasia; caso contrário, manter fora |

## 7. Veredito final

- **Integrar já:** TomMusic, Chequered Ink, jfranci, Glionox, Pimen Fire/Water, Devkidd Fire 1/2,
  Brackeys, Foozle, Crusenho, SmallScaleInt 8dir, HD Pack 1, Hormelz.
- **Integrar com ajuste:** ansimuz (licença), Atomic Realm (escala), Toffeecraft Fantasy/Elegant,
  zLizard, Xzany NPC, Sscary, Character Creator, SquigglyFish (só SFX), Wenrexa cursors,
  RhosGFX, Duelyst (retrato).
- **Descartar:** Xzany Adventurer (4 dir/34 px), Szadiart (side-view), Max Parata (3D),
  Binbun Status FX (3D), Aquanoctis (iso), Wenrexa UI Kit #4 (HD sci-fi).

Com isso, o projeto ganha áudio completo, ícones de habilidade/item, VFX de fogo/água, um
tileset de masmorra com quatro chefes e um segundo elenco 128 px — sem precisar mudar a
arquitetura de sprites nem o renderer.

Plano de execução por ondas: [PLANO_IMPLEMENTACAO_LOTE2.md](PLANO_IMPLEMENTACAO_LOTE2.md).
