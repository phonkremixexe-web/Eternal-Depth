# NPCs

Um subdiretório por personagem/pack, com folhas no padrão do jogo: uma linha por direção e
uma coluna por frame (`Idle.png`, `Walk.png`, ...). Use `tools/inspect_sprite_pack.gd` para
descobrir altura de frame e ordem das linhas antes de criar o `CharacterSpriteSet`.

Configurações ficam em `resources/characters/sprite_sets/`. NPC é decorativo: sem colisão,
animação ociosa e `interact()` reservado para o futuro sistema de diálogo.
