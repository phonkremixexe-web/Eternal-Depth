# Ícones de UI

`scripts/data/icon_library.gd` procura PNGs 16×16 nestes nomes. Sem o arquivo, o
ícone é omitido e a ficha continua funcionando.

## Habilidades — `skills/<id>.png`

Ids usados em `GameState.SKILL_TREE`: `escudo`, `bota`, `coracao`, `espada`,
`veneno`, `arco`, `armadilha`, `fogo`.

## Itens — `items/<id>.png`

Fallback por slot: `weapon_sword`, `armor`, `amulet`, `ring`.
Palavras-chave do nome: `weapon_sword`, `weapon_axe`, `weapon_dagger`,
`weapon_bow`, `weapon_staff`, `armor`, `amulet`, `ring`, `potion`, `key`, `book`.

Ao importar jfranci/Glionox, renomeie o subconjunto usado para estes ids (16 px,
fundo transparente) e registre o pack em `data/assets_manifest.json`.
