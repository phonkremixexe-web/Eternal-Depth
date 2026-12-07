# Prompt mestre atualizado — Eternal Depths

Use este documento como briefing principal para continuar o desenvolvimento. Atualize a seção **Estado real do projeto** sempre que implementar ou corrigir um marco. Não descreva funcionalidades planejadas como se já estivessem prontas.

---

## Papel e objetivo

Atue como desenvolvedor sênior de jogos e arquiteto técnico especializado em Godot 4.x, GDScript, Action RPGs 2D, pixel art, sistemas de loot, combate e progressão. Desenvolva **Eternal Depths**, um Action RPG 2D de fantasia sombria com identidade própria, inspirado no ritmo de combate, exploração e caça a loot de ARPGs clássicos, sem copiar personagens, mapas, textos, interfaces ou propriedade intelectual de outros jogos.

Entregue o projeto em marcos incrementais. Cada marco deve produzir arquivos reais e organizados dentro do projeto Godot, atualizar a documentação e manter o que já funciona. Não substitua um projeto funcional por pseudocódigo ou apenas por um plano.

## Visão do jogo

A lenda fala de uma masmorra ancestral que guarda o Elixir da Vida Eterna. Quatro guerreiros entram nela por motivos pessoais e conflitantes:
- **Kael, o Guardião:** busca salvar a irmã e proteger o que resta de seu reino.
- **Lyra, a Assassina:** procura respostas sobre o desaparecimento de sua família e uma conspiração ligada à masmorra.
- **Eldrin, o Mago:** quer impedir que um conhecimento proibido destrua o mundo.
- **Ragnor, o Patrulheiro:** segue rastros de uma corrupção que ameaça sua terra natal.

O jogo é single-player local/offline. Ranking global e mercado/trocas são recursos online opcionais e nunca devem ser necessários para jogar ou progredir.

## Direção e controles

- Godot 4.x, GDScript tipado sempre que razoável.
- Action RPG 2D em pixel art, fantasia sombria.
- Câmera híbrida top-down/diagonal, centrada no jogador, com rotação contínua de 360 graus e zoom.
- Movimento relativo à orientação da câmera.
- Teclas padrão: WASD/setas para mover; **mouse para mirar** (direção/animação/golpe seguem o cursor); Q/E para girar; Espaço ou mouse esquerdo para ataque; 1/2 para habilidades; F para interagir/coletar; Tab para a ficha; Esc para pausa; F5 para salvar.
- Manter controles remapeáveis e preparados para controle/gamepad em marco futuro.

## Classes e progressão planejadas

- Quatro classes jogáveis com atributos, silhuetas, habilidades, passivas e estilo próprios. Não afirmar que estão completas enquanto houver placeholders.
- Progressão de nível 1 a 60; cada nível concede um ponto para distribuir entre força, agilidade, defesa e vitalidade.
- Após o nível 60, implementar Excelência.
- Dificuldades adicionais desbloqueadas após nível 60: Pesadelo, Tormento e Infernal.
- Itens com raridades normal, mágico, raro, lendário e mítico; afixos aleatórios, conjuntos e builds.
- Inventário, equipamentos, ouro, crafting e economia balanceada.

## Masmorras e combate planejados

- Masmorras com geração procedural reproduzível por seed, salas conectadas, corredores, ramificações, segredos, portas, chaves, armadilhas, altares, baús, eventos e chefes.
- Inimigos de várias famílias, com comportamentos distintos, elites e chefes com padrões legíveis, telegraphs e fases reais.
- Loot de inimigos, baús, chefes e eventos.
- Combate responsivo, feedback visual/sonoro, hit feedback, esquiva, bloqueio, efeitos de status e habilidades.
- Câmera e interface devem continuar legíveis com rotação ativa.

## Automação e economia

- O jogador pode jogar manualmente ou ativar rotinas automáticas apenas em atividades PvE permitidas.
- Automação deve ser transparente, configurável e equilibrada; não deve permitir exploração abusiva nem gerar vantagem injusta em ranking.
- Tarefas diárias/semanais e caixas de recompensa devem poder ser obtidas jogando.
- Evitar pay-to-win, loot boxes predatórias, pressão artificial e monetização que venda poder.
- Mercado e ranking online exigem backend seguro, validação no servidor, transações atômicas, prevenção contra duplicação/fraude e proteção de dados.

## Comunidade e distribuição

- Planejar lançamento futuro na Steam.
- Preparar suporte a mods e conteúdo da comunidade com formatos documentados e limites de segurança.
- Packs de personagem em uso: https://smallscaleint.itch.io/hd-8-directional-top-down-character-pack-1 (Knight HD, herói) e https://smallscaleint.itch.io/8-directional-top-down-character-pack (Thug 16-bit). O HD Survivor vem do pack gratuito da mesma autora. Os PNGs consumidos pelo jogo estão em `assets/characters/`; não redistribuir os zips/fontes do pack nem inventar arquivos que o pack não tenha.

