# Eternal Depths — plano de continuidade

> **Para quem executar:** siga as etapas na ordem e marque cada caixa apenas depois de verificar o resultado. Não introduza sistemas online nem importe assets pagos sem decisão explícita do usuário.

## Plano ativo de retomada — estado após correção do Ferreiro

Este bloco é a fonte de execução a partir de agora. As etapas detalhadas abaixo registram o plano anterior e evidências já coletadas; quando houver conflito, prevalecem o estado e a ordem desta seção, além da documentação oficial de cada marco.

**Ponto de retomada:** o bug que espalhava a spritesheet foi corrigido: o Ferreiro usa `DungeonNpc.setup()` e `DirectionalSprite`, com cobertura de teste para o frame 128×128. O novo diagnóstico também encontrou e corrigiu a seleção automática de regiões de atlas como piso. O exterior cinza que permanece é espaço fora das salas no enquadramento; sua aparência pode ser melhorada em uma etapa de arte separada. `tools/verify.sh` passou com 581 verificações, zero falhas e piso 580, e o build Windows foi reexportado. O usuário confirmou que o build abre e a partida funciona; a sessão completa de QA ainda está pendente.

**Leitura da documentação:** `docs/ROADMAP.md` marca 0.50, 0.53 e 0.54 como concluídos; `docs/MILESTONE_055.md` documenta calibração automática parcial, mas diz que falta QA humano. `docs/PLANO_CONTINUACAO.md`, `README.md` e `docs/PROMPT_MESTRE.md` estão desatualizados em relação a esses marcos. `docs/PLANO_ASSETS.md` mantém 4b dependente de tileset validado. O manifesto é a autoridade para o que está realmente integrado; arquivos existentes em pastas não contam como integrados sem licença/status/paths coerentes.

### Ordem de execução e critérios de aceite

#### 0. Retomar e reproduzir o estado atual
- [x] Abrir `Eternal Depths - Teste`; usuário confirmou partida ativa, sala 2 e ausência da spritesheet espalhada (captura: seed `589504`, Kael).
- [x] Registrar a checagem manual rápida e os limites da evidência em `docs/SESSAO_QA.md`. Ainda não confirma vitória, descida ou save/load.
- [x] Reproduzir o padrão visual com `--seed=12345` e `--seed=54321`; salvar `screenshots/gameplay_seed_12345.png` e `screenshots/gameplay_seed_54321.png`. Diagnóstico: o `FloorPainter` escolhia qualquer PNG na pasta de tileset e atribuía regiões do atlas por módulo, espalhando paredes/tiles aleatórios; o cinza restante é o espaço exterior da masmorra que aparece no enquadramento da câmera.
- [x] Desativar a seleção automática de atlas sem configuração, preservar o desenho procedural como fallback, acrescentar cobertura no smoke test e reexportar após o gate.

**Aceite parcial:** build atualizado abriu e iniciou partida conforme confirmação do usuário; diagnóstico e correção visual automatizada passaram. A checagem manual curta foi registrada. O exterior cinza foi classificado como fundo fora do piso, não alterado nesta correção.

#### 1. Fechar QA humano do 0.49 e validar calibração 0.55
- [ ] Usar o roteiro `docs/SESSAO_QA.md` com seed fixa `12345`, save de teste e uma sessão completa por classe; registrar as notas 1–5, bugs e limitações.
- [x] Revisar as mudanças registradas em `docs/MILESTONE_055.md`; corrigir a descrição desatualizada de multiplicador/cooldown em `docs/SESSAO_QA.md`.
- [x] Rodar as quatro classes por 60 s em duas seeds adicionais (`54321`, `98765`) e registrar métricas em `docs/SESSAO_QA.md`; são dados de bot, não validação humana.
- [x] Comparar Lyra e Ragnor separadamente. As duas seeds mostram grande variação por seed; não alterar balanceamento com esta amostra curta.
- [x] Corrigir falha de identidade relatada pelo usuário: perfis de dano mais distintos, ataque rápido corpo a corpo da Lyra, ataque de maior alcance do Kael, projéteis básicos de Eldrin/Ragnor e projéteis com status no impacto para Arcane Bolt/Tiro Certeiro; mostrar ataques e skills no seletor/HUD.
- [x] Validar configuração real dos quatro jogadores e seus valores no smoke test; gate passou com 596 verificações, 0 falhas, piso 580. Reexportar o build Windows.
- [ ] Confirmar no build atualizado, por teste manual, os projéteis de Eldrin/Ragnor, o ritmo da Lyra, o alcance do Kael e o comportamento das habilidades 1/2; ajustar valores apenas após feedback.
- [ ] Completar ou corrigir o checklist em `docs/SESSAO_QA.md`, criar/atualizar o milestone de QA e marcar o 0.49/0.40 no roadmap somente quando o aceite humano estiver cumprido.
- [ ] Rodar `tools/verify.sh` e as capturas afetadas após qualquer ajuste.

