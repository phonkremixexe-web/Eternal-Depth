extends RefCounted
class_name PropPlacement

## Props decorativos determinísticos pela seed. Sem PNGs em `assets/props/`, não faz nada —
## o desenho procedural da masmorra continua igual. Props nunca alteram colisão nem gameplay.

const PROP_ROOT := "res://assets/props"
const PROP_SCALE := 2.0
const MIN_CENTER_DISTANCE := 64.0
const DOOR_CLEARANCE := 56.0
const EDGE_MARGIN := 40.0
const PLACE_ATTEMPTS := 14

## PNGs de props, recursivo (vazio quando nenhum pack foi importado).
static func list_prop_textures() -> Array[String]:
	var textures: Array[String] = []
	AssetScan.collect_pngs(PROP_ROOT, textures)
	textures.sort()
	return textures

## Uma posição é válida se fica dentro da sala, longe do centro (onde o jogador nasce e
## a ação acontece) e longe de qualquer porta.
static func is_valid_spot(spot: Vector2, room_rect: Rect2, center: Vector2,
		doors: Array[Dictionary]) -> bool:
	var inner := room_rect.grow(-EDGE_MARGIN)
	if not inner.has_point(spot):
		return false
	if spot.distance_to(center) < MIN_CENTER_DISTANCE:
		return false
	for door in doors:
		var rect: Rect2 = door.get("rect", Rect2())
		if rect.size != Vector2.ZERO and spot.distance_to(rect.get_center()) < DOOR_CLEARANCE:
			return false
	return true

## Instancia até 2 props por sala. Devolve quantos foram criados.
static func populate(host: Node2D, rooms: Array[Dictionary], doors: Array[Dictionary],
		seed_value: int) -> int:
	if host == null:
		return 0
	var textures := list_prop_textures()
	if textures.is_empty():
		return 0
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 515
	var placed := 0
	for room in rooms:
		var rect: Rect2 = room.get("rect", Rect2())
		var center: Vector2 = room.get("center", rect.get_center())
		var count := rng.randi_range(1, 2)
		for i in range(count):
			var spot := Vector2.ZERO
			var found := false
			for attempt in range(PLACE_ATTEMPTS):
				var candidate := Vector2(
					rng.randf_range(rect.position.x, rect.end.x),
					rng.randf_range(rect.position.y, rect.end.y)
				)
				if is_valid_spot(candidate, rect, center, doors):
					spot = candidate
					found = true
					break
			if not found:
				# Varredura determinística de reserva: sem ela, salas pequenas
				# podiam ficar sem prop só pelo sorteio (a área válida é estreita).
				var gy := rect.position.y + EDGE_MARGIN
				while not found and gy <= rect.end.y - EDGE_MARGIN:
					var gx := rect.position.x + EDGE_MARGIN
					while gx <= rect.end.x - EDGE_MARGIN:
						var candidate := Vector2(gx, gy)
						if is_valid_spot(candidate, rect, center, doors):
							spot = candidate
							found = true
							break
						gx += 16.0
					gy += 16.0
			if not found:
				continue
			var texture := load(textures[rng.randi_range(0, textures.size() - 1)]) as Texture2D
			if texture == null:
				continue
			var sprite := Sprite2D.new()
			sprite.name = "Prop_%d_%d" % [int(room.get("id", 0)), i]
			sprite.texture = texture
			sprite.position = spot
			sprite.scale = Vector2(PROP_SCALE, PROP_SCALE)
			sprite.centered = false
			# Âncora no pé: origem no centro inferior do sprite (scaled).
			sprite.offset = Vector2(-texture.get_width() * 0.5, -texture.get_height())
			sprite.z_index = -1
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			host.add_child(sprite)
			placed += 1
	return placed

## Cria um AnimatedSprite2D com o efeito fire_loop (tocha/altar) em loop.
## Devolve o nó criado, ou null se fire_loop não estiver disponível.
static func place_fire_loop(host: Node2D, position: Vector2) -> AnimatedSprite2D:
	if host == null:
		return null
	if not Fx.has("fire_loop"):
		return null
	var def := Fx.definitions["fire_loop"] as FxDefinition
	if def == null or def.frames == null:
		return null
	var sprite := AnimatedSprite2D.new()
	sprite.name = "FireLoop"
	sprite.sprite_frames = def.frames
	sprite.animation = "default"
	sprite.frame = 0
	sprite.centered = true
	sprite.scale = def.frame_scale
	sprite.z_index = def.z_index
	sprite.global_position = position + def.offset
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.play("default")
	host.add_child(sprite)
	return sprite