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
const HERO_PROPS := {
	"altar_caveira.png": {"width": 190.0, "rooms": ["boss", "treasure"]},
	"bau_tesouro.png": {"width": 105.0, "rooms": ["boss_reward", "treasure"]},
	"estatua_guardiao.png": {"height": 138.0, "rooms": ["start", "boss", "treasure"]},
	"grupo_barril.png": {"width": 115.0, "rooms": ["combat"]},
	"pilar_caveiras.png": {"height": 118.0, "rooms": ["combat", "boss"]},
}
const HERO_PROP_ROOT := "res://assets/props/caju_hd"

## PNGs de props, recursivo (vazio quando nenhum pack foi importado).
static func list_prop_textures() -> Array[String]:
	var textures: Array[String] = []
	AssetScan.collect_pngs(PROP_ROOT, textures)
	textures.sort()
	var pixel_textures: Array[String] = []
	for path in textures:
		if not path.begins_with(HERO_PROP_ROOT):
			pixel_textures.append(path)
	return pixel_textures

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

## Props grandes HD ficam separados da miudeza pixel e não mudam a lógica de baús/altares.
static func populate_hero_props(host: Node2D, rooms: Array[Dictionary],
		chests: Array[Dictionary], altars: Array[Dictionary], seed_value: int) -> int:
	if host == null or not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(HERO_PROP_ROOT)):
		return 0
	host.y_sort_enabled = true
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 1907
	var placed := 0
	for room in rooms:
		var room_type := str(room.get("type", ""))
		var rect: Rect2 = room.get("rect", Rect2())
		var center: Vector2 = room.get("center", rect.get_center())
		var room_id := int(room.get("id", -1))
		match room_type:
			"combat":
				var filename := "grupo_barril.png" if rng.randf() < 0.72 else "pilar_caveiras.png"
				placed += _place_hero_prop(host, filename, _safe_floor_spot(rect, center, rng), room_id, rng)
			"start":
				var y := rect.position.y + 86.0
				placed += _place_hero_prop(host, "estatua_guardiao.png", center + Vector2(-150, y - center.y), room_id, rng)
				placed += _place_hero_prop(host, "estatua_guardiao.png", center + Vector2(150, y - center.y), room_id, rng, true)
			"treasure":
				placed += _place_special_chest(host, chests, room_id, rng)
				placed += _place_hero_prop(host, "estatua_guardiao.png", center + Vector2(-175, rect.position.y + 95.0 - center.y), room_id, rng)
				placed += _place_hero_prop(host, "estatua_guardiao.png", center + Vector2(175, rect.position.y + 95.0 - center.y), room_id, rng, true)
				placed += _place_room_altar(host, altars, room_id, center, rect, rng)
			"boss":
				placed += _place_special_chest(host, chests, room_id, rng)
				placed += _place_room_altar(host, altars, room_id, center, rect, rng)
				placed += _place_hero_prop(host, "estatua_guardiao.png", center + Vector2(-190, rect.position.y + 100.0 - center.y), room_id, rng)
				placed += _place_hero_prop(host, "estatua_guardiao.png", center + Vector2(190, rect.position.y + 100.0 - center.y), room_id, rng, true)
				placed += _place_hero_prop(host, "pilar_caveiras.png", center + Vector2(-245, 80), room_id, rng)
	return placed

static func _safe_floor_spot(rect: Rect2, center: Vector2, rng: RandomNumberGenerator) -> Vector2:
	return Vector2(
		rng.randf_range(rect.position.x + 90.0, rect.end.x - 90.0),
		rng.randf_range(center.y + 45.0, rect.end.y - 90.0)
	)

static func _place_special_chest(host: Node2D, chests: Array[Dictionary], room_id: int,
		rng: RandomNumberGenerator) -> int:
	for chest in chests:
		if int(chest.get("room", -1)) == room_id:
			return _place_hero_prop(host, "bau_tesouro.png", chest.get("position", Vector2.ZERO), room_id, rng)
	return 0

static func _place_room_altar(host: Node2D, altars: Array[Dictionary], room_id: int,
		center: Vector2, rect: Rect2, rng: RandomNumberGenerator) -> int:
	for altar in altars:
		if int(altar.get("room", -1)) == room_id:
			return _place_hero_prop(host, "altar_caveira.png", altar.get("position", center), room_id, rng)
	# Reserve uma peça visual no chefe mesmo quando o altar interativo não foi sorteado.
	if room_id >= 0:
		return _place_hero_prop(host, "altar_caveira.png", Vector2(center.x, rect.position.y + 125.0), room_id, rng)
	return 0

static func _place_hero_prop(host: Node2D, filename: String, base: Vector2, room_id: int,
		rng: RandomNumberGenerator, flip: bool = false) -> int:
	var texture := load(HERO_PROP_ROOT.path_join(filename)) as Texture2D
	var spec: Dictionary = HERO_PROPS.get(filename, {})
	if texture == null or spec.is_empty():
		return 0
	var scale_factor := float(spec.get("width", texture.get_width())) / float(texture.get_width())
	if spec.has("height"):
		scale_factor = float(spec["height"]) / float(texture.get_height())
	var sprite := Sprite2D.new()
	sprite.name = filename.get_basename()
	sprite.texture = texture
	sprite.position = base
	sprite.centered = true
	sprite.offset = Vector2(0.0, -texture.get_height() * scale_factor * 0.5)
	sprite.scale = Vector2.ONE * scale_factor
	sprite.flip_h = flip and rng.randf() < 0.5
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.modulate = Color(1.05, 0.98, 0.90) if filename == "estatua_guardiao.png" else Color.WHITE
	sprite.set_meta("room_index", room_id)
	# O movimento inimigo consulta este raio para desviar sem bloquear a rota por colisão rígida.
	var world_width := float(texture.get_width()) * scale_factor
	sprite.set_meta("avoidance_radius", world_width * 0.4)
	sprite.add_to_group("hero_prop_obstacles")
	host.add_child(sprite)
	_add_soft_shadow(host, base, minf(world_width * 0.58, 105.0))
	if filename == "altar_caveira.png":
		_add_altar_light(host, base + Vector2(0, -texture.get_height() * scale_factor * 0.72))
	return 1

static func _add_soft_shadow(host: Node2D, base: Vector2, width: float) -> void:
	var shadow := Polygon2D.new()
	shadow.name = "HeroPropShadow"
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(Vector2(cos(angle) * width * 0.5, sin(angle) * width * 0.16))
	shadow.polygon = points
	shadow.color = Color(0.015, 0.012, 0.01, 0.32)
	shadow.position = base + Vector2(0, -2)
	shadow.z_index = -1
	host.add_child(shadow)

static func _add_altar_light(host: Node2D, position: Vector2) -> void:
	var light := PointLight2D.new()
	light.name = "AltarCandleLight"
	light.position = position
	light.color = Color(1.0, 0.58, 0.24)
	light.energy = 0.48
	light.texture_scale = 0.62
	light.texture = _radial_light_texture()
	host.add_child(light)

static func _radial_light_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 0.72))
	gradient.add_point(0.35, Color(1, 1, 1, 0.34))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 256
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1, 0.5)
	return texture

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
				# Varredura determin?stica de reserva para salas pequenas e ?reas v?lidas estreitas.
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
