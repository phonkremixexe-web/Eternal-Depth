extends AnimatedSprite2D
class_name DirectionalSprite

## AnimatedSprite2D que monta SpriteFrames a partir de spritesheets 8 direções.
## Cada animação vira "<estado>_<direção>" (ex.: walk_ne, idle_s, attack_e), usando
## a ordem de linhas real da folha (config.row_directions) e os setores do jogo.

const STATES: Array[String] = ["idle", "walk", "attack", "die", "hurt", "roll", "block"]
const LOOPING_STATES: Array[String] = ["idle", "walk", "block"]
## Diagonais têm empate angular; o setor é atribuído à cardinal anterior na ordem de setores.
const STILL_CARDINALS: Array[String] = ["s", "s", "w", "w", "n", "n", "e", "e"]
const STILL_WALK_BOB_RATIO := 0.028
const STILL_WALK_MAX_LEAN := deg_to_rad(5.0)

var sprite_set: CharacterSpriteSet
var active := false
var current_state := "idle"
var current_direction := 0
var content_size := Vector2.ZERO
var _still_direction_offsets: Dictionary = {}
var _still_target_height := 0.0
## Cache de SpriteFrames por folha/fps: cada inimigo reutiliza as mesmas animações.
static var _frames_cache: Dictionary = {}

func apply(config: CharacterSpriteSet) -> bool:
	if config == null or config.folder.is_empty():
		return false
	_still_direction_offsets.clear()
	_still_target_height = 0.0
	var files := _list_images(config.folder)
	if files.is_empty():
		return false
	var animations: Dictionary = {}
	for state_name in STATES:
		var candidates := config.candidates_for(state_name)
		var path := _match_file(files, candidates, CharacterSpriteSet.prefix_for(state_name))
		if path.is_empty():
			continue
		var texture := load_texture(path)
		if texture == null:
			continue
		var frame := config.frame_size
		if frame.x <= 0 or frame.y <= 0:
			frame = infer_frame_size(texture, config.row_count())
		if frame.x <= 0 or frame.y <= 0:
			continue
		var frame_count := maxi(int(texture.get_width() / frame.x), 1)
		animations[state_name] = {
			"texture": texture,
			"size": frame,
			"frames": frame_count,
		}
	if animations.is_empty():
		return false
	sprite_set = config
	var cache_key := _frames_cache_key(config)
	if _frames_cache.has(cache_key):
		# As animações são imutáveis depois de montadas; compartilhar economiza
		# centenas de AtlasTexture por inimigo instanciado.
		sprite_frames = _frames_cache[cache_key] as SpriteFrames
	else:
		sprite_frames = _build_sprite_frames(animations, config)
		if sprite_frames != null and not sprite_frames.get_animation_names().is_empty():
			_frames_cache[cache_key] = sprite_frames
	if sprite_frames == null or sprite_frames.get_animation_names().is_empty():
		sprite_frames = null
		return false
	visible = true
	centered = true
	var first_frame: Vector2i = (animations.values()[0] as Dictionary)["size"]
	var pixel_art := config.nearest_filter or first_frame.x <= 64
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel_art else CanvasItem.TEXTURE_FILTER_LINEAR
	_apply_scale_and_pivot(animations, config)
	active = true
	play_state("idle", Vector2.DOWN)
	return true

