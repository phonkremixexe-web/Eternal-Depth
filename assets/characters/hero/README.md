# Herói — HD Knight (frames 128x128)

Folhas do personagem principal, extraídas de `2D HD Character Knight/Spritesheets/With shadows`:

```
Idle.png            <- Idle.png
Walk.png            <- Walk.png
Attack1.png         <- Melee.png
Rolling.png         <- Rolling.png        (esquiva)
ShieldBlockMid.png  <- ShieldBlockMid.png (guarda)
Die.png             <- Die.png
TakeDamage.png      <- TakeDamage.png
```

Cada folha: 8 linhas (direções, ordem `e, se, s, sw, w, nw, n, ne`) × N colunas.
Escala e pivô vêm de `CharacterSpriteSet` (`target_height` = 58 px no `player.gd`).
Substituir por outra classe = trocar os PNGs ou apontar `sprite_folder` no Resource da classe.
