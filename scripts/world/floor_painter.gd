extends RefCounted
class_name FloorPainter

## Pinta o piso das salas e corredores em um TileMapLayer em tempo de execução.
## Sem atlas configurado para uso como piso, não cria layer — o desenho procedural
## da masmorra continua como fallback. Não interpreta uma spritesheet de tiles inteira
## como uma coleção homogênea de pisos: isso espalha paredes e tiles aleatórios pelo mapa.

const TILESET_ROOT := "res://assets/tilesets/dungeon"
const CELL_SIZE := 16
const SCALE := 2.0

## Cria o TileMapLayer, preenche salas e corredores e o adiciona ao host.
## Devolve o layer (ou null se não houver atlas). O número de células pintadas
## está em `layer.get_used_cells().size()`.
static func paint(host: Node2D, rooms: Array[Dictionary], corridors: Array[Dictionary],
		seed_value: int) -> TileMapLayer:
	if host == null:
		return null
	var atlas_path := _find_atlas()
	if atlas_path.is_empty():
		return null
	var texture := load(atlas_path) as Texture2D
	if texture == null:
		return null

	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(CELL_SIZE, CELL_SIZE)
	var atlas_source := TileSetAtlasSource.new()
	atlas_source.texture = texture
	atlas_source.texture_region_size = Vector2i(CELL_SIZE, CELL_SIZE)
	var columns := maxi(texture.get_width() / CELL_SIZE, 1)
	var rows := maxi(texture.get_height() / CELL_SIZE, 1)
	for y in range(rows):
		for x in range(columns):
			atlas_source.create_tile(Vector2i(x, y))
	tile_set.add_source(atlas_source, 0)

	var layer := TileMapLayer.new()
	layer.name = "FloorLayer"
	layer.tile_set = tile_set
	layer.scale = Vector2(SCALE, SCALE)
	layer.z_index = -10
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	host.add_child(layer)

	# Preenche salas e corredores com tile determinístico por posição (sem RNG).
	for room in rooms:
		var tile_rect := _world_rect_to_tile_rect(room.get("rect", Rect2()))
		for x in range(tile_rect.position.x, tile_rect.end.x):
			for y in range(tile_rect.position.y, tile_rect.end.y):
				layer.set_cell(Vector2i(x, y), 0, Vector2i(x % columns, y % rows))
	for corridor in corridors:
		var tile_rect := _world_rect_to_tile_rect(corridor.get("rect", Rect2()))
		for x in range(tile_rect.position.x, tile_rect.end.x):
			for y in range(tile_rect.position.y, tile_rect.end.y):
				layer.set_cell(Vector2i(x, y), 0, Vector2i(x % columns, y % rows))

	return layer

## Retorna true se há atlas disponível (para testes e fallback).
static func has_atlas() -> bool:
	return not _find_atlas().is_empty()

## Nenhum atlas está configurado de forma segura para uso como piso.
static func _find_atlas() -> String:
	# A pasta pode conter spritesheets completas, templates e assets ainda planned.
	# Até haver um TileSet com seleção explícita de regiões/tipos de tile, qualquer
	# PNG encontrado aqui pode pintar paredes no piso. Mantém-se o fallback _draw.
	return ""

## Converte um rect do mundo (px) para um rect de células de tile (16 px, scale 2).
static func _world_rect_to_tile_rect(rect: Rect2) -> Rect2i:
	var cell_world := CELL_SIZE * SCALE
	var top_left := (rect.position / cell_world).floor()
	var bottom_right := (rect.end / cell_world).ceil()
	return Rect2i(Vector2i(top_left), Vector2i(bottom_right - top_left))
