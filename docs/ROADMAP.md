# Roadmap de Eternal Depths

## Marco 0.1 — Núcleo jogável
- [x] Projeto Godot 4 e cena principal
- [x] Câmera contínua de 360° e zoom
- [x] Movimento relativo à câmera
- [x] Combate inicial e inimigos perseguidores
- [x] Loot, raridades, XP e níveis
- [x] Save local

## Marco 0.2 — Personagens e combate (base inicial)
- [x] Seleção entre Kael, Lyra, Eldrin e Ragnor por Resources
- [x] Aplicação de atributos-base e aparência placeholder
- [x] Habilidades iniciais de demonstração
- [ ] Identidade mecânica completa e habilidades exclusivas para cada classe
- [x] Pipeline de spritesheets 8 direções (herói e inimigos) — Marco 0.32
- [x] Importar os arquivos dos packs, ajustar escala/ordem das direções e pivô — Marco 0.33
- [x] Esquiva, bloqueio e stamina — Marco 0.35
- [ ] Efeitos de status e árvore de habilidades
- [x] Equipamento completo e atributos derivados — Marços 0.37/0.4

## Marco 0.3 — Masmorra procedural (primeira versão)
- [x] Geração por seed de uma sequência conectada de sete salas
- [x] Salas de entrada, combate e santuário do chefe
- [x] Corredores conectando salas
- [x] Três arquétipos básicos de inimigos
- [x] Baús e armadilhas de dano
- [x] Chefe inicial com três faixas de fase por vida
- [x] Recompensa de chefe e texto de minimapa
- [x] Geração com grafo ramificado (rotas alternativas e 7–9 salas) — Marco 0.31
- [x] Salas secretas, portas com chave e altares — Marco 0.38
- [x] Armadilhas com telegraph visual e desarme — Marco 0.31
- [x] Chefes com padrões de ataque, telegraph e transições de fase — Marco 0.31
- [x] Minimapa gráfico com fog of war e marcador do jogador — Marco 0.31
- [x] Paredes com colisão, corredores e portas que trancam por combate — Marco 0.31

## Marco 0.31 — Validação e exploração (concluído)
- [x] Projeto validado no motor (Godot 4.7.2) com import headless, smoke test e captura de tela
- [x] Grafo ramificado reproduzível por seed, com `--seed` pela linha de comando
- [x] Portas que fecham a sala até limpar os inimigos
- [x] Telegraph e desarme de armadilhas
- [x] Ataques telegrafados e fases reais do chefe
- [x] Minimapa gráfico com fog of war
- [x] Morte com renascimento na entrada (correção)

## Marco 0.33 — Arte real integrada (concluído)
- [x] Herói com o HD Knight, vilões com o Thug 16-bit e o HD Survivor (chefe)
- [x] Ordem real das linhas dos packs (`e, se, s, sw, w, nw, n, ne`) e setores do jogo
- [x] Escala pela altura do personagem e pivô nos pés (sem flutuar)
- [x] Ataque e morte animados para inimigos; barra do chefe sobre o sprite
- [x] Direção de tela corrigida para inimigos com a câmera girada
- [x] `tools/capture_characters.tscn` para conferir as 8 direções visualmente
- [x] Gate `tools/verify.sh` falha se o smoke test não passar de verdade

## Marco 0.34 — Combate legível (concluído)
- [x] Dano do herói no quadro de impacto e apenas em alvos à frente
- [x] Golpe telegrafado dos vilões comuns (dá para esquivar andando)
- [x] Números de dano flutuantes e flash de dano nos dois lados
- [x] `tools/capture_combat.tscn` e 81 verificações no smoke test

## Marco 0.35 — Esquiva, bloqueio e stamina (concluído)
- [x] Ações `dodge`/`block` (teclado, mouse e gamepad)
- [x] Rolamento com i-frames e custo de stamina (`Rolling.png`)
- [x] Guarda que reduz 70% do dano, drena stamina e quebra sem stamina (`ShieldBlockMid.png`)
- [x] Barra de stamina no HUD e testes de i-frames/guarda/regeneração

