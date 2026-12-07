# Combate, recuperação do chefe e escala da masmorra — Plano de implementação

> **Para agentes executores:** use execução inline com checkpoints por tarefa. Marque cada caixa somente após verificar o resultado.

**Objetivo:** Corrigir ataques e habilidades por classe, eliminar o softlock após morrer na sala do chefe e ampliar moderadamente o tamanho dos andares.

**Arquitetura:** Manter o fluxo atual de jogador, SkillController, DungeonWorld e DungeonGenerator; alterar apenas os pontos de causa confirmados. Cada etapa terá testes determinísticos no smoke test antes da próxima.

**Stack:** Godot 4.7.2 stable, GDScript, `tools/verify.sh`, cenas de captura em janela quando forem úteis.

**Especificação:** `docs/superpowers/specs/2026-12-07-combat-softlock-and-dungeon-scale-design.md`

## Restrições globais

- Preservar jogo offline, dados de personagem, controles, save local e geração determinística por seed.
- Não alterar atributos-base ou balanceamento sem evidência de bug.
- Não remover conteúdo procedural existente.
- Não recriar o andar nem perder estado de progresso ao renascer.
- Aumentar moderadamente tanto o número quanto as dimensões das salas e preservar alinhamento de portas/corredores.
- Validar comportamento no fluxo real; carregar um Resource não basta como prova de que a habilidade funciona.

---

## Mapa de arquivos

- `scripts/player/player.gd`: recebe ações de ataque/habilidade, escolhe skill de classe e instancia projéteis do ataque básico.
- `scripts/player/skill_controller.gd`: registro, validação, cooldown e aplicação de habilidades.
- `scripts/effects/projectile.gd`: comportamento e colisão de projéteis.
- `resources/characters/*.tres`, `resources/skills/*.tres`: configuração atual das classes e habilidades; editar somente se o diagnóstico provar erro de dados.
- `scripts/world/dungeon_world.gd`: ocupação/travas das salas, estado do chefe e renascimento após morte.
- `scripts/world/dungeon_generator.gd`: número, dimensões e espaçamento de salas, links e colocação de chefe/chave.
- `tools/smoke_test.gd`: testes de integração e regressão já usados por `tools/verify.sh`.
- `docs/SESSAO_QA.md`: resultados confirmados em teste manual e limitações que ainda dependem do usuário.

## Tarefa 1: Diagnosticar e corrigir ataques e habilidades

**Arquivos:**
- Modificar, se necessário: `scripts/player/player.gd`
- Modificar, se necessário: `scripts/player/skill_controller.gd`
- Modificar, se necessário: `scripts/effects/projectile.gd`
- Modificar Resources apenas se a inspeção confirmar ID/configuração incorreta.
- Teste: `tools/smoke_test.gd`

- [ ] **Passo 1: Escrever testes de regressão com alvo explícito**

  No teste de jogador/classe em `tools/smoke_test.gd`, configurar uma instância para cada classe com um inimigo de teste posicionado à frente e dentro do alcance. Verificar para Eldrin e Ragnor que o ataque básico cria um projétil (ou causa impacto rastreável por projétil), e para Kael/Lyra que o ataque mantém o comportamento corpo a corpo. Para as duas skills iniciais de cada classe, chamar a mesma API pública usada pela entrada do jogador e verificar dano/status/efeito esperado no alvo.

- [ ] **Passo 2: Executar o gate e confirmar falhas que reproduzem o relato**

  Rodar `tools/verify.sh` com o `GODOT_BIN` local. Confirmar que cada teste novo falha pela causa observada antes de alterar a lógica; se passar, revisar fixture, distância, direção, cooldown e grupo do alvo para evitar falso positivo.

- [ ] **Passo 3: Rastrear a configuração efetivamente aplicada**

  Conferir `selected_class.basic_attack_type`, `starting_skill_ids`, `PlayerCharacter._load_starting_skills()`, ações `skill_1`/`skill_2`, `SkillController.skill_book`, candidatos em grupo `enemies` e criação de `Projectile`. Registrar em comentários/testes qual condição impedia o efeito real.

- [ ] **Passo 4: Corrigir execução e falhas silenciosas**

  Aplicar a menor correção que faça o fluxo de entrada chegar a um efeito verificável. Não consumir cooldown quando o ID não está registrado ou quando a condição exigida para executar a habilidade não foi atendida. Quando uma skill válida não encontra alvo, emitir feedback apropriado sem fingir que causou dano; preservar cooldown somente se esse for o comportamento já definido e documentado após a inspeção.

- [ ] **Passo 5: Rodar testes focados e o gate completo**

  Repetir `tools/verify.sh`; confirmar ataques físicos existentes, projéteis das classes à distância, efeitos das skills e ausência de erros de script. Atualizar `MIN_CHECKS` no smoke se o total exigir conforme convenção do projeto.

## Tarefa 2: Eliminar o softlock de morte na sala do chefe