**Aceite:** as quatro classes foram avaliadas manualmente; bugs e sensações estão registrados; qualquer alteração de balanceamento tem justificativa e comparação; gate verde.

#### 2. Reconciliar documentação antes de novo conteúdo
- [ ] Atualizar `README.md`, `docs/PLANO_CONTINUACAO.md` e `docs/PROMPT_MESTRE.md` para refletir o código atual até 0.55, os pendentes reais e a ausência de validação manual quando aplicável.
- [ ] Conferir `docs/ROADMAP.md` contra `docs/MILESTONE_049.md`–`docs/MILESTONE_055.md`; preservar milestones como histórico e não marcar sessão manual como concluída por causa de telemetria automática.
- [ ] Corrigir as referências antigas de versão/checks/limitações, incluindo alegações antigas de ausência de tarefas semanais, receitas, segundo chefe ou identidade de classe.
- [ ] Registrar como pendente, sem prometer data, áudio real/transição e conteúdo de cenário que ainda dependam de pack externo.

**Aceite:** README, roadmap, plano de continuação e prompt mestre concordam sobre marcos concluídos, parcialidade do 0.49/0.51/0.52, comandos e limitações.

#### 3. Próxima construção visual: diagnóstico e melhoria do cenário
- [ ] Auditar `data/assets_manifest.json`, `docs/ASSETS_REPORT.md`, `docs/PLANO_ASSETS.md` e os arquivos presentes em `assets/tilesets/dungeon/` e `assets/props/`; verificar licença, escala, perspectiva, dimensões e se o conteúdo está incluído no build.
- [ ] Resolver primeiro a causa das áreas cinzas. Se forem apenas o exterior da masmorra sem preenchimento, propor uma solução visual que preserve geração por seed, minimapa e colisão; não trocar `_draw` por TileMap sem validar o atlas real.
- [ ] Se o tileset existente for autorizado e compatível, integrar um pequeno recorte vertical: piso/parede, fallback atual intacto, teste determinístico e capturas `capture_screenshot`/`capture_secrets`. Caso contrário, manter 4b bloqueada e pedir ao usuário o asset/licença necessário antes de importar.
- [ ] Validar props apenas como etapa independente depois da licença e do espaço de colocação; não adicionar NPCs/lojas como consequência automática do tileset.
- [ ] Atualizar manifest e créditos junto com cada asset realmente integrado; executar gate, capturas e snapshot rotulado conforme `docs/PLANO_ASSETS.md`.

**Aceite:** exterior e salas têm leitura visual intencional, nenhuma área cinza inexplicada; o layout reproduz a mesma seed, portas/segredos/minimapa/colisão permanecem corretos; fallback sem assets continua funcionando; gate verde.

#### 4. Fechar 0.51 apenas com os assets disponíveis
- [ ] Confirmar no manifest quais packs estão `imported` e quais `planned`; não baixar nem comprar packs, nem usar espelhos, sem autorização e origem/licença verificadas.
- [ ] Auditar os VFX já disponíveis e terminar apenas os `.tres` que possam ser montados com arquivos presentes, mantendo o arco e demais desenhos procedurais como fallback.
- [ ] Deixar áudio real Skulitom e shader/transição Binbun como bloqueios explícitos se os arquivos não estiverem disponíveis; preservar áudio sintetizado e transição atual.
- [ ] Validar combate, mira, esquiva, chefe e transição com capturas, créditos/manifest e gate.