## Estado real do projeto (atualizado no Marco 0.43)

**Base existente:**
- Projeto Godot 4 com cena inicial de seleção de personagem.
- Resources de dados para as quatro classes e recursos de habilidades iniciais.
- Câmera Camera2D com rotação de 360° e zoom; movimento relativo à câmera.
- Player placeholder desenhado por código, ataque básico, uso inicial de habilidades, vida e atributos iniciais.
- Inimigos com perseguição e dano de contato.
- XP, níveis iniciais, inventário simples, ouro, drops com raridade e save JSON local.
- Marco 0.3: sequência procedural reproduzível de sete salas conectadas por corredores, entrada, salas de combate e santuário do chefe; três arquétipos de inimigos comuns; baús; armadilhas; Guardião Abissal com três faixas de fase; recompensa de chefe.
- Marco 0.31: grafo ramificado determinístico de 7–9 salas (`dungeon_generator.gd`), paredes com colisão e portas que fecham a sala até limpar os inimigos; armadilhas com telegraph e desarme; chefe com investida e Nova Abissal telegrafadas por fase; linha de visão bloqueada por paredes; minimapa gráfico com fog of war; renascimento na entrada; `--seed` por linha de comando.
- Validação real: Godot 4.7.2 stable, import headless, `tools/smoke_test.tscn` com 365 verificações (piso `MIN_CHECKS` impede aprovação com etapas puladas) e capturas em `screenshots/gameplay.png`, `characters.png`, `combat.png`, `dodge.png`, `ranged.png`, `sheet.png`, `secrets.png`, `pause.png`, `floor_summary.png` e `excellence.png`.
- Marco 0.34: combate legível — dano do herói no quadro de impacto (`attack_windup` 0,12 s) e só contra alvos à frente; vilões comuns armam golpe com arco telegrafado (0,34 s) que pode ser esquivado; números de dano flutuantes (`FloatingText`), flash de dano e `tools/capture_combat.tscn`.
- Marco 0.35: esquiva com i-frames (`Rolling.png`, 0,22 s), bloqueio (`ShieldBlockMid.png`, 30% do dano) e stamina com barra no HUD; ações `dodge`/`block` com gamepad; `tools/capture_dodge.tscn`.
- Marco 0.36: quarto arquétipo atirador com mira telegrafada e projétil com colisão em parede (`Projectile`), elites (2× vida, 1,4× dano, aura) e roster embaralhado por sala; `tools/capture_ranged.tscn`.
- Marco 0.37: `GameState.derived()` (classe + atributos + equipamento), `spend_point`, `equip`/`unequip`, ficha com Tab (`scenes/ui/character_sheet.tscn`), save com equipamento e `SaveManager.save_path` isolado para testes/capturas.
- Marco 0.38: porta trancada por chave em uma ponte do grafo (chave sorteada só entre as salas alcançáveis sem a porta), câmara secreta em beco fora do caminho principal atrás de parede quebrável (`BreakableWall`, grupo `breakables`), altares com buff de 75 s (Fúria/Guarda/Vento, custo de 20% da vida) e `GameState.keys` no save; `tools/capture_secrets.tscn`.
- Marco 0.4 (parte 1): `ItemData` (`scripts/data/item_data.gd`) substitui os dicionários de loot, com raridade Normal→Mítico, poder base por slot e afixos de dano/vida/defesa; `LootGenerator` rola loot determinístico por seed (chefe sempre Lendário/Mítico); `GameState` usa `Array[ItemData]`/slot→`ItemData`, limite de 24 itens, comparação com o equipado e save via `to_dict`/`from_dict` (saves antigos convertidos); ficha mostra afixos, limite e delta; captura `screenshots/sheet.png`.
- Marco 0.50: efeitos de status (`poison`, `burn`, `slow`, `stun`) aplicados por habilidades (`SkillData.status_id`), duas habilidades assinatura por classe conforme `starting_skill_ids`, árvore de 3 nós por classe (níveis 5/12/20) com 1 ponto por nó, rendido no nível do nó (`skill_point_levels()`) em `GameState.SKILL_TREE`/`skill_bonuses()` e seção HABILIDADES na ficha; persistido no save.
- Marco 0.53: tarefas semanais (`WEEKLY_TASKS`, reset por época, hooks em chefe/elite/descida), fragmentos ao desmontar + receitas de forja (`RECIPES`, `craft_recipe`), ordenação de inventário (`sort_inventory`) e cache estático de `SpriteFrames` no `DirectionalSprite`.
- Marco 0.47: eventos de andar (`GameState.EVENTS`, `floor_event`, `set_floor_event`, bônus em `derived()`, sorteio determinístico em `DungeonWorld._roll_floor_event`, HUD e save) e tarefas diárias locais (`DAILY_TASKS`, `daily_progress`/`daily_date`, `register_daily`, reset por data com `date_override` para testes, recompensa única em essência e painel “Tarefas diárias” na pausa).
- Marco 0.46: filtro de loot (`GameState.loot_filter`, `LOOT_FILTER_LABELS`, `loot_allowed`) com coleta automática de drops a até 30 px (`DungeonWorld._auto_collect_loot`), seletor “Coletar:” na ficha e persistência no save; o resto fica no chão para coleta manual com F.
- Marco 0.45: forja por slot/raridade com custo em essência (`CRAFT_COST`, `craft_item`, `LootGenerator.create`) e encantamento dirigido que garante o afixo pedido no primeiro slot (`enchant_item(item, stat)`, `LootGenerator.roll_affix_for`); seção FORJA na ficha com seletores e botão “Forjar (custo)”; captura `screenshots/sheet.png`.
- Marco 0.44: Excelência pós-60 (`MAX_LEVEL = 60`, `EXCELLENCE_MAX = 10`, XP extra vira níveis e pontos em dano/vida/defesa via `spend_excellence`), dificuldades Pesadelo/Tormento/Infernal (`DIFFICULTY_SCALE` 1,0/1,35/1,7/2,1) liberadas no nível 60, persistidas e aplicadas por `apply_difficulty` no spawn de inimigos/chefes; HUD mostra Excelência/XP e dificuldade; ficha tem seção EXCELÊNCIA; captura `screenshots/excellence.png`.
- Marco 0.43: essência de craft (`GameState.essence`, persistida) com desmontagem por raridade (`SALVAGE_ESSENCE`), encantamento que gasta essência e rerola afixos (`ENCHANT_COST`, `LootGenerator.reroll_affixes`) e botões ✦/♻/X na ficha; equipado não pode ser desmontado/descartado; captura `screenshots/sheet.png`.
- Marco 0.42: `ItemSetData` (`scripts/data/item_set_data.gd`) com bônus por peças em `resources/items/sets/` (Guarda do Abismo e Vigília de Brasa); peças de conjunto em loot Raro+ (`LootGenerator.roll` recebe `GameState.item_sets`), bônus somado em `derived()` via `set_bonuses()`, seção CONJUNTOS na ficha, filtros de inventário por slot, descarte em dois cliques (`GameState.discard_item`) e `set_id` no save; captura `screenshots/sheet.png`.
- Marco 0.41: autoload `InputBindings` remapeia 15 ações de teclado via `Esc → Controles` (captura da próxima tecla, cancelar com Esc, conflitos trocam teclas, restaurar padrão); `GameState.keybindings` persiste no save e é reaplicado no `InputMap` no load; HUD monta a ajuda com as teclas atuais. Captura `screenshots/controls.png`.
- Correção pós-0.40 (mira): `PlayerCharacter` calcula `facing` pelo cursor a cada quadro (`aim_direction_from`, `aim_point_override` para testes/capturas), a animação 8 direções acompanha a mira e o golpe acerta o alvo apontado mesmo andando para outro lado; em headless a mira fica desligada. 242 verificações e `tools/capture_aim.tscn`.
- Marco 0.40: `BalanceData`/`resources/balance/default_balance.tres` como fonte única de arquétipos, chefe, elites e escala por andar (o mundo e `GameState.difficulty_scale()` consomem o Resource); autoload `RunStats` com telemetria por andar (tempo, tempo por sala, mortes, dano real tomado, ouro e XP), linha `[TELEMETRIA]` no fim do andar e campos extras no resumo; checklist em `docs/SESSAO_QA.md` (sessão humana ainda pendente).
- Marco 0.39: autoload `AudioDirector` com buses `SFX`/`Music`, sons sintetizados em memória (golpe, impacto, morte, baú, porta, armadilha, altar, chefe, nível, segredo) e loop ambiente; `GameState.play_cue()` como canal único; menu de pausa (`Esc`) com continuar/opções de volume/voltar à seleção/sair e volumes no save; `FloorSummary` com tempo, mortes, ouro, XP e nível; escadas na sala do chefe, `world.descend()` e escala de dificuldade `1 + 0,18 × (andar − 1)`; `tools/capture_ui.tscn`.
- Marco 0.32: pipeline de sprites 8 direções (`DirectionalSprite`, `CharacterSpriteSet`) para herói (`assets/characters/hero/`) e inimigos (`assets/characters/enemies/<personagem>/`), com detecção de frame 128/64, animação por direção relativa à câmera e fallback placeholder.
- Marco 0.33: arte real integrada — herói **HD Knight**, vilões **Thug 16-bit** e **HD Survivor** (chefe). Ordem de linhas dos packs (`e, se, s, sw, w, nw, n, ne`) separada dos setores do jogo, escala pela altura real do personagem, pivô nos pés, filtro nearest em frames de 64 px, ataque/morte animados nos inimigos, barra do chefe sobre o sprite e `tools/capture_characters.tscn` para conferir as 8 direções.

