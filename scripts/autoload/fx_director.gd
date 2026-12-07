extends Node

## Pool de efeitos visuais one-shot. Definições em `resources/fx/*.tres`
## (`FxDefinition`); sem definição, `play()` é no-op — o jogo mantém os placeholders
## desenhados em `_draw` até o pack de VFX ser importado.
##
## Uso:
##   Fx.play("hit_spark", enemy.global_position, player.facing, get_parent())

const MAX_ACTIVE := 32
const DEFINITIONS_DIR := "res://resources/fx"

var definitions: Dictionary = {}
var _requests: Dictionary = {}
var _active: Array[AnimatedSprite2D] = []
var _container: Node2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_container = Node2D.new()
	_container.name = "FxLayer"
	add_child(_container)
	preload_all()

## Recarrega as definições do disco; devolve quantas carregaram.
func preload_all() -> int:
	definitions.clear()
	var dir := DirAccess.open(DEFINITIONS_DIR)
	if dir != null:
		dir.list_dir_begin()
		var entry := dir.get_next()
		while entry != "":
			if not dir.current_is_dir() and entry.ends_with(".tres"):
				var res: Resource = load(DEFINITIONS_DIR.path_join(entry))
				if res is FxDefinition:
					register(res as FxDefinition)
			entry = dir.get_next()
		dir.list_dir_end()
	return definitions.size()

## Registra uma definição (também usado pelos testes, sem depender de arte importada).
func register(def: FxDefinition) -> bool:
	if def == null or def.id.strip_edges().is_empty() or def.frames == null:
		return false
	definitions[def.id] = def
	return true

func has(fx_id: String) -> bool:
	return definitions.has(fx_id)

func definitions_count() -> int:
	return definitions.size()

## Quantas vezes um efeito foi solicitado (diagnóstico e testes de integração).
func request_count(fx_id: String) -> int:
	return int(_requests.get(fx_id, 0))

func active_count() -> int:
	var total := 0
	for sprite in _active:
		if is_instance_valid(sprite) and sprite.visible:
			total += 1
	return total

## Toca o efeito e devolve o nó, ou `null` quando não há definição/arte para o id.
func play(fx_id: String, at: Vector2, direction: Vector2 = Vector2.ZERO,
		parent: Node = null) -> AnimatedSprite2D:
	_requests[fx_id] = request_count(fx_id) + 1
	if not definitions.has(fx_id):
		return null
	var def := definitions[fx_id] as FxDefinition
	if def == null or def.frames == null:
		return null
	var animation := _animation_for(def)
	if animation.is_empty():
		return null
	var looping := def.frames.get_animation_loop(animation)
	var sprite := _acquire()
	if sprite == null:
		return null
	var host := _host(parent)
	if sprite.get_parent() != host:
		if sprite.get_parent() != null:
			sprite.get_parent().remove_child(sprite)
		host.add_child(sprite)
	sprite.sprite_frames = def.frames
	sprite.animation = animation
	sprite.frame = 0
	sprite.visible = true
	sprite.centered = true
	# Os packs de VFX são pixel art com dithering: nearest mantém o padrão nítido.
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.speed_scale = 1.0
	sprite.scale = def.frame_scale
	sprite.z_index = -abs(def.z_index) if def.negative_z else def.z_index
	sprite.global_position = at + def.offset
	var has_direction := direction.length_squared() > 0.01
	sprite.global_rotation = direction.angle() if (def.rotate_to_direction and has_direction) else 0.0
	sprite.play(animation)
	if looping:
		# Efeito one-shot: mesmo que o SpriteFrames venha em loop, ele se encerra.
		sprite.sprite_frames.set_animation_loop(animation, false)
	if not def.sound_cue.is_empty():
		GameState.play_cue(def.sound_cue)
	return sprite

## Esconde todos os efeitos ativos (troca de andar/cena).
func release_all() -> void:
	for sprite in _active:
		if is_instance_valid(sprite):
			sprite.stop()
			sprite.visible = false

func _host(parent: Node) -> Node:
	if parent != null and parent.is_inside_tree():
		return parent
	var scene := get_tree().current_scene
	if scene != null:
		return scene
	return _container

func _acquire() -> AnimatedSprite2D:
	var alive: Array[AnimatedSprite2D] = []
	for sprite in _active:
		if is_instance_valid(sprite):
			alive.append(sprite)
	_active = alive
	for sprite in _active:
		if not sprite.visible:
			return sprite
	if _active.size() >= MAX_ACTIVE:
		var oldest: AnimatedSprite2D = _active.pop_front()
		_active.append(oldest)
		return oldest
	var created := AnimatedSprite2D.new()
	created.process_mode = Node.PROCESS_MODE_PAUSABLE
	created.visible = false
	created.animation_finished.connect(_on_finished.bind(created))
	_container.add_child(created)
	_active.append(created)
	return created

func _on_finished(sprite: AnimatedSprite2D) -> void:
	if is_instance_valid(sprite):
		sprite.stop()
		sprite.visible = false

## Respeita `FxDefinition.animation` quando a animação existe no SpriteFrames.
func _animation_for(def: FxDefinition) -> String:
	if not def.animation.is_empty() and def.frames.has_animation(def.animation):
		return def.animation
	return _first_animation(def.frames)

func _first_animation(frames: SpriteFrames) -> String:
	var names := frames.get_animation_names()
	if names.is_empty():
		return ""
	if names.has("default"):
		return "default"
	return str(names[0])
