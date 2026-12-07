extends RefCounted
class_name FloorPainter

## Pinta o piso das salas e corredores em um TileMapLayer em tempo de execução.
## Sem atlas configurado para uso como piso, não cria layer — o desenho procedural
## da masmorra continua como fallback. Não interpreta uma spritesheet de tiles inteira
## como uma coleção homogênea de pisos: isso espalha paredes e tiles aleatórios pelo mapa.

const TILESET_ROOT := "res://assets/tilesets/dungeon"
const HD_FLOOR := "res://assets/tilesets/dungeon/caju_hd/piso_pedra_hd.png"
const HD_NORMAL := "res://assets/tilesets/dungeon/caju_hd/piso_pedra_hd_normal.png"
const PIXEL_FALLBACK := "res://assets/tilesets/dungeon/caju_stone/caju_floor_atlas.png"
const CELL_SIZE := 512
const SCALE := 0.390625
const USE_HD_FLOOR := true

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
	var diffuse := load(atlas_path) as Texture2D
	if diffuse == null:
		return null
	var normal := load(HD_NORMAL) as Texture2D if atlas_path == HD_FLOOR else null
	var texture: Texture2D = diffuse
	if normal != null:
		var canvas_texture := CanvasTexture.new()
		canvas_texture.diffuse_texture = diffuse
		canvas_texture.normal_texture = normal
		texture = canvas_texture

	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(CELL_SIZE, CELL_SIZE)
	var atlas_source := TileSetAtlasSource.new()
	atlas_source.texture = texture
	atlas_source.texture_region_size = Vector2i(CELL_SIZE, CELL_SIZE)
	var columns := maxi(diffuse.get_width() / CELL_SIZE, 1)
	var rows := maxi(diffuse.get_height() / CELL_SIZE, 1)
	for y in range(rows):
		for x in range(columns):
			atlas_source.create_tile(Vector2i(x, y))
	tile_set.add_source(atlas_source, 0)

	var layer := TileMapLayer.new()
	layer.name = "FloorLayer"
	layer.tile_set = tile_set
	layer.scale = Vector2(SCALE, SCALE)
	layer.modulate = Color(0.86, 0.86, 0.86, 1.0)
	layer.z_index = -10
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	host.add_child(layer)

	# Preenche salas e corredores com tile determinístico por posição (sem RNG).
	for room in rooms:
		var tile_rect := _world_rect_to_tile_rect(room.get("rect", Rect2()))
		for x in range(tile_rect.position.x, tile_rect.end.x):
			for y in range(tile_rect.position.y, tile_rect.end.y):
				layer.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, columns), posmod(y, rows)))
	for corridor in corridors:
		var tile_rect := _world_rect_to_tile_rect(corridor.get("rect", Rect2()))
		for x in range(tile_rect.position.x, tile_rect.end.x):
			for y in range(tile_rect.position.y, tile_rect.end.y):
				layer.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, columns), posmod(y, rows)))

	return layer

## Retorna true se há atlas disponível (para testes e fallback).
static func has_atlas() -> bool:
	return not _find_atlas().is_empty()

## Atlas de piso curado (pacote caju_stone): todos os tiles do atlas são piso.
static func _find_atlas() -> String:
	# A pasta pode conter spritesheets completas, templates e assets ainda planned.
	# Por isso o atlas NÃO é descoberto por varredura: só entra o arquivo explícito
	# abaixo, cujo conteúdo inteiro é piso de pedra (sem paredes nem objetos).
	# Sem ele, mantém-se o fallback _draw.
	if USE_HD_FLOOR and FileAccess.file_exists(HD_FLOOR):
		return HD_FLOOR
	if FileAccess.file_exists(PIXEL_FALLBACK):
		return PIXEL_FALLBACK
	return ""

## Converte um rect do mundo (px) para um rect de células de tile na escala ativa.
static func _world_rect_to_tile_rect(rect: Rect2) -> Rect2i:
	var cell_world := CELL_SIZE * SCALE
	var top_left := (rect.position / cell_world).floor()
	var bottom_right := (rect.end / cell_world).ceil()
	return Rect2i(Vector2i(top_left), Vector2i(bottom_right - top_left))
