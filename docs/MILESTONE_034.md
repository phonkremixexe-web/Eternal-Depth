# Marco 0.34 — Combate legível com a arte nova

Com os sprites reais no jogo, o combate passou a ter tempo, direção e feedback — antes o
dano era aplicado no mesmo quadro do input, inimigos comuns feriam por simples contato e não
havia números de dano.

![Combate](screenshots/combat.png)

## Herói

- `try_attack()` só agenda o golpe: o dano sai em `attack_windup` (0,12 s), alinhado ao
  quadro de impacto do `Melee` — o arco do golpe é desenhado durante toda a janela.
- O acerto só vale para o inimigo **mais próximo à frente** (`dot > -0,15`), com linha de visão
  e dentro de `attack_range` (78 px). Golpear de costas não fere ninguém.
- Atacar é bloqueado enquanto morto; o golpe pendente é cancelado no renascimento.
- `hurt` toca por direção, o sprite pisca em vermelho e a vida perdida aparece como número
  flutuante.

## Vilões

- Vilão comum agora **arma o golpe** (`CHASER_WINDUP = 0,34 s`) com um arco telegrafado na
  direção do jogador; o dano acontece no fim do telegraph e só se o alvo continuar ao alcance
  (`CHASER_REACH = 40 px`) e com linha de visão. Dá para esquivar andando.
- Ataque do vilão toca a animação `attack` e entra em recarga de 1,35 s.
- Dano recebido aparece como número flutuante sobre o sprite e o flash usa `modulate`.
- Chefe mantém o comportamento anterior (contato + investida/Nova Abissal telegrafadas).

## Efeito novo

- `scripts/effects/floating_text.gd` (`FloatingText`): número desenhado por código, sobe,
  desacelera e desaparece; entra no grupo `hit_feedback`. Sem fonte importada, sem cena extra.

## Ferramentas e validação

- `tools/capture_combat.tscn` → `screenshots/combat.png`: monta um golpe do herói e um golpe
  telegrafado de vilão e salva a captura (mostra arco, número de dano e telegraph).
- `tools/smoke_test.gd`: **81 verificações**. Novas:
  - dano não sai no input, sai depois do `attack_windup`;
  - ataque acerta o inimigo à frente e **não** acerta o de trás;
  - o impacto cria um nó de `hit_feedback`;
  - vilão comum arma o telegraph e só fere depois dele.

## Limitações

- Sem animação de esquiva/bloqueio: a defesa contra os golpes é posicional (andar para fora do
  alcance durante o telegraph).
- Inimigos comuns ainda não têm variantes de ataque além do golpe único telegrafado.
- O arco desenhado por código é um indicador de alcance, não substitui um VFX definitivo.
