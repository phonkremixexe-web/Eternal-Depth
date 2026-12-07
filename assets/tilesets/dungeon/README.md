# Tilesets da masmorra

Um subdiretório por pack (id do manifest). O `TileSet` do jogo fica em
`resources/tilesets/dungeon.tres` e referencia os atlas daqui.

Enquanto não houver tileset importado, piso e paredes continuam desenhados em
`dungeon_world.gd::_draw`. Trocar por `TileMapLayer` é a Fase 4b de
`docs/PLANO_ASSETS.md` e não pode alterar o layout gerado nem a colisão.
