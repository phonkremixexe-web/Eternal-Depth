# Plano de continuação — Eternal Depths

## Estado atual (fim do Marco 0.48)

Gate verde e reprodutível:

```
GODOT_BIN=/c/Users/PC/tools/godot/Godot_v4.7.2-stable_win64_console.exe tools/verify.sh
CHECKS: 441  FAILURES: 0   SMOKE RESULT: PASS   CREDITS CHECK OK   GATE_EXIT:0
```

- Jogável de ponta a ponta: seleção de classe → andar procedural → chefe → resumo → descida.
- Progressão completa até 60 + Excelência e três dificuldades pós-60.
- Itens (`ItemData`), conjuntos, essência, forja, encantamento, filtro e coleta automática.
- Eventos de andar, tarefas diárias, remapeamento de teclas, pausa/créditos, save JSON.
- Assets: 3 packs `imported` (sprites do herói/inimigos e dois packs de VFX) e 12 `planned`
  (`data/assets_manifest.json`); `docs/CREDITS.md` gerado e checado no gate.

### Lacunas que o plano ataca (em ordem de impacto)

1. **Nenhuma sessão humana de QA**: os números de `resources/balance/default_balance.tres` nunca
   foram calibrados por sensação de jogo; `docs/SESSAO_QA.md` está em branco.
2. **Identidade das classes**: Lyra, Eldrin e Ragnor usam a folha do Knight e têm kits
   demonstrativos; não há efeitos de status nem árvore de habilidades.
3. **Apresentação ainda placeholder**: áudio sintetizado em código, VFX sem `.tres` (mesmo com
   dois packs instalados), descida com `ColorRect` em vez do shader do pack.
4. **Cenário sem arte**: piso/paredes desenhados em `_draw`, sem tileset, props ou NPCs com arte
   real; uma porta com chave e uma câmara secreta por andar.
5. **0.5 incompleto**: faltam tarefas semanais e rotinas de combate; inventário sem ordenação;
   forja sem materiais/receitas.
6. **`cyberleaf_ui_sfx` no manifest sem poder ser obtido** (pack pago, sem arquivo): remover ou
   comprar antes de qualquer tentativa de instalação.

### Como usar este documento

As seções **0.49 a 0.53** são o plano ativo. As seções **0.35 a 0.47**, mais abaixo, ficam como
histórico do que já foi entregue: não reescrever, só consultar.

Regra de ouro herdada: priorizar **o que o jogador sente primeiro** e não construir sistemas em
cima de fundações que ainda vão mudar.

---

## Trilhas de trabalho

| Trilha | Marcos | Depende de |
| --- | --- | --- |
| **A — Sentir o jogo** | 0.49, 0.50, 0.53 | só código e uma sessão humana |
| **B — Arte e áudio reais** | 0.51, 0.52 | download dos packs no itch.io (conta do usuário) |
| **C — Fechamento** | 0.6 (online), 1.0 (Steam) | backend e decisão de escopo |

As trilhas A e B podem correr em paralelo: a B nunca bloqueia a A, porque todo asset tem
fallback (áudio sintetizado, VFX procedural, `_draw`).

---

## Marco 0.49 — Sessão de QA e calibração (fecha o 0.40)

**Por quê:** é o único marco declarado "implementado" mas não concluído. Todo ajuste de dano,
stamina e recompensa depois disso fica sem referência.

**Entregáveis**
- Rodar `docs/SESSAO_QA.md` com janela e `--seed=12345` (≈15 min, uma classe por vez).
- Preencher a tabela de bugs, as notas de sensação e colar a linha `[TELEMETRIA]`.
- Ajustar `resources/balance/default_balance.tres` só onde a telemetria justificar; anotar o
  antes/depois de cada número.
- Registrar o resultado em `docs/MILESTONE_049.md` e marcar o 0.40 como concluído no roadmap.

**Aceite**
- Checklist preenchido e arquivado; cada número alterado tem justificativa.
- `verify.sh` continua verde (408+ verificações) e as capturas de combate/pausa não regridem.

---

## Marco 0.50 — Identidade das classes, status e habilidades — CONCLUÍDO

**Por quê:** hoje as quatro classes compartilham sprite e jogam quase igual. É a maior distância
entre "protótipo com números" e "ARPG com builds".

**Entregáveis**
- Kit mínimo por classe em `resources/skills/` e `scripts/player/skill_controller.gd`: uma
  habilidade assinatura por classe (Kael guarda/contra-ataque, Lyra mobilidade/veneno, Eldrin
  controle à distância, Ragnor tiro/armadilha).