## Carrega quatro poses isoladas como estados idle de oito setores.
## Os setores diagonais escolhem a cardinal mais próxima com desempate estável.
func apply_still_directions(paths: Dictionary, target_height: float) -> bool:
	if target_height <= 0.0:
		return false
	var textures: Dictionary = {}
	var bounds_by_cardinal: Dictionary = {}
	var max_content_height := 0
	for cardinal in ["s", "n", "e", "w"]:
		var path := str(paths.get(cardinal, ""))
		var texture := load_texture(path)
		if texture == null:
			push_warning("Pose direcional ausente: %s" % path)
			return false
		var size := Vector2i(texture.get_size())
		var content := measure_content(texture, size, 0, 0)
		if content.size.y <= 0:
			return false
		textures[cardinal] = texture
		bounds_by_cardinal[cardinal] = content
		max_content_height = maxi(max_content_height, content.size.y)

	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	_still_direction_offsets.clear()
	_still_target_height = target_height
	for sector in range(CharacterSpriteSet.SECTOR_COUNT):
		var direction := CharacterSpriteSet.sector_name(sector)
		var cardinal: String = STILL_CARDINALS[sector]
		var animation := "idle_%s" % direction
		frames.add_animation(animation)
		frames.set_animation_loop(animation, true)
		frames.set_animation_speed(animation, 1.0)
		frames.add_frame(animation, textures[cardinal] as Texture2D)
		var texture := textures[cardinal] as Texture2D
		var bounds := bounds_by_cardinal[cardinal] as Rect2i
		_still_direction_offsets[direction] = Vector2(
			0.0, -(float(bounds.end.y) - float(texture.get_height()) * 0.5)
		)

	sprite_set = null
	sprite_frames = frames
	visible = true
	centered = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	scale = Vector2.ONE * (target_height / float(max_content_height))
	active = true
	current_state = ""
	play_state("idle", Vector2.DOWN)
	return true

## Movimento visual determinístico para poses estáticas: sem alterar posição do personagem.
func apply_still_walk_motion(screen_direction: Vector2, phase: float, moving: bool) -> void:
	if _still_direction_offsets.is_empty():
		return
	if not moving:
		position = Vector2.ZERO
		rotation = 0.0
		queue_redraw()
		return
	var horizontal := clampf(screen_direction.normalized().x, -1.0, 1.0)
	var bob := absf(sin(phase)) * _still_target_height * STILL_WALK_BOB_RATIO
	position = Vector2(0.0, -bob)
	rotation = -horizontal * STILL_WALK_MAX_LEAN
	queue_redraw()

## Chave estável do cache: mesma pasta, mesmas direções e mesmos fps.
static func _frames_cache_key(config: CharacterSpriteSet) -> String:
	return "%s|%d|%s|%.1f|%.1f|%.1f|%.1f|%.1f|%.1f|%.1f" % [
		config.folder, config.row_count(), ",".join(config.row_directions),
		config.idle_fps, config.walk_fps, config.attack_fps, config.roll_fps,
		config.block_fps, config.fps, config.target_height,
	]

func _apply_scale_and_pivot(animations: Dictionary, config: CharacterSpriteSet) -> void:
	var first: Dictionary = animations.values()[0]
	var frame: Vector2i = first["size"]
	var scale_factor := maxf(config.pixel_scale, 0.01)
	var bottom_offset := 0.0
	if config.target_height > 0.0:
		var measured := measure_content(first["texture"] as Texture2D, frame, 0, 0)
		content_size = Vector2(measured.size)
		var content_height := float(measured.size.y)
		if content_height <= 0.0:
			content_height = float(frame.y)
			measured = Rect2i(Vector2i.ZERO, frame)
		scale_factor = config.target_height / content_height
		# Offsets locais são afetados pela escala do nó: anula a escala para o pé cair na origem.
		bottom_offset = -(float(measured.end.y) - frame.y * 0.5)
	scale = Vector2.ONE * scale_factor
	offset = config.offset + Vector2(0.0, bottom_offset)

func play_state(state_name: String, screen_direction: Vector2) -> void:
	if not active or sprite_frames == null:
		return
	var index := direction_sector(screen_direction)
	var direction := CharacterSpriteSet.sector_name(index)
	var animation := "%s_%s" % [state_name, direction]
	if not sprite_frames.has_animation(animation):
		animation = "idle_%s" % direction
		if not sprite_frames.has_animation(animation):
			animation = sprite_frames.get_animation_names()[0]
	var restart := state_name == "attack" and current_state != "attack"
	if animation != self.animation or restart:
		play(animation)
		if restart:
			frame = 0
	if not _still_direction_offsets.is_empty():
		offset = _still_direction_offsets.get(direction, Vector2.ZERO)
	current_state = state_name
	current_direction = index

static func direction_sector(direction: Vector2) -> int:
	if direction.length_squared() < 0.0001:
		return 0
	var angle := direction.angle()
	var index := posmod(int(round(angle / (PI / 4.0))) - 2, 8)
	return index

