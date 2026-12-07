extends Node2D
class_name FloatingText

## Número/texto flutuante de feedback de combate (dano, esquiva, cura).
## Desenhado por código, então não depende de fonte importada.

var text := ""
var tone := Color.WHITE
var font_size := 13
var lifetime := 0.85
var age := 0.0
var rise_speed := 42.0

static func spawn(parent: Node, at: Vector2, value: String, color: Color, size: int = 13) -> FloatingText:
	if parent == null or not parent.is_inside_tree():
		return null
	var label := FloatingText.new()
	label.text = value
	label.tone = color
	label.font_size = size
	label.position = at
	label.z_index = 50
	parent.add_child(label)
	return label

func _ready() -> void:
	add_to_group("hit_feedback")

func _process(delta: float) -> void:
	age += delta
	position.y -= rise_speed * delta
	rise_speed = maxf(rise_speed - 60.0 * delta, 0.0)
	queue_redraw()
	if age >= lifetime:
		queue_free()

func _draw() -> void:
	var progress := clampf(age / lifetime, 0.0, 1.0)
	var alpha := 1.0 - progress * progress
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var color := Color(tone, tone.a * alpha)
	draw_string(font, Vector2(-width * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
