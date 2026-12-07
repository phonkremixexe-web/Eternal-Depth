# Eternal Depths — correções de combate, softlock e escala

## Objetivo

Corrigir três problemas relatados após teste manual do build: Eldrin e Ragnor ainda atacam com espada em vez de projéteis, habilidades não produzem efeito perceptível e a morte durante a luta do chefe pode deixar a progressão bloqueada. Aumentar também a escala dos andares, tanto em número quanto em tamanho de salas.

## Escopo e limites

- Preservar jogo offline, dados de personagem, controles existentes, save local e geração determinística por seed.
- Não alterar valores-base das classes ou balanceamento sem evidência de bug.
- Não substituir ou remover conteúdo procedural existente.
- Corrigir o estado de portas/ocupação e o acesso ao chefe após morte sem recriar o andar nem perder o estado de progresso.
- Investigar a cadeia completa de entrada de ataque/habilidade até o efeito no inimigo; não considerar “recurso carregado” como prova de funcionamento.
- Aumentar moderadamente número e dimensões das salas; revisar espaçamento, alinhamento de corredores, portas, limites de câmera e posicionamento de props/encontros.

## Fluxos propostos

### Ataques e habilidades

Rastrear seleção de classe, `basic_attack_type`, alvo/linha de visão, criação de `Projectile`, ações `skill_1`/`skill_2`, IDs carregados, cooldown e resolução por `SkillController`. Tornar falhas relevantes observáveis (sem alvo, ID ausente ou projétil que não nasce), sem consumir cooldown quando a habilidade não é efetivamente executada. Garantir que entradas de teste tenham alvos válidos na faixa e direção previstas.

### Morte e acesso ao chefe

Reproduzir morte dentro da sala do chefe com chefe vivo e porta trancada. Ao renascer na entrada, manter chefe, chave/porta principal, loot e estado do andar; limpar o bloqueio de encontro que não deve sobreviver à transição por morte e garantir que o percurso até o chefe continue acessível sem chave adicional. Evitar reabrir portas de chave já consumidas de forma inconsistente.

### Tamanho do andar

Aumentar o intervalo de salas comuns acima do atual 7–9 e ampliar dimensões de sala. Atualizar o espaçamento da grade junto das dimensões para preservar corredor reto e portas alinhadas. Confirmar conectividade, existência de entrada/chefe/porta-chave, posicionamento de objetos e determinismo para seeds fixas.

## Verificação e aceite

- Teste determinístico confirma que Eldrin e Ragnor criam projéteis no ataque básico e que cada habilidade inicial de cada classe causa seu efeito esperado em inimigos dentro das condições válidas.
- Teste confirma que falta de alvo ou skill ID inválido não consome cooldown nem falha silenciosamente.
- Teste reproduz morte com chefe vivo dentro da sala, verifica renascimento na entrada e caminho reaberto até o chefe sem chave adicional; o chefe segue vivo e derrotável.
- Testes de geração cobrem múltiplas seeds, faixa esperada de tamanho, conectividade, alinhamento e ausência de sobreposição indevida.
- `tools/verify.sh` passa com o piso de verificações atualizado.
- Capturas/manchetes visuais, se necessárias, não substituem a sessão manual de combate no build.

## Sequência

1. Diagnosticar e corrigir combate/habilidades com cobertura automatizada.
2. Corrigir e testar o fluxo de morte/portas do chefe.
3. Expandir a geração e acrescentar testes de invariantes geométricas.
4. Rodar o gate completo, reexportar o build e registrar limitações de QA manual.
