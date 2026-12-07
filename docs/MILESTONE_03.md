# Marco 0.3 — Masmorra procedural inicial

## Entregue
- Sequência determinística por seed de sete salas, conectadas por corredores.
- Tipos de sala: entrada, combate e santuário do chefe.
- Três arquétipos de inimigos comuns: Rastejante, Saqueador e Cultista.
- Baús interativos e armadilhas de dano por proximidade.
- Guardião Abissal com três faixas de fase por percentual de vida.
- Recompensa de chefe, drops e minimapa textual.
- HUD atualizado com teclas de habilidades e interação.

## Limitações
- O layout é uma sequência linear predefinida com jitter, não um grafo procedural ramificado.
- Armadilhas ainda não exibem telegraph nem oferecem desarme.
- O chefe ainda não possui ataques especiais ou padrões de fase.
- O minimapa é textual.
- Baús entregam ouro; ainda não possuem tabela de itens própria.

## Validação
Os arquivos foram escritos e empacotados. A execução no editor Godot não foi realizada neste ambiente; abrir o projeto em Godot 4.3+ e validar parsing/cenas permanece como tarefa.