- Efeitos de status reutilizáveis (queimadura, veneno, lentidão, atordoamento) com duração,
  tick e ícone no HUD/inimigo.
- Árvore de habilidades simples, desbloqueada por nível, pontos persistidos no save e gastos na
  ficha (seção HABILIDADES). Começou com 3 nós; o 0.54 trouxe 2 opções por degrau (6 nós).
- Sprites próprios quando os packs de personagem entrarem (trilha B), com fallback no Knight.

**Aceite**
- Teste headless: cada classe aplica seu status, o tick respeita duração e o save preserva nós.
- `MIN_CHECKS` elevado; captura nova `screenshots/skills.png`.
- Nenhuma classe fica mais forte por padrão: dano por segundo medido e registrado no milestone.

---

## Marco 0.51 — Áudio, VFX e transição reais — PARCIAL (VFX entregues; áudio/transição dependem de download)

**Por quê:** a infraestrutura do 0.48 está pronta e ociosa; sem os arquivos, o jogo continua com
som sintetizado e efeitos procedurais.

**Entregáveis**
- Instalar `skulitom_fx_sounds` (CC0): SFX em `assets/audio/sfx/skulitom` e música em
  `assets/audio/music/skulitom`; ligar em `AudioDirector.CUE_PATHS`.
- Criar `resources/fx/*.tres` (`FxDefinition`) para `slash_arc`, `hit_spark`, `death_burst` e
  `magic_impact` usando os packs já instalados (Dotplays/Northleaf).
- Instalar `binbun_transitions` (CC0) e trocar o `ColorRect` de `scripts/autoload/transition.gd`
  pelo shader, mantendo a API `fade_to_scene()`.
- Opcional: `frakassets_magic` e `jasontomlee_slashfx` (CC-BY, exigem crédito no manifest).

**Aceite**
- Nenhum aviso de stream ausente no log do gate; todo cue com arquivo real.
- `docs/CREDITS.md` regenerado; `CREDITS CHECK OK`.
- Captura da descida e de um combate com VFX real; fallback ainda funciona com as pastas vazias.

---

## Marco 0.52 — Conteúdo de masmorra (tileset, props, NPCs, chefe)

**Por quê:** a masmorra é legível, mas genérica: piso e paredes em código, sem props nem NPCs
com arte, e só um chefe.

**Entregáveis**
- `bitcrawl` (tileset + props) e `dwarf_lands` (props 48 px) em `assets/tilesets/dungeon/` e
  `assets/props/`; Fase 4b: piso/paredes em `TileMapLayer` com colisão equivalente à atual.
- `sova_topdown`, `kbpixelart_npcs` e `hormelz_knight` para NPCs; `DungeonNpc.interact()` ganha
  diálogo curto e uma função real (vender poção, revelar sala, dar tarefa).
- Testar `tools/inspect_sprite_pack.tscn` em cada folha antes de registrar no manifest.
- Um segundo chefe (pode reutilizar sprite com padrões novos) e variação de tamanho de sala.

**Aceite**
- Layout idêntico por seed antes/depois do tileset (comparar `--seed=12345`).
- `verify.sh` verde e manifest com `status=imported` + paths reais.
- Capturas `screenshots/dungeon.png` e `screenshots/npcs.png`.

---

## Marco 0.53 — Fechar o 0.5 e a dívida de inventário — CONCLUÍDO

**Por quê:** completa o marco 0.5 e remove atritos que aparecem em toda sessão longa.

**Entregáveis**
- Tarefas semanais locais (mesmo padrão de `DAILY_TASKS`, reset por semana ISO).
- Rotinas de combate configuráveis **somente se** a sessão do 0.49 mostrar que ajudam; sempre
  PvE, transparentes e desligadas por padrão.
- Ordenação e hover do inventário (por slot, raridade e poder) na ficha.
- Receitas de forja com materiais e afixos exclusivos por receita.
- Cache estático de `SpriteFrames` por `(pasta, frame_size, altura)` — dívida técnica que cresce
  com o número de inimigos.

**Aceite**
- Testes de reset semanal com `date_override`; inventário ordenado sem perder seleção.
- `verify.sh` verde, `MIN_CHECKS` elevado, captura `screenshots/sheet.png` atualizada.

---

## Marco 0.54 — Build, telemetria e variedade — CONCLUÍDO