**Aceite:** tudo que for marcado integrado carrega do disco e tem licença/path corretos; fallback continua testado; o marco permanece parcial se áudio/transição ainda dependerem de download.

#### 5. Escolher o próximo marco com evidência
- [ ] Após QA e correções visuais, ordenar os três maiores problemas restantes por impacto no jogador.
- [ ] Escolher um único foco de conteúdo/polimento e escrever critérios observáveis antes de implementar.
- [ ] Manter online, ranking, mercado, Steamworks e mods fora do escopo até haver decisão explícita de escopo e infraestrutura.
- [ ] Exportar build limpo e testar inicialização, novo jogo, save/load e fluxo de andar no executável, não só no editor.

**Aceite:** existe uma decisão documentada para o próximo marco, com evidências, limites e critérios de aceite; build Windows testado.

**Primeira ação ao retomar:** continuar as sessões manuais restantes do 0.49 para Lyra, Eldrin e Ragnor; a checagem curta de Kael está registrada, mas não substitui seu roteiro completo. Não iniciar importação de assets antes da auditoria da etapa 3.

**Objetivo:** estabelecer uma base confiável de teste e evoluir Eternal Depths de protótipo com muitos sistemas para uma experiência single-player calibrada, coerente e pronta para uma decisão de lançamento.

**Abordagem:** primeiro confirmar qual versão do jogo está sendo executada e tornar o gate reproduzível; depois reconciliar a documentação e validar o jogo com telemetria e sessão humana. Só então investir em polimento visual, conteúdo e preparação de release, preservando os fallbacks e as convenções existentes.

**Tecnologia:** Godot 4.7.2 stable, GDScript tipado, renderer `gl_compatibility`, Resources `.tres`, scripts de validação em `tools/`.

**Referências:** `AGENTS.md`, `README.md`, `docs/ROADMAP.md`, `docs/PLANO_CONTINUACAO.md`, `docs/PROMPT_MESTRE.md`, `docs/SESSAO_QA.md`, `docs/MILESTONE_055.md`.

## Restrições globais

- Validar com Godot **4.7.2 stable**; não usar `--check-only` como substituto do gate do projeto.
- Usar `tools/verify.sh` como gate e manter `MIN_CHECKS` coerente com a cobertura real de `tools/smoke_test.gd`.
- Testes e capturas devem usar save próprio; nunca sobrescrever o save do jogador.
- Combate e progressão devem continuar funcionando offline e sem serviços externos.
- Não afirmar que um asset `planned` está integrado; respeitar licença, atribuição e manifesto.
- Balancear com telemetria e sessão registrada, não apenas por impressão ou uma única seed automatizada.
- Não começar backend, ranking, mercado, Steamworks ou mods sem definição explícita de escopo e infraestrutura.

---

## Mapa de arquivos e responsabilidades

- `tools/verify.sh`, `tools/smoke_test.gd`, `tools/validate_manifest_assets.gd`: gate, cobertura e validação de assets.
- `tools/telemetry_run.gd`, `tools/telemetry_run.sh`, `scripts/autoload/run_stats.gd`: medições repetíveis de corridas e resultados por andar.
- `docs/SESSAO_QA.md`, novos registros `docs/MILESTONE_*.md`: roteiro e evidências de QA humano.
- `resources/balance/default_balance.tres`, `resources/characters/*.tres`, `resources/skills/*.tres`: dados de combate e diferenças entre classes.
- `scripts/autoload/game_state.gd`, `scripts/world/dungeon_world.gd`, `scripts/player/player.gd`, `scripts/enemies/enemy.gd`: regras de progressão, mundo e combate; alterar apenas quando a validação indicar uma necessidade concreta.
- `data/assets_manifest.json`, `docs/CREDITS.md`, `docs/ASSETS_REPORT.md`: origem, licença, caminhos e créditos dos assets.
- `README.md`, `docs/ROADMAP.md`, `docs/PLANO_CONTINUACAO.md`, `docs/PROMPT_MESTRE.md`: documentação pública/interna que deve descrever um único estado real coerente.
- `export_presets.cfg`, `tools/export_build.sh`, `build/`: configuração e artefatos de export Windows.

