# Eternal Depths — Godot 4

Protótipo incremental de Action RPG 2D de fantasia sombria.

## Requisitos e execução
- Godot 4.3 ou superior (validado com **Godot 4.7.2 stable**, GDScript, renderer `gl_compatibility`).
- Abra `project.godot` no editor Godot ou rode `godot --path .`.
- A cena inicial abre a seleção de personagem.
- Gate headless: `GODOT_BIN=/caminho/godot tools/verify.sh`.
- Semente fixa para reproduzir um andar: `godot --path . -- --seed=12345`.

## Controles
- Mouse: mirar — o herói, as animações de direção e o golpe seguem o cursor (até durante o movimento).
- WASD / setas: movimentar.
- Q / E: girar a câmera continuamente.
- Espaço / botão esquerdo / gamepad A: atacar.
- Shift / gamepad B: esquivar (rolamento com i-frames, custa stamina).
- Botão direito / gamepad LB: bloquear (reduz 70% do dano, drena stamina).
- 1 / 2: habilidades assinatura da classe escolhida.
- F: abrir baú próximo, destrancar porta com chave, ativar altar, desarmar armadilha em repouso ou coletar loot.
- Tab: ficha do personagem (distribuir pontos, equipar e desequipar).
- Esc / gamepad Select: pausa (continuar, opções de volume, **controles** para remapear teclas, voltar à seleção, sair).
- F5: salvar manualmente.
- Após o chefe: F perto das escadas desce para o andar seguinte (mais difícil).
- Roda do mouse: zoom.

## Build exportável e telemetria
- `export_presets.cfg` traz o preset **Windows Desktop**; `GODOT_BIN=... tools/export_build.sh`
  gera `build/eternal_depths.exe` (validado nesta máquina).
- `GODOT_BIN=... tools/telemetry_run.sh --seed=12345 --class=kael` roda um bot headless e imprime
  `[TELEMETRIA-AUTO]` com tempo, abates, dano dado/tomado, ouro, XP e DPS — ponte para a sessão
  humana do Marco 0.49.

