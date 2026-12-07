extends Node2D
class_name DungeonTrap

## Armadilha de proximidade com telegraph: arma, avisa e só então causa dano.
## Pode ser desarmada com a tecla de interação (F) enquanto estiver em repouso.

signal triggered(damage: int)
signal disarmed

const STATE_IDLE := 0
const STATE_ARMING := 1
const STATE_COOLDOWN := 2
const STATE_DISARMED := 3

@export var trigger_radius: float = 58.0
@export var damage: int = 12
@export var arm_time: float = 0.85
@export var cooldown_time: float = 2.4

var state: int = STATE_IDLE
var timer: float = 0.0
var player: Node2D
var pulse: float = 0.0

func _ready() -> void:
	add_to_group("dungeon_traps")
	z_index = -1

func _physics_process(delta: float) -> void:
	pulse += delta * 4.0
	if state == STATE_DISARMED:
		return
	timer = maxf(timer - delta, 0.0)
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
		if not is_instance_valid(player):
			return
	var distance := global_position.distance_to(player.global_position)
	match state:
		STATE_IDLE:
			if distance <= trigger_radius:
				state = STATE_ARMING
				timer = arm_time
				queue_redraw()
		STATE_ARMING:
			queue_redraw()
			if timer <= 0.0:
				state = STATE_COOLDOWN
				timer = cooldown_time
				if distance <= trigger_radius + 14.0 and player.has_method("take_damage"):
					GameState.play_cue("trap")
					player.take_damage(damage, "Armadilha")
					triggered.emit(damage)
				queue_redraw()
		STATE_COOLDOWN:
			if timer <= 0.0:
				state = STATE_IDLE
				queue_redraw()

func is_disarmable() -> bool:
	return state == STATE_IDLE

func disarm() -> bool:
	if not is_disarmable():
		return false
	state = STATE_DISARMED
	queue_redraw()
	disarmed.emit()
	return true

func telegraph_progress() -> float:
	if state != STATE_ARMING:
		return 0.0
	return clampf(1.0 - timer / maxf(arm_time, 0.01), 0.0, 1.0)

func _draw() -> void:
	if state == STATE_DISARMED:
		draw_circle(Vector2.ZERO, 9.0, Color("#2c3a31"))
		draw_arc(Vector2.ZERO, 9.0, 0.0, TAU, 16, Color("#5c7a63"), 2.0)
		return
	draw_circle(Vector2.ZERO, trigger_radius, Color(0.62, 0.12, 0.16, 0.08))
	draw_arc(Vector2.ZERO, trigger_radius, 0.0, TAU, 36, Color(0.72, 0.18, 0.22, 0.45), 2.0)
	if state == STATE_ARMING:
		var progress := telegraph_progress()
		var warning_radius := trigger_radius * (0.35 + 0.65 * progress)
		draw_circle(Vector2.ZERO, warning_radius, Color(0.9, 0.25, 0.2, 0.18 + 0.2 * progress))
		draw_arc(Vector2.ZERO, warning_radius, -PI * 0.5, -PI * 0.5 + TAU * progress, 40, Color("#ff5a4a"), 4.0)
		var blink := 0.5 + 0.5 * sin(pulse * 3.0)
		draw_string(ThemeDB.fallback_font, Vector2(-6, -trigger_radius - 10.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1.0, 0.35, 0.3, blink))
	else:
		draw_circle(Vector2.ZERO, 10.0, Color("#7d2830"))
		for i in range(6):
			var angle := TAU * float(i) / 6.0
			draw_line(Vector2(cos(angle), sin(angle)) * 4.0, Vector2(cos(angle), sin(angle)) * 16.0, Color("#c08c6a"), 2.0)
