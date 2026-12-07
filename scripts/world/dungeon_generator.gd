extends RefCounted
class_name DungeonGenerator

## Gera um grafo reproduzível de salas em grade.
## As salas mantêm tamanho e espaçamento fixos para que portas e corredores
## alinhem exatamente (sem sobreposição e sem corredor torto).

const GRID_STEP := Vector2(760.0, 600.0)
const ROOM_SIZE := Vector2(640.0, 460.0)
const CORRIDOR_WIDTH := 136.0
const DOOR_WIDTH := 120.0
const WALL_THICKNESS := 18.0
const MIN_ROOMS := 7
const MAX_ROOMS := 9
## Câmara secreta: menor que uma sala comum e fora da grade principal.
const SECRET_ROOM_SIZE := Vector2(300.0, 240.0)

const DIRS: Array[Vector2i] = [
	Vector2i.RIGHT,
	Vector2i.LEFT,
	Vector2i.UP,
	Vector2i.DOWN,
]

const OPPOSITE_SIDE := {
	"east": "west",
	"west": "east",
	"north": "south",
	"south": "north",
}

var rng := RandomNumberGenerator.new()

func generate(seed_value: int) -> Dictionary:
	rng.seed = seed_value
	var cells: Array[Vector2i] = [Vector2i.ZERO]
	var links: Array[Vector2i] = []
	var index_of: Dictionary = {Vector2i.ZERO: 0}
	var target_rooms := rng.randi_range(MIN_ROOMS, MAX_ROOMS)
	var guard := 0
	while cells.size() < target_rooms and guard < 600:
		guard += 1
		var from_id := rng.randi_range(0, cells.size() - 1)
		var dir: Vector2i = DIRS[rng.randi_range(0, DIRS.size() - 1)]
		var next_cell: Vector2i = cells[from_id] + dir
		if index_of.has(next_cell):
			continue
		index_of[next_cell] = cells.size()
		links.append(Vector2i(from_id, cells.size()))
		cells.append(next_cell)

	_connect_extra_loops(cells, index_of, links)

	var rooms := _build_rooms(cells, seed_value)
	var depths := _compute_depths(rooms, links)
	_assign_room_types(rooms, depths)
	_assign_secret_room(rooms, cells, index_of, links, depths)
	links = _dedupe_links(links)
	var corridors := _build_corridors(rooms, cells, links)
	var locked_door := _pick_key_door(rooms, corridors)

	return {
		"seed": seed_value,
		"rooms": rooms,
		"corridors": corridors,
		"links": links,
		"locked_door": locked_door,
	}

