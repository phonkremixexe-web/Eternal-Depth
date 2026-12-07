# VFX de terceiros

Um subdiretório por pack, nomeado pelo `id` do `data/assets_manifest.json`
(ex.: `dotplays_pixel_burst/`). O pack só entra no build depois de registrado no manifest.

- Spritesheets soltos podem ser convertidos em `SpriteFrames` em `resources/fx/*.tres`.
- Filtro nearest para pixel art; nada de shader 3D.
- Nenhum VFX pode esconder o telegraph do inimigo nem o arco do golpe.
- Não redistribua os arquivos-fonte do pack fora do build do jogo.