## Marco 0.36 — Elites e ameaça à distância (concluído)
- [x] Projétil com colisão em parede e dano (`Projectile`)
- [x] Atirador com mira telegrafada e recarga
- [x] Elite com 2× vida, 1,4× dano, aura e barra dourada
- [x] Roster de arquétipos embaralhado por sala + 16% de elite

## Marco 0.37 — Atributos, inventário e equipamento (concluído)
- [x] Derivados de classe + atributos + equipamento (`GameState.derived()`)
- [x] Ficha com Tab: pontos, slots e inventário equipável
- [x] Save com equipamento e isolamento do save do jogador nos testes
- [x] Dano/defesa do jogador vindo dos derivados

## Marco 0.38 — Chaves, altares e câmaras secretas (concluído)
- [x] Porta trancada por chave garantida do lado alcançável (ponte do grafo)
- [x] Câmara secreta fora do caminho principal atrás de parede quebrável
- [x] Altares com buff temporário por andar e custo de vida
- [x] Testes de layout/porta/altar + 175 verificações no smoke test

## Marco 0.39 — Áudio, menus/pausa, opções e fim de andar (concluído)
- [x] Buses `SFX`/`Music` e sons procedural placeholders (golpe, impacto, morte, baú, porta, armadilha, altar, chefe, nível, segredo, ambiente)
- [x] Menu de pausa (Esc) com continuar, opções de volume, voltar à seleção e sair; volumes no save
- [x] Tela de fim de andar com tempo, mortes, ouro, XP e nível
- [x] Escadas após o chefe, descida para o próximo andar e escala de dificuldade por andar
- [x] `save_game` corrigido para F5 (estava em Esc) e 214 verificações no smoke test

## Marco 0.40 — Balanceamento e telemetria (implementado)
- [x] Resource único de balanceamento (`resources/balance/default_balance.tres`): arquétipos, chefe, elites e escala por andar
- [x] `dungeon_world.gd` sem números de inimigo nem escala duplicada (consome `GameState.balance`)
- [x] Telemetria local por andar (`RunStats`): tempo, tempo por sala, mortes, dano tomado, ouro e XP
- [x] Linha `[TELEMETRIA]` no fim do andar e campos extras no resumo
- [x] Checklist de sessão manual em `docs/SESSAO_QA.md`
- [ ] Sessão manual roteirizada (depende de jogar no editor e anotar sensação/bugs)
- [x] Correção: mira e animação de direções controladas pelo mouse (golpe acerta o alvo do cursor mesmo andando para outro lado) — `tools/capture_aim.tscn`

## Marco 0.41 — Remapeamento de teclas (concluído)
- [x] Autoload `InputBindings` com 15 ações e captura das teclas padrão do projeto
- [x] Menu de pausa → Controles (rolável) com Definir, captura da próxima tecla e cancelar com Esc
- [x] Conflito troca as teclas entre as ações; Restaurar padrão volta ao original
- [x] Persistência em `GameState.keybindings` no save e reaplicação no `InputMap` no load
- [x] Linha de ajuda do HUD dinâmica e captura `screenshots/controls.png`

## Marco 0.4 (parte 1) — ItemData, afixos e inventário (concluído)
- [x] `ItemData` (Resource) com raridade, poder base, afixos e bônus por slot
- [x] `LootGenerator` determinístico por seed, com garantia de lendário no chefe
- [x] Inventário/equipamento migrados para `ItemData` (saves antigos convertidos)
- [x] Limite de 24 itens com aviso e falha ao desequipar cheio
- [x] Comparação lado a lado na ficha e resumo com afixos