**Por quê:** depois do 0.53 sobravam itens destravados por código que não dependiam de download
nem da sessão humana; fechá-los aumenta o valor percebido sem tocar na trilha B.

**Entregáveis**
- `export_presets.cfg` (Windows Desktop) e `tools/export_build.sh`; export real validado.
- Telemetria automática headless (`tools/telemetry_run`) como ponte para o 0.49.
- Identidade de classe sem asset novo (aura + HUD) e tremor de câmera.
- Escolha real na árvore: dois nós por degrau (5/12/20) e um ponto por degrau.
- Segundo chefe (Ceifadora) nos andares pares, reutilizando o sprite do Survivor.
- Save versionado com backup `.bak` e recuperação de JSON corrompido.
- Gate sem ruído: contagem real e `MIN_CHECKS` lido do smoke.

**Aceite**
- ✅ 479 verificações, 0 falhas; gate verde; export gera `build/eternal_depths.exe`.
- Detalhes, comandos e limitações em `docs/MILESTONE_054.md`.

---

## Trilha de assets — ordem de instalação

Cada linha é um pack de `data/assets_manifest.json`; instalar um por vez, com gate verde entre
dois. Nenhum pack é redistribuído: só os arquivos que o jogo consome entram no repositório.

| # | Pack | Licença | Destrava |
| --- | --- | --- | --- |
| 1 | `skulitom_fx_sounds` | cc0 | áudio e música reais (0.51) |
| 2 | `binbun_transitions` | cc0 | transição da descida (0.51) |
| 3 | `scrappy_pixel_burst` | cc0 | VFX extras sem crédito |
| 4 | `frakassets_magic` | cc-by | magia/impacto (crédito obrigatório) |
| 5 | `jasontomlee_slashfx` | cc-by | arco do golpe (crédito obrigatório) |
| 6 | `hormelz_knight` | cc0 | NPC cavaleiro (0.52) |
| 7 | `sova_topdown` | custom-commercial | props e NPCs HD (0.52) |
| 8 | `bitcrawl` | custom-commercial | tileset e props (0.52) |
| 9 | `kbpixelart_npcs` | custom-commercial | NPCs medievais (0.52) |
| 10 | `dwarf_lands` | custom-commercial | props 48 px (0.52) |
| 11 | `demon_door` | custom-commercial | porta do chefe (0.52) |
| 12 | `synapse_portal` | custom-commercial | portal da escada (0.52) |
| — | `cyberleaf_ui_sfx` | custom-commercial | **bloqueado**: pack pago, arquivo inexistente; remover do manifest ou comprar |

Fluxo por pack: baixar → `inspect_sprite_pack` (quando for folha) → copiar só o necessário
→ `status=imported` + paths → `build_credits --write` → `verify.sh`.

---

## Depois do 0.53 (só com decisão explícita)

- **0.6 Online opcional:** backend autenticado, ranking validado no servidor, mercado atômico.
  Nada disso deve ser necessário para jogar; só começar com hospedagem e auth definidos.
- **1.0 Steam:** Steamworks, conquistas, i18n PT/EN, acessibilidade (remap completo, escala de
  UI, alto contraste, modo daltônico), suporte a mods e QA de desempenho.

---

## Riscos e critérios de parada

- **Escopo:** qualquer marco que passe de ~1 dia de trabalho deve ser dividido; o gate é a
  definição de pronto, não "parece funcionar".
- **Assets:** se um download exigir compra ou conta que o usuário não tem, o pack fica `planned`
  e o marco usa fallback. Nunca inventar arquivo nem baixar de espelho não oficial.
- **Balanceamento:** número só muda com telemetria ou sessão registrada; nunca "no olho".
- **Regressão:** `MIN_CHECKS` sobe junto com o total de verificações; queda de cobertura é falha.
- **Parada:** cada marco termina com `verify.sh` verde, docs atualizados (README, ROADMAP,
  PROMPT_MESTRE, milestone novo) e `docs/CREDITS.md` em dia quando houver asset novo.

---

## Próxima ação imediata

1. Agendar a sessão do 0.49 (15 min com `--seed=12345`), usando antes
   `GODOT_BIN=... tools/telemetry_run.sh --seed=12345 --class=kael` para ter números de
   referência; depois preencher `docs/SESSAO_QA.md`.
2. Baixar o pack 1 da trilha de assets (Skulitom, CC0) e ligar `AudioDirector.CUE_PATHS`.
3. Rodar as capturas visuais com janela (`tools/capture_*.tscn`) para conferir aura, tremor e
   a placa da Ceifadora.

