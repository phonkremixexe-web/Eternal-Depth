extends StaticBody2D
class_name BreakableWall

## Parede rachada que esconde a câmara secreta: só some com golpes do herói.
## Entra no grupo "breakables" para o ataque do jogador encontrá-la.

signal broken

@export var max_health: int = 60

var health: int = 60
var wall_size := Vector2(18, 120)
var vertical := true
var hit_flash := 0.0

func setup(size: Vector2, vertical_wall: bool, health_points: int = 60) -> void:
	wall_size = size
	vertical = vertical_wall
	max_health = maxi(health_points, 1)
	health = max_health

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	add_to_group("breakables")
	var shape := RectangleShape2D.new()
	shape.size = wall_size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)

func _process(delta: float) -> void:
	if hit_flash <= 0.0:
		return
	hit_flash = maxf(hit_flash - delta * 4.0, 0.0)
	queue_redraw()

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - maxi(amount, 1), 0)
	hit_flash = 1.0
	FloatingText.spawn(get_parent(), global_position + Vector2(0, -wall_size.y * 0.3), "-%d" % amount, Color("#e0c08a"), 12)
	queue_redraw()
	if health <= 0:
		broken.emit()
		queue_free()

func is_broken() -> bool:
	return health <= 0

func _draw() -> void:
	var half := wall_size * 0.5
	var base := Color("#3a2f2a").lerp(Color("#8a5a3a"), hit_flash * 0.7)
	draw_rect(Rect2(-half, wall_size), base)
	draw_rect(Rect2(-half, wall_size), Color("#120f10"), false, 2.0)
	# Rachaduras: riscos na direção longa da parede.
	var long_axis := Vector2(0, 1) if vertical else Vector2(1, 0)
	var across := Vector2(1, 0) if vertical else Vector2(0, 1)
	var extent := half.y if vertical else half.x
	for i in range(3):
		var offset := (float(i) - 1.0) * extent * 0.5
		var start := across * offset - long_axis * extent * 0.7
		var mid := across * (offset + extent * 0.12)
		var end := long_axis * extent * 0.7 + across * offset * 0.4
		draw_line(start, mid, Color("#0c0a0b"), 2.0)
		draw_line(mid, end, Color("#0c0a0b"), 2.0)
	var ratio := float(health) / float(maxi(max_health, 1))
	if ratio < 1.0:
		draw_rect(Rect2(-half.x, half.y - 4.0, wall_size.x * ratio, 3.0), Color("#c98d5a"))
