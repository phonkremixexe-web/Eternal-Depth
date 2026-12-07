extends Node2D
class_name Projectile

## Projétil simples: anda em linha reta, para em paredes e fere o alvo.
## Sem física de corpo — usa raycast por quadro para não atravessar paredes.

const WALL_MASK := 4

var direction := Vector2.RIGHT
var speed := 280.0
var damage := 8
var lifetime := 2.4
var radius := 5.0
var tint := Color("#ff9a5c")
var shooter: Node2D
var target: Node2D
var status_id := ""
var status_duration := 0.0
var status_power := 0
var _travelled := 0.0
var _spent := false

static func spawn(parent: Node, at: Vector2, dir: Vector2, damage_value: int, color: Color, from: Node2D = null, to: Node2D = null) -> Projectile:
	if parent == null or not parent.is_inside_tree():
		return null
	var shot := Projectile.new()
	shot.direction = dir.normalized()
	shot.damage = maxi(damage_value, 1)
	shot.tint = color
	shot.shooter = from
	shot.target = to
	shot.position = at
	shot.z_index = 40
	parent.add_child(shot)
	return shot

func _physics_process(delta: float) -> void:
	_advance(delta)

## Um passo do projétil. Retorna true quando ele deve ser destruído.
func _advance(delta: float) -> bool:
	if _spent:
		return true
	var step := direction * speed * delta
	var current := global_position
	var next := current + step
	var world := get_world_2d()
	if world != null:
		var query := PhysicsRayQueryParameters2D.create(current, next, WALL_MASK)
		if shooter != null and is_instance_valid(shooter):
			query.exclude = [shooter.get_rid()]
		var wall_hit := world.direct_space_state.intersect_ray(query)
		if not wall_hit.is_empty():
			global_position = wall_hit["position"]
			Fx.play("magic_impact", global_position, Vector2.ZERO, get_parent())
			_finish()
			return true
	global_position = next
	_travelled += step.length()
	var victim := _resolve_target()
	if victim != null and victim.has_method("take_damage"):
		if global_position.distance_to(victim.global_position) <= radius + 12.0:
			var source_name := ""
			if is_instance_valid(shooter) and shooter.has_method("get"):
				source_name = str(shooter.get("display_name"))
			if source_name.is_empty() or source_name == "<null>":
				source_name = "Projétil"
			victim.take_damage(damage, source_name)
			if is_instance_valid(shooter) and shooter.is_in_group("player"):
				RunStats.register_damage_dealt(damage)
			if not status_id.is_empty() and victim.has_method("apply_status"):
				victim.apply_status(status_id, status_duration, status_power)
			Fx.play("magic_impact", global_position, Vector2.ZERO, get_parent())
			_finish()
			return true
	if _travelled >= speed * lifetime:
		_finish()
		return true
	queue_redraw()
	return false

func _resolve_target() -> Node2D:
	if is_instance_valid(target):
		return target
	var found := get_tree().get_first_node_in_group("player") as Node2D
	target = found
	return found

func _finish() -> void:
	_spent = true
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(tint, 0.95))
	draw_circle(Vector2.ZERO, radius * 1.9, Color(tint, 0.22))
	draw_line(Vector2.ZERO, -direction * 14.0, Color(tint, 0.45), 2.0)