## Implementado até o Marco 0.54
- Seleção inicial entre Kael, Lyra, Eldrin e Ragnor, com dados em Resources.
- Câmera com rotação contínua de 360°, zoom e movimento relativo à câmera.
- Player com sprite do Knight, ataque com dano no quadro de impacto e só à frente, vida, invulnerabilidade curta e habilidades iniciais.
- Inimigos comuns em três arquétipos visuais/estatísticos, com sprite, golpe telegrafado e recuo para o ponto de origem.
- Combate legível: números de dano flutuantes, flash de dano, arco do golpe e telegraph de vilão (Marco 0.34).
- Esquiva com i-frames, bloqueio com escudo e barra de stamina no HUD (Marco 0.35).
- Quatro arquétipos, atirador com projétil telegrafado e vilões elite com aura (Marco 0.36).
- Ficha com atributos derivados, quatro slots de equipamento e inventário equipável (Marco 0.37).
- Porta trancada por chave (chave sempre alcançável sem a porta), altares com buff temporário pago em vida e câmara secreta atrás de parede quebrável (Marco 0.38).
- Áudio com buses `SFX`/`Music`, sons sintetizados em código (golpe, impacto, morte, baú, porta, armadilha, altar, chefe, nível) e loop ambiente (Marco 0.39).
- Menu de pausa com opções de volume persistidas no save, tela de fim de andar (tempo, mortes, ouro, XP, nível) e escadas para descer com dificuldade crescente (Marco 0.39).
- Números de combate em um Resource editável (`resources/balance/default_balance.tres`): arquétipos, chefe, elites e escala por andar (Marco 0.40).
- Telemetria local por andar (tempo, tempo por sala, mortes, dano tomado, ouro e XP), exibida no resumo e impressa como `[TELEMETRIA]` no log (Marco 0.40).
- Mira pelo mouse: `facing` e animação 8 direções seguem o cursor a cada quadro, e o ataque acerta o alvo apontado (mesmo que o movimento vá para outro lado).
- Remapeamento de teclas em Esc → Controles, com troca automática em conflitos, restaurar padrão, persistência no save e linha de ajuda do HUD dinâmica (Marco 0.41).
- Itens como Resource (`ItemData`) com raridade, poder base e afixos de dano/vida/defesa; loot gerado por seed, com garantia de lendário no chefe (Marco 0.4).
- Inventário com limite de 24 itens, comparação automática com o item equipado na ficha e saves antigos convertidos (Marco 0.4).
- Conjuntos de itens com bônus por peças (2 e 4), seção CONJUNTOS na ficha, filtros por slot e descarte em dois cliques (Marco 0.42).
- Essência de craft: desmontar itens rende essência pela raridade e encantar gasta essência para rerolar os afixos, direto na ficha (Marco 0.43).
- Excelência pós-60: XP extra vira níveis de Excelência com pontos em dano/vida/defesa, e as dificuldades Pesadelo, Tormento e Infernal ficam liberadas no nível 60 (Marco 0.44).
- Forja de itens na ficha: escolher slot e raridade (Mágico→Mítico) pagando essência e encantar buscando um afixo específico (Marco 0.45).
- Filtro de loot (“Coletar:” na ficha) com coleta automática dos drops próximos acima da raridade escolhida; o resto fica no chão para pegar com F (Marco 0.46).
- Evento por andar (Fúria, Guarda, Vigor ou Névoa) sorteado pela seed e exibido no HUD, e três tarefas diárias locais com recompensa em essência no menu de pausa (Marco 0.47).
- Infraestrutura de assets (Marco 0.48): manifest de licenças + `docs/CREDITS.md` gerado e checado no gate, autoload `Fx` para VFX one-shot com ganchos de combate, áudio real com fallback sintetizado e música com crossfade, `sprite_id`/`sprite_set` para novos personagens, NPCs na sala inicial, props determinísticos, transição de descida/morte e seção de créditos na pausa.
- Habilidades e status (Marco 0.50): cada classe tem duas habilidades assinatura (Kael atordoa, Lyra envenena, Eldrin queima, Ragnor desacelera/incendeia), inimigos sofrem veneno, queimadura, lentidão e atordoamento, e a ficha lista a árvore de habilidade da classe (ampliada para dois nós por degrau no Marco 0.54).
- VFX reais dos packs instalados (Marco 0.51, parcial): impacto, morte e impacto mágico usam o `SpriteFrames` do Northleaf; o áudio e a transição por shader ainda dependem de download.
- Tarefas semanais e economia de materiais (Marco 0.53): semana reinicia sozinha com recompensas em essência, desmontar rende fragmentos usados em receitas de forja, inventário ordena por slot/raridade/poder e os inimigos compartilham `SpriteFrames` em cache.
- Escolha na árvore de habilidades (Marco 0.54): dois nós por degrau (5/12/20) e um ponto por degrau — o jogador escolhe 1 de 2 em cada nível.
- Segundo chefe (Marco 0.54): andares pares trazem a **Ceifadora do Abismo**, com arremetida e salva de três projéteis telegrafadas, em vez do Guardião.
- Identidade de classe e game feel (Marco 0.54): aura na cor primária sob o herói, nome/cor da classe no HUD e tremor de câmera ao tomar e causar dano.
- Save versionado (Marco 0.54): `version` no arquivo, backup `.bak` antes de sobrescrever e recuperação automática de JSON corrompido.
- Masmorra gerada por seed com grafo ramificado de 7–9 salas, sem sobreposição e com rotas alternativas.
- Paredes com colisão real, corredores e portas que trancam a sala durante o combate.
- Salas de entrada, combate, câmara do tesouro e santuário do chefe.
- Baús por tipo, armadilhas com telegraph e desarme, loot, raridades e ouro.
- Guardião Abissal com três fases e ataques telegrafados (investida e Nova Abissal).
- Minimapa gráfico com fog of war, cone de câmera e marcadores de chefe/tesouro.
- Personagens 8 direções com arte real dos packs da SmallScaleInt: herói **HD Knight**,
  vilões **Thug 16-bit** e **HD Survivor** (chefe). Animação por direção, morte animada,
  filtro nearest para pixel art e pivô nos pés (Marco 0.33).
- Recompensa de chefe, XP, níveis, inventário e save local JSON (inclui a seed do andar).

## Sprites de personagem
Folhas com 8 linhas (direções) e N colunas (frames) em `assets/characters/hero/` (Knight HD
128×128) e `assets/characters/enemies/<personagem>/` (Thug 64×64, Survivor 128×128).
Ordem das linhas dos packs: `e, se, s, sw, w, nw, n, ne`. Se faltar arquivo, cada personagem
volta ao placeholder procedural. Instruções, escala e licença em `assets/characters/README.md`.