## Etapa 1 — estabelecer a versão testável

**Entrega:** distinguir claramente o build já exportado do estado atual do código e obter um resultado atual do gate.

- [x] Localizar a instalação do Godot 4.7.2 e confirmar que o executável abre o projeto `project.godot`.
- [ ] Abrir o atalho `Eternal Depths - Teste` na Área de Trabalho e anotar se o jogo inicia, qual versão/build aparece e quaisquer erros visíveis. O atalho aponta para o executável existente em `build/`; ele não recompila o projeto.
- [x] Executar `tools/verify.sh` com `GODOT_BIN` apontando para Godot 4.7.2; guardar o log completo da execução.
- [x] Conferir `CHECKS`, `FAILURES`, `MIN_CHECKS`, validação de manifesto e créditos; não usar `smoke_rerun.log` antigo como resultado atual.
- [ ] Se o gate falhar, corrigir primeiro a causa raiz e adicionar ou ajustar uma verificação em `tools/smoke_test.gd`; elevar `MIN_CHECKS` conforme a convenção do projeto.
- [x] Gerar novamente o build Windows após o gate passar e conferir tamanho/data do `.exe` e `.pck`.
- [ ] Abrir o atalho com janela e confirmar visualmente que o build recém-exportado inicia e permite começar uma partida.

**Resultado da execução automatizada (2026-12-06, retomada):** Godot `4.7.2.stable.official.ed1daf0bf`; após bloquear o uso automático de PNGs de atlas, `tools/verify.sh` passou com `581` verificações, `0` falhas e piso `580`; validação do manifest e créditos passaram. Capturas com janela das seeds `12345` e `54321` mostram o piso procedural sem mosaico de atlas. O export terminou com `BUILD OK`; `build/eternal_depths.exe` (109.127.680 bytes) e `build/eternal_depths.pck` (5.402.432 bytes) foram atualizados. O smoke imprime o erro esperado de `res://nao_existe.png` no teste de fallback de sprite e avisos de save corrompido no teste de recuperação; conclui `SMOKE RESULT: PASS`.

**Aceite:** gate automatizado verde, manifesto/créditos válidos e build recém-exportado no caminho do atalho. A confirmação visual de início de partida continua pendente até o teste manual.

## Etapa 2 — reconciliar a documentação

**Entrega:** uma fonte de verdade compreensível sobre recursos implementados, validados, parciais e planejados.

- [ ] Inventariar funcionalidades nos scripts, Resources, cenas e testes; usar os milestones como histórico, não como prova automática de funcionamento.
- [ ] Atualizar `README.md` para o marco atual, controles, requisitos, execução, validação e limitações efetivamente observadas.
- [ ] Atualizar `docs/ROADMAP.md` e `docs/PLANO_CONTINUACAO.md`, fechando tarefas entregues e separando bloqueios de assets, QA e decisões de escopo.
- [ ] Atualizar a seção “Estado real do projeto” em `docs/PROMPT_MESTRE.md`; remover limitações já resolvidas e preservar limitações ainda presentes.
- [ ] Atualizar `docs/SESSAO_QA.md` com a revisão do build, a seed, classe, versão do motor, log atual e lacunas da sessão humana.
- [ ] Corrigir referências antigas a números de verificações, marcos e pendências sem apagar registros históricos de milestones.

**Aceite:** README, roadmap, plano de continuação e prompt mestre não se contradizem sobre estado atual; cada recurso está rotulado como implementado, validado, parcial ou planejado.

## Etapa 3 — QA de jogo e calibração

**Entrega:** dados suficientes para avaliar combate, classes, economia e progressão sem depender de uma única corrida.