## Cria uma câmara secreta encostada em uma sala, ligada por um corredor curto.
## O único acesso é uma parede quebrável (o gerador marca o corredor como secreto).
func _assign_secret_room(rooms: Array[Dictionary], cells: Array[Vector2i], index_of: Dictionary, links: Array[Vector2i], depths: Array[int]) -> void:
	var host_order: Array[int] = []
	for i in range(rooms.size()):
		host_order.append(i)
	for i in range(host_order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := host_order[i]
		host_order[i] = host_order[j]
		host_order[j] = swap
	var dir_order: Array[Vector2i] = []
	for dir in DIRS:
		dir_order.append(dir)
	for host_id in host_order:
		var room: Dictionary = rooms[host_id]
		if String(room["type"]) != "combat" or int(room["depth"]) < 1:
			continue
		var host_cell: Vector2i = cells[host_id]
		for dir in dir_order:
			var candidate: Vector2i = host_cell + dir
			if index_of.has(candidate):
				continue
			var secret_id := rooms.size()
			var center: Vector2 = room["center"] + Vector2(dir.x * GRID_STEP.x, dir.y * GRID_STEP.y)
			rooms.append({
				"id": secret_id,
				"cell": candidate,
				"center": center,
				"size": SECRET_ROOM_SIZE,
				"rect": Rect2(center - SECRET_ROOM_SIZE * 0.5, SECRET_ROOM_SIZE),
				"type": "secret",
				"visited": false,
				"frontier": false,
				"cleared": true,
				"locked": false,
				"enemies_total": 0,
				"enemies_alive": 0,
				"door_sides": [],
				"wall_rects": [],
				"depth": int(room["depth"]) + 1,
				"secret_of": host_id,
			})
			cells.append(candidate)
			index_of[candidate] = secret_id
			links.append(Vector2i(host_id, secret_id))
			depths.append(int(room["depth"]) + 1)
			return

## Escolhe uma porta que separa o andar: a chave fica sempre do lado alcançável
## a partir da entrada, nunca atrás da própria porta.
func _pick_key_door(rooms: Array[Dictionary], corridors: Array[Dictionary]) -> Dictionary:
	var boss_id := -1
	for room in rooms:
		if String(room["type"]) == "boss":
			boss_id = int(room["id"])
	if boss_id < 0:
		return {}
	var candidates: Array[int] = []
	for i in range(corridors.size()):
		var corridor: Dictionary = corridors[i]
		if bool(corridor.get("secret", false)):
			continue
		var reachable := _reachable_without(corridors, i)
		if reachable.has(boss_id) or reachable.size() < 3:
			continue
		candidates.append(i)
	if candidates.is_empty():
		return {}
	var chosen: int = candidates[rng.randi_range(0, candidates.size() - 1)]
	var corridor: Dictionary = corridors[chosen]
	var reachable := _reachable_without(corridors, chosen)
	var blocked_room := int(corridor["a_room"])
	if reachable.has(blocked_room):
		blocked_room = int(corridor["b_room"])
	var side := str(corridor["side_a"])
	if blocked_room != int(corridor["a_room"]):
		side = str(corridor["side_b"])
	var key_rooms: Array[int] = []
	for room_id in reachable:
		if room_id == 0:
			continue
		if String(rooms[room_id]["type"]) == "secret":
			continue
		key_rooms.append(int(room_id))
	if key_rooms.is_empty():
		return {}
	key_rooms.sort()
	var key_room: int = key_rooms[rng.randi_range(0, key_rooms.size() - 1)]
	return {
		"corridor": chosen,
		"room": blocked_room,
		"side": side,
		"key_room": key_room,
	}

## Salas alcançáveis a partir da entrada ignorando um corredor (porta trancada).
func _reachable_without(corridors: Array[Dictionary], blocked_index: int) -> Dictionary:
	var adjacency: Dictionary = {}
	for i in range(corridors.size()):
		if i == blocked_index:
			continue
		var a := int(corridors[i]["a_room"])
		var b := int(corridors[i]["b_room"])
		if not adjacency.has(a):
			adjacency[a] = []
		if not adjacency.has(b):
			adjacency[b] = []
		adjacency[a].append(b)
		adjacency[b].append(a)
	var visited: Dictionary = {0: true}
	var queue: Array[int] = [0]
	while not queue.is_empty():
		var current: int = queue.pop_front()
		for neighbour in adjacency.get(current, []):
			if visited.has(neighbour):
				continue
			visited[neighbour] = true
			queue.append(neighbour)
	return visited
func _connect_extra_loops(cells: Array[Vector2i], index_of: Dictionary, links: Array[Vector2i]) -> void:
	# Liga salas vizinhas não conectadas para criar rotas alternativas (25%).
	var existing: Dictionary = {}
	for link in links:
		existing[_link_key(link.x, link.y)] = true
	for i in range(cells.size()):
		for dir in DIRS:
			var neighbour: Vector2i = cells[i] + dir
			if not index_of.has(neighbour):
				continue
			var other: int = int(index_of[neighbour])
			if other <= i:
				continue
			if existing.has(_link_key(i, other)):
				continue
			if rng.randf() < 0.25:
				links.append(Vector2i(i, other))
				existing[_link_key(i, other)] = true

func _build_rooms(cells: Array[Vector2i], seed_value: int) -> Array[Dictionary]:
	var rooms: Array[Dictionary] = []
	for i in range(cells.size()):
		var cell: Vector2i = cells[i]
		var center := Vector2(cell.x * GRID_STEP.x, cell.y * GRID_STEP.y)
		# Variação determinística de tamanho usando RNG próprio (semeado a partir
		# da seed do andar e do índice/célula da sala), para não consumir o RNG
		# compartilhado do gerador nem alterar tipos de sala, portas ou chave.
		var size_rng := RandomNumberGenerator.new()
		size_rng.seed = int(seed_value) + i * 9973 + cell.x * 131 + cell.y * 7919
		var width := size_rng.randf_range(560.0, 640.0)
		var height := size_rng.randf_range(400.0, 460.0)
		# Arredonda para múltiplo de 20 para portas/corredores alinharem.
		width = roundf(width / 20.0) * 20.0
		height = roundf(height / 20.0) * 20.0
		var room_size := Vector2(width, height)
		var rect := Rect2(center - room_size * 0.5, room_size)
		rooms.append({
			"id": i,
			"cell": cell,
			"center": center,
			"size": room_size,
			"rect": rect,
			"type": "combat",
			"visited": false,
			"frontier": false,
			"cleared": false,
			"locked": false,
			"enemies_total": 0,
			"enemies_alive": 0,
			"door_sides": [],
			"wall_rects": [],
			"depth": 0,
		})
	return rooms

func _build_corridors(rooms: Array[Dictionary], cells: Array[Vector2i], links: Array[Vector2i]) -> Array[Dictionary]:
	var corridors: Array[Dictionary] = []
	for link in links:
		var a_id := link.x
		var b_id := link.y
		var delta: Vector2i = cells[b_id] - cells[a_id]
		var side_a := _side_for_delta(delta)
		if side_a.is_empty():
			continue
		var side_b: String = OPPOSITE_SIDE[side_a]
		var a_center: Vector2 = rooms[a_id]["center"]
		var b_center: Vector2 = rooms[b_id]["center"]
		var a_size: Vector2 = rooms[a_id].get("size", ROOM_SIZE)
		var b_size: Vector2 = rooms[b_id].get("size", ROOM_SIZE)
		var a_door := door_position(a_center, side_a, a_size)
		var b_door := door_position(b_center, side_b, b_size)
		var horizontal := side_a == "east" or side_a == "west"
		var rect: Rect2
		if horizontal:
			var x0 := minf(a_door.x, b_door.x)
			rect = Rect2(x0, a_door.y - CORRIDOR_WIDTH * 0.5, absf(b_door.x - a_door.x), CORRIDOR_WIDTH)
		else:
			var y0 := minf(a_door.y, b_door.y)
			rect = Rect2(a_door.x - CORRIDOR_WIDTH * 0.5, y0, CORRIDOR_WIDTH, absf(b_door.y - a_door.y))
		corridors.append({
			"a_room": a_id,
			"b_room": b_id,
			"side_a": side_a,
			"side_b": side_b,
			"a_door": a_door,
			"b_door": b_door,
			"rect": rect,
			"horizontal": horizontal,
			"secret": String(rooms[a_id]["type"]) == "secret" or String(rooms[b_id]["type"]) == "secret",
		})
		var door_sides_a: Array = rooms[a_id]["door_sides"]
		if not door_sides_a.has(side_a):
			door_sides_a.append(side_a)
		var door_sides_b: Array = rooms[b_id]["door_sides"]
		if not door_sides_b.has(side_b):
			door_sides_b.append(side_b)
	return corridors

static func door_position(center: Vector2, side: String, room_size: Vector2 = ROOM_SIZE) -> Vector2:
	var half := room_size * 0.5
	match side:
		"east":
			return center + Vector2(half.x, 0.0)
		"west":
			return center - Vector2(half.x, 0.0)
		"north":
			return center - Vector2(0.0, half.y)
		"south":
			return center + Vector2(0.0, half.y)
	return center

static func _side_for_delta(delta: Vector2i) -> String:
	match delta:
		Vector2i.RIGHT:
			return "east"
		Vector2i.LEFT:
			return "west"
		Vector2i.UP:
			return "north"
		Vector2i.DOWN:
			return "south"
	return ""

func _compute_depths(rooms: Array[Dictionary], links: Array[Vector2i]) -> Array[int]:
	var adjacency := _adjacency(rooms.size(), links)
	var depths: Array[int] = []
	depths.resize(rooms.size())
	depths.fill(-1)
	depths[0] = 0
	var queue: Array[int] = [0]
	while not queue.is_empty():
		var current: int = queue.pop_front()
		for neighbour in adjacency[current]:
			if depths[neighbour] < 0:
				depths[neighbour] = depths[current] + 1
				queue.append(neighbour)
	for i in range(depths.size()):
		rooms[i]["depth"] = maxi(depths[i], 0)
	return depths

func _adjacency(room_count: int, links: Array[Vector2i]) -> Array[Array]:
	var adjacency: Array[Array] = []
	adjacency.resize(room_count)
	for i in range(room_count):
		adjacency[i] = []
	for link in links:
		adjacency[link.x].append(link.y)
		adjacency[link.y].append(link.x)
	return adjacency

func _assign_room_types(rooms: Array[Dictionary], depths: Array[int]) -> void:
	var farthest := 0
	for i in range(depths.size()):
		if depths[i] > depths[farthest]:
			farthest = i
	rooms[0]["type"] = "start"
	rooms[0]["cleared"] = true
	rooms[0]["visited"] = true
	if farthest != 0:
		rooms[farthest]["type"] = "boss"
	# Uma sala de tesouro em uma sala de combate distante, se houver espaço.
	var treasure_candidates: Array[int] = []
	for i in range(rooms.size()):
		var room_type: String = rooms[i]["type"]
		if i != 0 and room_type == "combat" and depths[i] >= 2:
			treasure_candidates.append(i)
	if not treasure_candidates.is_empty():
		var treasure: int = treasure_candidates[rng.randi_range(0, treasure_candidates.size() - 1)]
		rooms[treasure]["type"] = "treasure"

func _dedupe_links(links: Array[Vector2i]) -> Array[Vector2i]:
	var seen: Dictionary = {}
	var result: Array[Vector2i] = []
	for link in links:
		var key := _link_key(link.x, link.y)
		if seen.has(key):
			continue
		seen[key] = true
		result.append(link)
	return result

static func _link_key(a: int, b: int) -> String:
	return "%d-%d" % [mini(a, b), maxi(a, b)]
