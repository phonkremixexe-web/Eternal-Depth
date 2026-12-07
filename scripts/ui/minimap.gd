extends Control
class_name DungeonMinimap

## Minimapa gráfico com fog of war: só salas visitadas (e fronteiras) aparecem.

const PADDING := 14.0
const HEADER_HEIGHT := 26.0
const ROOM_FILLS := {
	"start": Color("#3f6b5a"),
	"combat": Color("#4a4550"),
	"treasure": Color("#7d6428"),
	"boss": Color("#7a2f42"),
	"secret": Color("#5b4a80"),
}

var world: Node2D
var _smooth_position := Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(280, 216)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var panel := Rect2(Vector2.ZERO, size)
	draw_rect(panel, Color(0.05, 0.06, 0.08, 0.86))
	draw_rect(panel, Color(0.46, 0.39, 0.29, 0.9), false, 2.0)
	if not is_instance_valid(world):
		world = get_tree().get_first_node_in_group("dungeon_world") as Node2D
		if not is_instance_valid(world):
			return
	var data: Dictionary = world.get_minimap_data()
	var rooms: Array = data.get("rooms", [])
	var bounds: Rect2 = data.get("bounds", Rect2())
	if rooms.is_empty() or bounds.size.x <= 0.0:
		return
	var inner := Rect2(
		Vector2(PADDING, HEADER_HEIGHT + 6.0),
		size - Vector2(PADDING * 2.0, HEADER_HEIGHT + PADDING + 6.0)
	)
	var scale_factor: float = minf(inner.size.x / bounds.size.x, inner.size.y / bounds.size.y)
	var map_size := bounds.size * scale_factor
	var origin := inner.position + (inner.size - map_size) * 0.5
	var transform := Transform2D(0.0, Vector2(scale_factor, scale_factor), 0.0, origin - bounds.position * scale_factor)

	_draw_corridors(data, rooms, transform)
	for room in rooms:
		if not _is_revealed(room):
			continue
		var rect: Rect2 = room["rect"]
		var mapped := Rect2(transform * rect.position, rect.size * scale_factor)
		mapped = mapped.grow(-0.5)
		var room_type: String = room["type"]
		var fill: Color = ROOM_FILLS.get(room_type, ROOM_FILLS["combat"])
		if bool(room["visited"]):
			draw_rect(mapped, fill)
			if bool(room["locked"]):
				draw_rect(mapped, Color("#e0556a"), false, 2.0)
			else:
				draw_rect(mapped, fill.lightened(0.35), false, 1.0)
		else:
			draw_rect(mapped, fill.darkened(0.55))
			draw_rect(mapped, fill.lightened(0.2), false, 1.0)
		if room_type == "boss" and bool(room["visited"]):
			draw_circle(mapped.get_center(), maxf(mapped.size.x * 0.16, 3.0), Color("#f0758c"))
		elif room_type == "treasure" and bool(room["visited"]):
			draw_circle(mapped.get_center(), maxf(mapped.size.x * 0.14, 3.0), Color("#e8c96a"))
		elif room_type == "start" and bool(room["visited"]):
			draw_circle(mapped.get_center(), maxf(mapped.size.x * 0.12, 3.0), Color("#a9d6c1"))

	var key_door: Dictionary = data.get("key_door", {})
	if not key_door.is_empty():
		var door_room: Dictionary = rooms[int(key_door["room"])]
		if bool(door_room["visited"]):
			var door_center := transform * (key_door["rect"] as Rect2).get_center()
			var door_color := Color("#7fc08a") if bool(key_door["open"]) else Color("#f2d98a")
			draw_circle(door_center, 3.0, door_color)

	var player_position: Vector2 = data.get("player", Vector2.ZERO)
	var player_point := transform * player_position
	_smooth_position = _smooth_position.lerp(player_point, 0.35) if _smooth_position != Vector2.ZERO else player_point
	draw_circle(_smooth_position, 4.0, Color("#eef3ff"))
	draw_circle(_smooth_position, 2.0, Color("#2b3240"))
	var view_angle: float = data.get("camera_rotation", 0.0)
	draw_arc(_smooth_position, 9.0, view_angle - 0.6, view_angle + 0.6, 12, Color(0.85, 0.9, 1.0, 0.65), 1.5)

	draw_string(ThemeDB.fallback_font, Vector2(PADDING, 18.0), "MASMORRA  •  SEMENTE %d" % int(data.get("seed", 0)), HORIZONTAL_ALIGNMENT_LEFT, inner.size.x, 12, Color("#d9cdaa"))

func _draw_corridors(data: Dictionary, rooms: Array, transform: Transform2D) -> void:
	for corridor in data.get("corridors", []):
		var a_room: Dictionary = rooms[int(corridor["a_room"])]
		var b_room: Dictionary = rooms[int(corridor["b_room"])]
		if not bool(a_room["visited"]) or not bool(b_room["visited"]):
			continue
		var rect: Rect2 = corridor["rect"]
		draw_rect(Rect2(transform * rect.position, rect.size * transform.get_scale()), Color(0.28, 0.26, 0.22))

func _is_revealed(room: Dictionary) -> bool:
	if bool(room["visited"]):
		return true
	return bool(room.get("frontier", false))