- [ ] Rodar `tools/telemetry_run.sh` para as quatro classes (`kael`, `lyra`, `eldrin`, `ragnor`) com a seed `12345` e guardar as linhas `[TELEMETRIA-AUTO]`.
- [ ] Repetir as quatro classes com pelo menos mais duas seeds fixas; comparar kills, mortes, dano causado/tomado, ouro, XP, salas e DPS.
- [ ] Executar `docs/SESSAO_QA.md` em janela para cada classe, cobrindo câmera, mira, ataques, esquiva, bloqueio, stamina, inimigo à distância, chefe, ficha, pausa, segredo e descida.
- [ ] Gerar as capturas existentes de combate, personagens, ficha, mira, segredos e menus; inspecionar visualmente layout, ordem das direções, escala e regressões.
- [ ] Registrar sensações de 1–5, bugs reproduzíveis e telemetria em `docs/SESSAO_QA.md` e criar um milestone de QA com seed, classe, plataforma e versão de Godot.
- [ ] Alterar `resources/balance/default_balance.tres` ou `resources/characters/*.tres` apenas quando uma diferença consistente for sustentada por evidência; adicionar teste para regressão relevante.
- [ ] Reexecutar `tools/verify.sh` e as capturas afetadas após cada ajuste.

**Aceite:** quatro classes foram jogadas manualmente; diferenças entre classes estão documentadas; alterações de balanceamento têm justificativa e comparação antes/depois; gate e capturas afetadas passam.

## Etapa 4 — polimento de identidade e apresentação

**Entrega:** reduzir placeholders visíveis sem tornar o projeto dependente de downloads ou licenças não resolvidas.

- [ ] Auditar `data/assets_manifest.json` contra arquivos e pastas realmente usados; deixar packs não obtidos como `planned` e confirmar que caminhos importados existem.
- [ ] Rever licenças e comprovantes dos packs comerciais; não adicionar assets de licença desconhecida nem redistribuir fontes que a licença proíba.
- [ ] Priorizar identidade visual própria para Lyra, Eldrin e Ragnor usando assets autorizados e compatíveis com o pipeline de oito direções; executar `tools/inspect_sprite_pack.tscn` e `tools/capture_characters.tscn`.
- [ ] Ligar VFX já disponíveis a `FxDefinition` em `resources/fx/*.tres`, preservando o comportamento procedural se o asset estiver ausente.
- [ ] Substituir áudio sintetizado e transição placeholder somente quando os arquivos licenciados estiverem presentes; validar fallback com os arquivos removidos/desabilitados em ambiente de teste.
- [ ] Introduzir tileset e props somente após validar perspectiva, escala, colisão e licença; manter geração de salas/layout reproduzível pela seed.
- [ ] Para cada lote de assets, atualizar `data/assets_manifest.json`, regenerar `docs/CREDITS.md`, executar o gate e registrar capturas comparativas.

**Aceite:** novas artes não quebram o fallback, a ordem de sprites nem o layout determinístico; manifesto, créditos, gate e capturas estão atualizados.

## Etapa 5 — decisão de escopo e prontidão para distribuição

**Entrega:** uma decisão explícita sobre o próximo marco após estabilizar a experiência local.

- [ ] Revisar sessões e telemetria para identificar os três maiores problemas restantes de experiência; ordenar por impacto no jogador, não por facilidade de implementação.
- [ ] Escolher um único foco de conteúdo/polimento para o próximo marco e especificar critérios observáveis de aceite antes de alterar código.
- [ ] Revisar opções de acessibilidade e input: remapeamento, escala de UI, redução de movimento, legibilidade e controles suportados; testar com janela e gamepad quando disponível.
- [ ] Executar export Windows limpo com `tools/export_build.sh`; testar inicialização, novo jogo, salvar/carregar, vitória/descida e encerramento no build exportado.
- [ ] Registrar limitações conhecidas, plataforma testada, evidência do gate e instruções de execução em README/milestone.
- [ ] Tratar online, ranking, mercado, Steamworks e mods como projeto separado, iniciado somente após aprovação de escopo, backend, segurança e custos operacionais.

**Aceite:** há uma decisão documentada do próximo marco, critérios de aceite e build Windows testado; recursos online continuam explicitamente fora do escopo local até aprovação.