## Marco 0.42 — Conjuntos e gestão de inventário (concluído)
- [x] `ItemSetData` (Resource) com bônus por número de peças e dois conjuntos iniciais
- [x] Peças de conjunto no loot Raro+ e bônus aplicados em `GameState.derived()`
- [x] Seção CONJUNTOS na ficha (peças, próximo degrau e bônus ativo)
- [x] Filtros de inventário por slot e descarte em dois cliques
- [x] `set_id` persistido no save e 309 verificações no smoke test

## Marco 0.43 — Essência, desmontagem e encantamento (concluído)
- [x] Essência como moeda de craft, persistida no save e exibida na ficha
- [x] Desmontar itens do inventário em essência pela raridade (equipado protegido)
- [x] Encantar gasta essência e rerola os afixos mantendo raridade/poder
- [x] Botões ✦/♻/X na ficha com confirmação e 320 verificações no smoke test

## Marco 0.44 — Excelência pós-60 e dificuldades (concluído)
- [x] XP extra no nível 60 vira Excelência (10 níveis, 1 ponto cada)
- [x] Trilhas de Excelência em dano (+2), vida (+10) e defesa (+1)
- [x] Pesadelo/Tormento/Infernal liberados no nível 60, persistidos e aplicados ao spawn
- [x] HUD e ficha mostram Excelência/dificuldade; captura `screenshots/excellence.png`
- [x] 333 verificações no smoke test

## Marco 0.45 — Forja e encantamento dirigido (concluído)
- [x] Forjar item por slot/raridade pagando essência (`CRAFT_COST`)
- [x] Encantamento com afixo preferido garantido no primeiro slot
- [x] Seção FORJA na ficha com seletores de slot, raridade e afixo
- [x] 343 verificações no smoke test

## Marco 0.46 — Filtro de loot e coleta automática (concluído)
- [x] Seletor de raridade mínima (“Coletar:”) na ficha, persistido no save
- [x] Coleta automática de drops próximos respeitando o filtro
- [x] Drops abaixo do filtro ficam no chão e a coleta manual continua
- [x] 345 verificações no smoke test

## Marco 0.47 — Eventos de andar e tarefas diárias (concluído)
- [x] Evento por andar (Fúria/Guarda/Vigor/Névoa) determinístico pela seed, no HUD e em `derived()`
- [x] Evento persistido no save e limpo ao descer
- [x] Três tarefas diárias locais com recompensa única em essência e reset por data
- [x] Menu de pausa com “Tarefas diárias” e 365 verificações no smoke test

## Próximos marcos (detalhe em `docs/PLANO_CONTINUACAO.md`)

- [ ] **0.49** — Sessão de QA e calibração (fecha o 0.40): preencher `docs/SESSAO_QA.md` e ajustar `default_balance.tres` com telemetria
- [x] **0.50** — Identidade das classes: habilidade assinatura, efeitos de status e 3 nós de habilidade por classe
- [ ] **0.51** — Áudio, VFX e transição reais: Skulitom (CC0), `.tres` de VFX dos packs instalados, shader da Binbun (CC0)
- [ ] **0.52** — Conteúdo de masmorra: tileset/props (Bitcrawl, Dwarf Lands), NPCs com arte e segundo chefe
- [x] **0.53** — Fechar o 0.5: tarefas semanais, ordenação de inventário, receitas com materiais e cache de `SpriteFrames`
- [x] **0.54** — Build exportável, telemetria automática, identidade de classe, game feel, escolha na árvore, segundo chefe, save versionado e gate sem ruído
- [ ] Resto do 0.5: rotinas de combate (só se a sessão do 0.49 aprovar)

## Marco 0.4 — Progressão
- [x] Nível 60 e Excelência (Marco 0.44)
- [x] Pesadelo, Tormento e Infernal (Marco 0.44)
- [x] Itens míticos com afixos e raridades (Marco 0.4 — parte 1)
- [x] Conjuntos com bônus por peças (Marco 0.42)
- [x] Desmontagem e encantamento com essência (Marco 0.43)
- [x] Receitas de crafting e escolha de afixo (Marco 0.45)
- [x] Equipar/retirar itens (Marco 0.37)
- [x] Comparar atributos com o item equipado e limite de inventário (Marco 0.4 — parte 1)

