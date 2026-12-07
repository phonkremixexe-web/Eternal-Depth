extends CanvasLayer

## Overlay de tela cheia para descida de andar, morte e flash de dano.
## Usa o shader `shaders/fade.gdshader` quando disponível; caso contrário, cai no
## `ColorRect` original. A API pública não muda.

const DEFAULT_FADE := 0.35
const FLASH_ALPHA := 0.55
const SHADER_PATH := "res://shaders/fade.gdshader"

var _rect: ColorRect
var _material: ShaderMaterial
var _use_shader := false

## Cor lógica do overlay (RGB + alpha). Única fonte de verdade para os dois backends.
var _logical_color := Color(0, 0, 0, 0):
	set(v):
		_logical_color = v
		_apply()

var _tween: Tween

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.name = "Overlay"
	_rect.color = Color(0, 0, 0, 0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_rect)
	var shader := load(SHADER_PATH) as Shader
	if shader != null:
		_material = ShaderMaterial.new()
		_material.shader = shader
		_rect.material = _material
		_rect.color = Color.WHITE
		_use_shader = true
	_apply()

func _apply() -> void:
	if _rect == null:
		return
	if _use_shader and _material != null:
		_material.set_shader_parameter("color", _logical_color)
		_material.set_shader_parameter("alpha", _logical_color.a)
	else:
		_rect.color = _logical_color

func alpha() -> float:
	return _logical_color.a

func is_covering() -> bool:
	return alpha() >= 0.99

func is_transitioning() -> bool:
	return _tween != null and _tween.is_valid() and _tween.is_running()

func fade_out(duration: float = DEFAULT_FADE, color: Color = Color.BLACK) -> void:
	if _rect == null:
		return
	_kill_tween()
	_logical_color = Color(color.r, color.g, color.b, alpha())
	if duration <= 0.0:
		_logical_color = Color(color.r, color.g, color.b, 1.0)
		return
	_tween = create_tween()
	_tween.tween_property(self, "_logical_color", Color(color.r, color.g, color.b, 1.0), duration)
	await _tween.finished

func fade_in(duration: float = DEFAULT_FADE) -> void:
	if _rect == null:
		return
	_kill_tween()
	var c := _logical_color
	if duration <= 0.0:
		_logical_color = Color(c.r, c.g, c.b, 0.0)
		return
	_tween = create_tween()
	_tween.tween_property(self, "_logical_color", Color(c.r, c.g, c.b, 0.0), duration)
	await _tween.finished

## Flash rápido (dano/morte) sem apagar a tela por completo.
func flash(color: Color = Color("#8d2b3a"), duration: float = 0.2) -> void:
	if _rect == null:
		return
	_kill_tween()
	_logical_color = Color(color.r, color.g, color.b, FLASH_ALPHA)
	_tween = create_tween()
	_tween.tween_property(self, "_logical_color", Color(color.r, color.g, color.b, 0.0), maxf(duration, 0.01))

## Escurece, troca a cena e clareia. Chamar sem `await`: o fluxo de jogo continua.
func fade_to_scene(path: String, out_duration: float = DEFAULT_FADE,
		in_duration: float = DEFAULT_FADE) -> void:
	await fade_out(out_duration)
	var tree := get_tree()
	if tree != null:
		tree.change_scene_to_file(path)
		await tree.process_frame
	await fade_in(in_duration)

func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()