---

## Histórico (0.35–0.48)

## 0.35 — Esquiva e bloqueio (game feel) — CONCLUÍDO

**Por quê:** o combate já tem telegraph; falta a resposta do jogador. Sem esquiva, o único contra
é andar para fora do raio, o que deixa o combate raso.

**Entregáveis**
- Ações `dodge` (Shift / gamepad B) e `block` (botão direito / gamepad LB) no `project.godot`.
- Rolamento usando `Rolling.png` do pack do Knight; i-frames de 0,25 s, cooldown de 0,6 s.
- Bloqueio com `ShieldBlockStart/Mid`: reduz 70% do dano, drena stamina, trava o ataque.
- Stamina no `PlayerCharacter` + barra no HUD (`hud.gd`), regeneração com atraso.
- Inimigos respeitam i-frames (já usam `take_damage`, que checa `invulnerable_time`).

**Aceite**
- Teste: rolar durante o telegraph do vilão evita o dano; atacar/bloquear gastam stamina;
  bloqueio reduz o dano recebido em ~70%; stamina regenera após 1 s sem uso.
- Captura nova: `screenshots/dodge.png` mostrando rolamento + barra de stamina.

---

## 0.36 — Elites, alcance e variedade de ameaça — CONCLUÍDO

**Por quê:** todos os vilões comuns se comportam igual e todos são corpo a corpo. A arena fica
previsível depois da terceira sala.

**Entregáveis**
- Modificador de elite (1 a cada 6 inimigos): 2× vida, 1,4× dano, 1,5× XP, aura/tinta distinta.
- Arquétipo à distância usando o rifle do Survivor: projétil com telegraph de mira e colisão com
  parede (bloqueio por linha de visão já existe).
- `scripts/effects/projectile.gd` reaproveitável (dano, dono, tempo de vida, camada).
- Ajuste da tabela de arquétipos por sala (não repetir o mesmo em sequência).

**Aceite**
- Teste: elite nasce com 2× vida e XP maior; projétil acerta o jogador e é bloqueado por parede;
  projétil de inimigo morto não fere ninguém.
- Captura: sala com elite + atirador.

---

## 0.37 — Progressão jogável: atributos, inventário e equipamento — CONCLUÍDO

**Por quê:** `attribute_points` acumula sem tela, o loot vai para um contador e `ItemData` não é
usado. É o maior buraco entre "tem números" e "tem build".

**Entregáveis**
- Overlay de pausa/ficha (Tab) com distribuição de pontos, derivados visíveis (vida, dano,
  defesa) e confirmação.
- `ItemData` para valer: loot gera Resources (ou dicionários normalizados), equipar/desequipar em
  4 slots (arma, armadura, amuleto, anel), comparação com o equipado.
- Derivados recalculados em um único ponto (`GameState.recalculate_derived()`), consumindo
  `strength/agility/defense/vitality` + itens.
- Inventário com limite e descarte; save/load preservando equipamento e pontos.

**Aceite**
- Teste: gastar ponto em vitalidade aumenta a vida máxima do jogador; equipar arma aumenta dano;
  save → load mantém equipamento e atributos; item equipado não aparece duplicado no inventário.
- Captura: tela de atributos e inventário.

---

## 0.38 — Masmorra com propósito: chaves, altares e segredos — CONCLUÍDO

**Por quê:** hoje toda porta abre por combate e o andar não tem decisões de rota.

**Entregáveis**
- Porta trancada por chave (chave garantida em sala alcançável; nunca atrás da própria porta).
- Altares com buff temporário por andar (dano, defesa, velocidade) e custo/risco.
- Salas secretas fora do caminho principal, reveladas por parede quebrável, com baú raro.
- Garantia de conectividade no gerador: teste de alcançabilidade com chave considerada.

**Aceite**
- Teste: semente fixa gera chave alcançável; porta não abre sem chave e abre com ela; sala secreta
  fora do caminho principal e alcançável após quebrar a parede; altar aplica e expira o buff. ✅
  (175 verificações; detalhes em `docs/MILESTONE_038.md`)

---

## 0.39 — Apresentação: áudio, menus e fim de andar — CONCLUÍDO

**Por quê:** não existe um único som no projeto e não há menu além da seleção de personagem.

**Entregáveis**
- Buses `Master`, `SFX`, `Music`; sons de golpe, impacto, morte, baú, porta, armadilha e chefe;
  loop ambiente por andar. Placeholders livres (Kenney/CC0) até arte sonora própria.