Conferência visual das direções: `godot --path . res://tools/capture_characters.tscn`
(gera `screenshots/characters.png`). Vitrine de combate:
`godot --path . res://tools/capture_combat.tscn` (gera `screenshots/combat.png`). Ameaça à distância:
`godot --path . res://tools/capture_ranged.tscn` (gera `screenshots/ranged.png`). Segredos:
`godot --path . res://tools/capture_secrets.tscn` (gera `screenshots/secrets.png`). Menus:
`godot --path . res://tools/capture_ui.tscn` (gera `screenshots/pause.png` e
`screenshots/floor_summary.png`). Mira: `godot --path . res://tools/capture_aim.tscn`
(gera `screenshots/aim.png`). Excelência: `godot --path . res://tools/capture_excellence.tscn`
(gera `screenshots/excellence.png`).

## Limitações atuais
Este é um protótipo em desenvolvimento, não um jogo completo. Só há uma porta com chave e uma câmara secreta por andar; o projétil inimigo não é aparado pelo escudo; a forja não usa materiais nem receitas com múltiplos afixos escolhidos; não há tarefas semanais nem rotinas de combate automáticas; inimigos comuns têm um único golpe; kits de classe estão incompletos; Lyra, Eldrin e Ragnor usam a folha do Knight. O áudio é sintetizado em código (placeholder) e a descida recarrega a cena sem transição. A automação cobre só coleta de loot e tarefas; backend, ranking, mercado, Steamworks e mods ainda não estão implementados, e a dificuldade só afeta inimigos gerados depois da escolha.

## Documentação
- `docs/ROADMAP.md`: marcos e pendências.
- `docs/PROMPT_MESTRE.md`: briefing vivo para continuar o projeto.
- `docs/MILESTONE_02.md`: registro do marco de seleção/classes.
- `docs/MILESTONE_03.md`: masmorra procedural inicial.
- `docs/MILESTONE_031.md`: grafo ramificado, paredes/portas, telegraphs e minimapa gráfico.
- `docs/MILESTONE_032.md`: pipeline de sprites 8 direções para herói e inimigos.
- `docs/MILESTONE_033.md`: arte real integrada, ordem das linhas, escala/pivô e morte animada.
- `docs/MILESTONE_034.md`: combate legível — windup, golpe à frente, números de dano e telegraph de vilão.
- `docs/MILESTONE_035.md`: esquiva com i-frames, bloqueio e stamina.
- `docs/MILESTONE_036.md`: elites, atirador e projéteis.
- `docs/MILESTONE_037.md`: atributos derivados, inventário e equipamento.
- `docs/MILESTONE_038.md`: chaves, altares e câmaras secretas.
- `docs/MILESTONE_039.md`: áudio, pausa/opções, fim de andar e descida.
- `docs/MILESTONE_040.md`: balanceamento em Resource e telemetria de sessão.
- `docs/MILESTONE_041.md`: remapeamento de teclas.
- `docs/MILESTONE_04.md`: itens (`ItemData`), afixos, limite e comparação de inventário.
- `docs/MILESTONE_042.md`: conjuntos, filtros e descarte de inventário.
- `docs/MILESTONE_043.md`: essência, desmontagem e encantamento.
- `docs/MILESTONE_044.md`: Excelência pós-60 e dificuldades.
- `docs/MILESTONE_045.md`: forja de itens e encantamento dirigido.
- `docs/MILESTONE_046.md`: filtro de loot e coleta automática.
- `docs/MILESTONE_047.md`: eventos de andar e tarefas diárias locais.
- `docs/MILESTONE_050.md`: status, habilidades por classe e árvore de habilidades.
- `docs/MILESTONE_051.md`: VFX reais dos packs instalados (áudio/transição pendentes).
- `docs/MILESTONE_053.md`: tarefas semanais, receitas com materiais, ordenação e cache.
- `docs/SESSAO_QA.md`: checklist da sessão manual (ainda pendente).
- `docs/PLANO_CONTINUACAO.md`: plano dos próximos marcos.
- `docs/ASSETS_REPORT.md`: análise dos 84 packs gratuitos (licença, perspectiva e veredito).
- `docs/PLANO_ASSETS.md`: plano de implementação em 8 fases (fundação, VFX, áudio, personagens, cenário, UI, conteúdo, release).
- `docs/BACKUP.md`: como criar snapshots e fazer rollback (`tools/backup.sh`, `tools/rollback.sh`).

## Assets de terceiros
A pasta `assets/` contém placeholders e instruções. Adicione apenas arquivos que você tenha direito de usar. Não redistribua os arquivos-fonte do pack de terceiros. Antes de integrar um pack novo, confira a licença em `docs/ASSETS_REPORT.md` e registre o crédito.