**Arquivos:**
- Modificar, se necessário: `scripts/world/dungeon_world.gd`
- Teste: `tools/smoke_test.gd`

- [ ] **Passo 1: Escrever reprodução determinística**

  Criar/usar uma fixture de andar com entrada e sala de chefe ligadas por percurso válido. Marcar o jogador dentro da sala do chefe com o chefe vivo e a porta de encontro fechada; chamar o fluxo de morte/renascimento e verificar a posição na entrada, a persistência do chefe e a acessibilidade pelo grafo de corredores sem adicionar uma chave.

- [ ] **Passo 2: Executar o gate e confirmar a reprodução**

  Rodar `tools/verify.sh`; confirmar que a nova asserção expõe exatamente a porta/estado que bloqueia o retorno. Não testar apenas `player.global_position`; verificar estados `locked`/`closed`, colisores e rota até a sala do chefe.

- [ ] **Passo 3: Corrigir transição de estado no renascimento**

  Manter chefe vivo e estado do andar. Ao renascer, liberar a trava de encontro necessária para sair/entrar novamente sem chave adicional; manter a regra normal de trancar uma sala quando o jogador entrar nela com inimigos vivos, caso essa seja a causa confirmada. Preservar portas de chave já abertas e não duplicar chaves.

- [ ] **Passo 4: Verificar casos vizinhos**

  Testar morte numa sala comum, morte na sala do chefe antes da vitória, vitória do chefe seguida de morte e uso prévio da única chave. Confirmar que o renascimento continua na entrada, que portas normais abrem quando esperado e que chefe/baú/escadas mantêm seus estados corretos.

- [ ] **Passo 5: Rodar gate e atualizar QA**

  Rodar `tools/verify.sh`; acrescentar em `docs/SESSAO_QA.md` a causa encontrada, a correção e os resultados automáticos, separando o que ainda depende de sessão manual.

## Tarefa 3: Ampliar salas e percurso da masmorra

**Arquivos:**
- Modificar: `scripts/world/dungeon_generator.gd`
- Modificar apenas se necessário para encaixe: `scripts/world/dungeon_world.gd`, `scripts/world/floor_painter.gd`, `scripts/world/prop_placement.gd`
- Teste: `tools/smoke_test.gd`

- [ ] **Passo 1: Adicionar asserções de geração para múltiplas seeds**

  No teste de `DungeonGenerator`, gerar andares com seeds fixas variadas e verificar o intervalo novo de salas comuns, presença de entrada e chefe, conectividade do grafo e uma porta-chave alcançável antes do bloqueio e que separa o caminho para o chefe.

- [ ] **Passo 2: Executar o gate e validar invariantes atuais**

  Rodar `tools/verify.sh` antes de alterar constantes. Se a verificação atual não medir dimensões/corredores, adicionar asserções para portas coincidirem com endpoints do corredor, largura suficiente e retângulos de salas não se sobreporem indevidamente.

- [ ] **Passo 3: Aumentar moderadamente a escala**

  Ajustar `MIN_ROOMS`/`MAX_ROOMS`, faixa de largura/altura e `GRID_STEP` em conjunto. Usar limites arredondados compatíveis com os incrementos de 20 unidades existentes; manter `GRID_STEP` maior que a maior sala mais a folga necessária para corredor. Não mudar `SECRET_ROOM_SIZE` sem necessidade geométrica comprovada.

- [ ] **Passo 4: Rodar geração em seeds fixas**

  Executar os testes em várias seeds, confirmando conectividade, alinhamento de portas, corredor sem sobreposição indevida, posição de props dentro de salas e boss/key door presentes. Corrigir colocação que dependa implicitamente de dimensões antigas.

- [ ] **Passo 5: Capturar visualmente uma partida**

  Com janela, executar a captura de gameplay disponível no projeto e conferir enquadramento/câmera, visibilidade do personagem, salas e minimapa no mapa ampliado. Capturas usam save de teste próprio.

- [ ] **Passo 6: Rodar gate final, exportar e documentar**

  Rodar `tools/verify.sh`, depois `tools/export_build.sh`; confirmar `BUILD OK`. Registrar novos limites de geração e estado dos testes em `docs/SESSAO_QA.md` e atualizar `docs/ROADMAP.md` se o marco refletir conteúdo agora concluído.

## Cobertura da especificação

- Fluxo real de ataque e habilidade: Tarefa 1, passos 1–5.
- Falhas de skill ID/alvo e cooldown: Tarefa 1, passos 1 e 4.
- Morte na sala do chefe, retorno sem chave e persistência do chefe: Tarefa 2, passos 1–4.
- Morte em sala comum, chefe derrotado e chave já usada: Tarefa 2, passo 4.
- Mais salas e salas maiores mantendo seed/connectividade/alinhamento: Tarefa 3, passos 1–5.
- Gate, documentação e exportação: Tarefa 3, passo 6.