static func infer_frame_size(texture: Texture2D, direction_count: int) -> Vector2i:
	var height := texture.get_height()
	var rows := maxi(direction_count, 1)
	if height % rows != 0:
		return Vector2i.ZERO
	var size := height / rows
	if size <= 0 or texture.get_width() % size != 0:
		return Vector2i.ZERO
	return Vector2i(size, size)

## Caixa dos pixels opacos de um frame — usada para escala e pivô dos pés.
static func measure_content(texture: Texture2D, frame: Vector2i, column: int, row: int) -> Rect2i:
	if texture == null or frame.x <= 0 or frame.y <= 0:
		return Rect2i(Vector2i.ZERO, frame)
	var image := texture.get_image()
	if image == null:
		return Rect2i(Vector2i.ZERO, frame)
	var origin := Vector2i(column * frame.x, row * frame.y)
	var min_point := Vector2i(frame.x, frame.y)
	var max_point := Vector2i(-1, -1)
	for y in range(mini(frame.y, image.get_height() - origin.y)):
		for x in range(mini(frame.x, image.get_width() - origin.x)):
			if image.get_pixel(origin.x + x, origin.y + y).a < 0.25:
				continue
			min_point.x = mini(min_point.x, x)
			min_point.y = mini(min_point.y, y)
			max_point.x = maxi(max_point.x, x)
			max_point.y = maxi(max_point.y, y)
	if max_point.x < 0:
		return Rect2i(Vector2i.ZERO, frame)
	return Rect2i(min_point, max_point - min_point + Vector2i.ONE)

static func load_texture(path: String) -> Texture2D:
	if path.begins_with("res://"):
		return load(path) as Texture2D
	var absolute := path
	if path.begins_with("user://"):
		absolute = ProjectSettings.globalize_path(path)
	var image := Image.load_from_file(absolute)
	if image == null:
		return null
	return ImageTexture.create_from_image(image)

func _build_sprite_frames(animations: Dictionary, config: CharacterSpriteSet) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var directions := config.row_directions
	var row_total := config.row_count()
	for state_name in animations:
		var info: Dictionary = animations[state_name]
		var texture: Texture2D = info["texture"]
		var size: Vector2i = info["size"]
		var frame_count: int = info["frames"]
		var loops: bool = LOOPING_STATES.has(String(state_name))
		for row in range(row_total):
			var animation := "%s_%s" % [state_name, directions[row]]
			frames.add_animation(animation)
			frames.set_animation_speed(animation, config.fps_for(state_name))
			frames.set_animation_loop(animation, loops)
			if (row + 1) * size.y > texture.get_height():
				continue
			for column in range(frame_count):
				if (column + 1) * size.x > texture.get_width():
					break
				var atlas := AtlasTexture.new()
				atlas.atlas = texture
				atlas.region = Rect2(column * size.x, row * size.y, size.x, size.y)
				frames.add_frame(animation, atlas)
	return frames

func _list_images(folder: String) -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(folder)
	if dir == null:
		return result
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir():
			if not entry.begins_with("."):
				_scan_folder(folder.path_join(entry), result)
		elif _is_png(entry):
			result.append(folder.path_join(entry))
		entry = dir.get_next()
	dir.list_dir_end()
	return result

func _scan_folder(folder: String, result: Array[String]) -> void:
	var dir := DirAccess.open(folder)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if not dir.current_is_dir() and _is_png(entry):
			result.append(folder.path_join(entry))
		entry = dir.get_next()
	dir.list_dir_end()

func _match_file(files: Array[String], candidates: PackedStringArray, prefix: String) -> String:
	for candidate in candidates:
		for path in files:
			if path.get_file().to_lower() == candidate.to_lower():
				return path
	for path in files:
		var base := path.get_file().to_lower()
		if base.begins_with(prefix.to_lower()) and not base.contains("attackrun"):
			return path
		if prefix == "run" and base.begins_with("walk"):
			return path
	return ""

static func _is_png(file_name: String) -> bool:
	var lower := file_name.to_lower()
	return lower.ends_with(".png") and not lower.ends_with(".png.import")