**Limitações conhecidas:**
- O layout usa grade fixa; há uma porta com chave e uma câmara secreta por andar, mas não salas de tamanhos variados.
- Pontos de atributo são distribuídos na ficha (Tab); falta comparar itens lado a lado e limite de inventário.
- Inimigos comuns perseguem e têm um único golpe telegrafado; existem elites e um atirador, mas ainda faltam variantes de ataque por arquétipo.
- Esquiva (i-frames), bloqueio e stamina existem; o escudo não apara projéteis e o bloqueio não trava a direção.
- A forja não usa materiais/receitas e o encantamento dirigido fixa só o primeiro afixo; ordenação de inventário ainda falta; conjuntos, filtros, descarte, desmontagem, encantamento, Excelência e dificuldades já existem; afixos cobrem só dano, vida e defesa.
- Tarefas diárias e semanais existem; faltam rotinas de combate automáticas. Os eventos de andar são só de estatística (sem escolhas narrativas).
- A dificuldade escolhida só afeta inimigos/chefes gerados depois; a sala atual não é reescalada, e XP/ouro não aumentam com ela.
- O áudio é sintetizado em código (placeholder funcional), sem música composta; o remapeamento cobre só teclas físicas (mouse/gamepad fixos), sem combinações.
- A descida recarrega a cena principal, sem transição animada nem resumo acumulado da descida.
- O balanceamento é uma primeira tabela no Resource; os números ainda não foram calibrados por sessão humana (checklist em `docs/SESSAO_QA.md`).
- A telemetria é local e de sessão; não vai para o save nem para servidor.
- As quatro classes usam a mesma folha do Knight; Lyra, Eldrin e Ragnor ainda não têm sprites próprios (`sprite_folder` no Resource da classe permite trocar).
- O Thug e o Survivor são vilões genéricos; inimigos comuns seguem causando dano de contato e só têm a animação de ataque como feedback.
- Habilidades são uma base demonstrativa; Lyra e Ragnor ainda não têm kits exclusivos completos.
- Não há backend, ranking, mercado, modo automático, Steamworks ou sistema de mods pronto.
- O jogo foi validado headless (import, smoke test e captura de tela); ainda falta uma sessão manual de jogo no editor para avaliar sensação de combate e balanceamento.