## Marco 0.5 — Automação e eventos
- [x] Eventos por andar (Marco 0.47)
- [ ] Rotinas de combate configuráveis
- [x] Filtros de loot e coleta automática (Marco 0.46)
- [x] Tarefas diárias locais (Marco 0.47)
- [x] Tarefas semanais (Marco 0.53)

## Marco 0.48 — Infraestrutura de assets (concluído)
- [x] Manifest de licenças (`data/assets_manifest.json`) + `docs/CREDITS.md` gerado e checado no gate
- [x] Autoload `Fx` com `FxDefinition`, pool e ganchos de combate (arco, impacto, morte, flash, projétil)
- [x] Áudio real com fallback sintetizado e música com crossfade (`explore`/`boss`)
- [x] `sprite_id` por arquétipo, `sprite_set` por classe, pasta de chefes e NPCs
- [x] Props determinísticos e transição de descida/morte (`Transition`)
- [x] Créditos de assets no menu de pausa
- [ ] Baixar/importar os packs (VFX, áudio, personagens, props, tileset) — depende de download no itch.io
- [ ] Fase 4b: piso/paredes em `TileMapLayer` (depende de tileset)

## Marco 0.50 — Identidade das classes, status e habilidades (concluído)
- [x] `StatusEffect` com veneno, queimadura, lentidão e atordoamento; tick de dano e velocidade efetiva no inimigo
- [x] Habilidades assinatura por classe (`starting_skill_ids`) aplicadas nas teclas 1/2
- [x] Árvore por classe (níveis 5/12/20), 1 ponto por nó (no nível do nó), bônus em `derived()` — ampliada para 2 nós por degrau no 0.54
- [x] Seção HABILIDADES na ficha e persistência no save
- [x] 440 verificações no smoke test (piso 430)

## Marco 0.53 — Tarefas semanais e dívida de inventário (concluído)
- [x] Tarefas semanais (andares, chefes, elites) com reset por semana e recompensa única
- [x] Receitas com essência + fragmentos (fragmento ao desmontar) e botões na forja
- [x] Ordenação de inventário por slot/raridade/poder
- [x] Cache estático de `SpriteFrames` por folha/fps compartilhado entre inimigos
- [x] 440 verificações no smoke test (piso 430)

## Marco 0.54 — Build, telemetria e variedade (concluído)
- [x] `export_presets.cfg` com o preset Windows Desktop e `tools/export_build.sh`; export real gerado em `build/`
- [x] Telemetria automática headless (`tools/telemetry_run`) com abates e dano causado no `RunStats`
- [x] Identidade de classe sem asset novo: aura na cor primária e nome/cor no HUD
- [x] Tremor de câmera ao tomar e ao causar dano
- [x] Dois nós por degrau na árvore de habilidades (escolha 1 de 2) nas quatro classes
- [x] Segundo chefe Ceifadora do Abismo nos andares pares, com arremetida e salva de três projéteis
- [x] Save versionado (`SAVE_VERSION = 2`), backup `.bak` e recuperação de JSON corrompido
- [x] Gate imprime a contagem real de verificações e lê `MIN_CHECKS` do smoke
- [x] 479 verificações no smoke test (piso 478)

## Marco 0.6 — Online opcional
- [ ] Backend autenticado
- [ ] Ranking global validado
- [ ] Mercado com transações atômicas
- [ ] Proteção contra duplicação e fraude

## Marco 1.0 — Steam
- [ ] Steamworks
- [ ] Conquistas e estatísticas
- [ ] Testes de desempenho
- [ ] QA, acessibilidade, localização e suporte a mods