- Menu de pausa com continuar, opções (volume, remapeamento, gamepad) e sair; persistido no save.
- Tela de fim de andar com tempo, mortes, ouro e XP.
- Vitória/descida: após o chefe, escada para o andar seguinte com escala de dificuldade.

**Aceite**
- Teste: buses existem e recebem os streams; configurações persistem após reload; pausa congela
  física e IA e não deixa timers pendentes; descida incrementa o andar e a escala.
- Nenhum erro de stream ausente no log do `verify.sh`.
- ✅ 214 verificações, 0 falhas; capturas `screenshots/pause.png` e `screenshots/floor_summary.png`
  (`tools/capture_ui.tscn`). Detalhes em `docs/MILESTONE_039.md`.
- Remapeamento de teclas entregue no Marco 0.41 (`Esc → Controles`).

---

## 0.40 — Balanceamento e QA de sessão — IMPLEMENTADO (falta a sessão humana)

**Por quê:** todo o balanceamento até aqui foi validado headless; falta medir sessão real.

**Entregáveis**
- ✅ Tabela de dano/vida/velocidade/XP por arquétipo no Resource único
  `resources/balance/default_balance.tres`, com escala por andar e elites configuráveis.
- ✅ Contadores de telemetria local (`RunStats`): mortes, tempo por sala, dano tomado, ouro e XP,
  impressos como `[TELEMETRIA]` no fim do andar e exibidos no resumo.
- ✅ Checklist de sessão roteirizada em `docs/SESSAO_QA.md`.
- ⏳ Sessão manual preenchida e ajustes de números justificados pelos contadores.

**Aceite**
- Checklist de sessão cumprido e registrado; nenhuma regressão no `verify.sh`; ajustes de números
  justificados pelos contadores.
- Estado atual: 236 verificações em 0.40, 0 falhas (detalhes em `docs/MILESTONE_040.md`).

---

## Marco 0.4 (parte 1) — Itens e afixos — CONCLUÍDO

**Por quê:** loot em dicionários não permitia afixos reais, comparação nem limite de inventário.

**Entregáveis**
- ✅ `ItemData` (Resource) com raridade, poder base, afixos e bônus por slot.
- ✅ `LootGenerator` determinístico por seed (chefe sempre Lendário/Mítico).
- ✅ Inventário/equipamento migrados (saves antigos convertidos), limite de 24 e falha explícita
  quando cheio.
- ✅ Comparação automática com o equipado e resumo com afixos na ficha.
- ✅ Conjuntos, filtros por slot e descarte em dois cliques (Marco 0.42).
- ✅ Crafting/desmontagem/encantamento entregues no Marco 0.43 (receitas ficam para depois).

**Aceite**
- 294 verificações em 0.4 (parte 1) e 309 em 0.42, 0 falhas; detalhes em `docs/MILESTONE_04.md` e
  `docs/MILESTONE_042.md`.

---

## Marco 0.42 — Conjuntos e gestão de inventário — CONCLUÍDO

**Por quê:** peças de conjunto e inventário não davam motivo para escolher entre builds.

**Entregáveis**
- ✅ `ItemSetData` com bônus por peças (2/4), dois conjuntos e peças no loot Raro+.
- ✅ Bônus de conjunto somado em `derived()` e seção CONJUNTOS na ficha.
- ✅ Filtros por slot e descarte com confirmação (item equipado protegido).

**Aceite**
- ✅ 309 verificações, 0 falhas; captura em `screenshots/sheet.png`.

---

## Marco 0.43 — Essência, desmontagem e encantamento — CONCLUÍDO

**Por quê:** o loot só servia para equipar; faltava converter itens ruins em recurso e melhorar
peças boas, fechando a economia local de itens.

**Entregáveis**
- ✅ Essência como moeda de craft, persistida no save e exibida na ficha.
- ✅ Desmontagem: item do inventário vira essência pela raridade (equipado é recusado).
- ✅ Encantamento: gasta essência para rerolar os afixos mantendo raridade/poder.
- ✅ Testes de desmontagem/encantamento por raridade, custo, persistência e recusa.

**Aceite**
- ✅ 320 verificações, 0 falhas; detalhes em `docs/MILESTONE_043.md`.

---

## Marco 0.44 — Excelência pós-60 e dificuldades — CONCLUÍDO

**Por quê:** o nível 60 era o teto e não havia razão para continuar descendo depois do chefe.