## Regras obrigatórias de engenharia

1. Antes de editar, inspecione os arquivos existentes e preserve a estrutura e recursos já implementados.
2. Use APIs compatíveis com Godot 4.x; não misture sintaxe de Godot 3.
3. Prefira cenas reutilizáveis e Resources para dados de personagens, inimigos, itens, habilidades e salas.
4. Use seeds explícitas para que uma masmorra possa ser reproduzida e depurada.
5. Evite lógica de gameplay concentrada em um único script. Separe geração, combate, dados, UI, save e interação.
6. Valide referências de cenas, caminhos `res://`, nomes de ações de input e sinais.
7. Inclua tratamento para ausência de dados e save antigo.
8. Não use assets sem licença, não copie conteúdo protegido e não prometa recursos online sem backend.
9. Ao final de cada marco, atualize README, roadmap e este prompt mestre.
10. Informe exatamente o que foi implementado, o que é placeholder, o que não foi testado e qual é o próximo marco.
11. Não introduza sistemas de monetização predatórios ou vantagens pagas.
12. Prefira mudanças pequenas, jogáveis e verificáveis.

## Próxima etapa recomendada — QA manual e polimento

Prioridade técnica:
1. Rodar a sessão manual de `docs/SESSAO_QA.md` e ajustar `resources/balance/default_balance.tres` com base na telemetria (calibrar também custos de forja/encantamento, eventos de andar e multiplicadores de dificuldade).
2. Troca dos sons placeholder por assets CC0/compostos; transição de descida em vez de recarregar a cena.
3. Ordenação/hover de inventário, receitas com materiais e afixos exclusivos.
4. Depois: tarefas semanais, rotinas de combate (se aprovadas), kits/efeitos de status por classe, mais conjuntos, chefes e biomas; 0.6 online e 1.0 Steam só com backend/Steamworks definidos.

**Modo de trabalho esperado:** implemente o próximo conjunto coerente diretamente no projeto, atualize os arquivos de documentação, preserve o ZIP distribuível e forneça o link para a versão atualizada. Se o ambiente não tiver Godot instalado, diga claramente que a validação no editor continua pendente.
