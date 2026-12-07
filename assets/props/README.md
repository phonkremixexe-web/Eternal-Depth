# Props e cenário

Um subdiretório por pack (id do manifest). Props são decorativos: não alteram colisão nem
gameplay. A colocação é determinística pela seed (`scripts/world/prop_placement.gd`).

- Tilesets de piso/parede ficam em `assets/tilesets/dungeon/`.
- Props não podem cobrir portas, altares, escadas ou o centro da sala.