**Entregáveis**
- ✅ XP extra no nível 60 vira Excelência (10 níveis), 1 ponto por nível em dano/vida/defesa.
- ✅ Pesadelo/Tormento/Infernal liberados no nível 60, persistidos e aplicados a vida/dano de
  inimigos e chefes.
- ✅ HUD mostra “Excelência N | XP x/y” e a dificuldade ativa; ficha tem a seção EXCELÊNCIA.
- ✅ Captura `screenshots/excellence.png` (`tools/capture_excellence.tscn`).

**Aceite**
- ✅ 333 verificações, 0 falhas; detalhes em `docs/MILESTONE_044.md`.
- ⏳ Calibrar os multiplicadores na sessão manual de `docs/SESSAO_QA.md`.

---

## Marco 0.45 — Forja e encantamento dirigido — CONCLUÍDO

**Por quê:** faltava gastar a essência em algo além do reroll aleatório e criar itens do zero.

**Entregáveis**
- ✅ Forja por slot/raridade (`CRAFT_COST`), recusando Normal, essência insuficiente e inventário cheio.
- ✅ Encantamento com afixo preferido garantido no primeiro slot (`enchant_item(item, stat)`).
- ✅ Seção FORJA na ficha com seletores e botão “Forjar (custo)”.

**Aceite**
- ✅ 343 verificações, 0 falhas; detalhes em `docs/MILESTONE_045.md`.

---

## Marco 0.46 — Filtro de loot e coleta automática — CONCLUÍDO

**Por quê:** primeiro passo do 0.5 — reduzir microgestão de loot sem automatizar combate.

**Entregáveis**
- ✅ Filtro de raridade mínima na ficha, persistido no save (`loot_filter`).
- ✅ Coleta automática de drops a até 30 px respeitando o filtro; resto fica no chão.
- ✅ Testes de filtro/coleta e sem regressão no drop com inventário cheio.

**Aceite**
- ✅ 345 verificações, 0 falhas; detalhes em `docs/MILESTONE_046.md`.

---

## Marco 0.47 — Eventos de andar e tarefas diárias locais — CONCLUÍDO

**Por quê:** dar variedade por andar e um motivo diário para jogar, só com estado local.

**Entregáveis**
- ✅ Evento por andar determinístico pela seed (dano/defesa/vida/velocidade), no HUD e em `derived()`.
- ✅ Evento persistido no save e limpo ao descer.
- ✅ Três tarefas diárias com recompensa única em essência, reset por data e lista na pausa.
- ✅ `date_override` para testes sem depender do relógio do sistema.

**Aceite**
- ✅ 365 verificações, 0 falhas; detalhes em `docs/MILESTONE_047.md`.
- ⏳ Calibrar eventos e recompensas na sessão manual de `docs/SESSAO_QA.md`.

---

## Depois disso (já no roadmap longo)

- **0.5 Automação e eventos:** eventos de andar, filtros/coleta automática e tarefas diárias entregues (0.46/0.47); faltam rotinas de combate e tarefas semanais.
- **0.6 Online opcional:** backend autenticado, ranking validado, mercado atômico (só com servidor).
- **1.0 Steam:** Steamworks, conquistas, localização (i18n deixa de ser opcional), acessibilidade,
  suporte a mods.

---

## Dívida técnica para encaixar cedo (não bloqueia, mas cobra juros)

1. **SpriteFrames por inimigo:** cada inimigo monta o próprio `SpriteFrames` (~40 animações,
   centenas de `AtlasTexture`). Com 30 inimigos isso é desperdício de memória e tempo de spawn.
   Solução: cache estático por `(pasta, frame_size, alvo de altura)` compartilhado entre instâncias.
2. ~~Loot em dicionários~~: resolvido no Marco 0.4 — inventário/equipamento usam `ItemData`;
   o formato antigo só é lido na conversão de saves.
3. **HUD construída por código:** `hud.gd` cria todos os nós manualmente; ao entrar menu/pausa,
   vale mover HUD e overlays para cenas `.tscn` com tema único.
4. ~~Constantes de balanceamento espalhadas~~: resolvido no Marco 0.40 — `BalanceData`/
   `resources/balance/default_balance.tres` é a fonte única dos números de combate.
   Ainda falta calibrar os valores na sessão manual.
5. **`--check-only` continua fora do gate:** a cobertura depende do smoke test na cena real.
   Manter assim e ampliar as verificações de comportamento, não de sintaxe.
