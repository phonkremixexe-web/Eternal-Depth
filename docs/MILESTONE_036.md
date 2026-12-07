# Marco 0.36 — Elites e ameaça à distância

As salas deixaram de ser só corpo a corpo: um arquétipo atira com mira telegrafada e alguns
vilões nascem como elite.

![Elite e atirador](screenshots/ranged.png)

## Entregue

- `scripts/effects/projectile.gd` (`Projectile`): projétil sem corpo físico, com raycast por
  quadro contra paredes (camada 4), dano no alvo, tempo de vida e desenho com rastro.
- `DungeonEnemy`:
  - **Atirador** (`configure_ranged`): mantém distância (recua abaixo de 130 px, atira até
    340 px), mira por 0,55 s desenhando uma linha de mira e dispara; recarga de 2,2 s;
    não causa dano de contato.
  - **Elite** (`make_elite`): 2× vida, 1,4× dano, 1,5× XP, aura dourada nos pés, barra dourada
    e rótulo “ELITE” sobre o sprite.
- `dungeon_world.gd`: quatro arquétipos (Rastejante, Saqueador, Cultista, Atirador), roster
  embaralhado por sala (não repete o mesmo em sequência) e 16% de chance de elite por inimigo.
  O atirador usa a folha do Survivor (a única com rifle).

## Validação

`tools/verify.sh`: **104 verificações, 0 falhas**. Novas cobrem:
- elite nasce marcado, com 2× vida e XP maior;
- arquétipo à distância configurado e não marcado como elite;
- projétil fere o jogador e é liberado ao acertar;
- projétil para na parede (não atravessa);
- atirador dispara depois do telegraph de mira.

Captura `tools/capture_ranged.tscn` → `screenshots/ranged.png` (`elite=true elite_hp=116
tiros=1`).

## Limitações

- Projétil não é bloqueado pelo escudo do jogador (a guarda só reduz dano de contato).
- Sem som de disparo/impacto (Marco 0.39).
- Projéteis usam cor plana como placeholder de VFX.
- Balanceamento validado headless.
