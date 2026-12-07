extends Node2D

## Mundo da masmorra: gera o andar, constrói colisão de salas/portas,
## popula inimigos, baús e armadilhas e expõe dados para o minimapa.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")
const WALL_LAYER := 4
const SPAWN_MARGIN := 96.0
const ENEMY_SPRITE_ROOT := "res://assets/characters/enemies"
const BOSS_SPRITE_ROOT := "res://assets/characters/bosses"
const NPC_SPRITE_ROOT := "res://assets/characters/npcs"
const ENEMY_SPRITE_HEIGHT := 44.0
const BOSS_SPRITE_HEIGHT := 78.0
const KEY_PICKUP_RADIUS := 46.0
## Raio da coleta automática (filtro de loot).
const AUTO_PICKUP_RADIUS := 30.0
const KEY_DOOR_REACH := 104.0
const ALTAR_REACH := 84.0
const ALTAR_DURATION := 75.0
const ALTAR_HEALTH_COST := 0.2
const ALTAR_IDS: Array[String] = ["furia", "guarda", "vento"]
const STAIRS_REACH := 96.0
const HD_WALL := "res://assets/props/caju_hd/parede_pedra_hd.png"
const HD_GATE := "res://assets/props/caju_hd/portao_grade.png"
const HD_TORCH := "res://assets/props/caju_hd/tocha_parede.png"
const HD_LIGHT := "res://assets/props/caju_hd/luz_radial.png"
## Selo gótico das portas de combate fechadas (substitui o retângulo vermelho).
const DOOR_SEAL := "res://assets/props/caju_hd/selo_porta.png"
const DOOR_SEAL_SIZE := 120.0

var generator := DungeonGenerator.new()
var player: PlayerCharacter
var rooms: Array[Dictionary] = []
var corridors: Array[Dictionary] = []
var doors: Array[Dictionary] = []
var chests: Array[Dictionary] = []
var loot_drops: Array[Dictionary] = []
var traps: Array[DungeonTrap] = []
## Porta trancada por chave (nunca uma porta de combate) e a chave do andar.
var key_door: Dictionary = {}
var key_pickup: Dictionary = {}
var altars: Array[Dictionary] = []
var secret_wall: BreakableWall
var generation: Dictionary = {}
var _seal_texture: Texture2D
var enemy_sprite_folders: Array[String] = []
var walls_root: Node2D
var props_root: Node2D
var floor_layer: TileMapLayer
var _has_floor_tiles := false
var boss: DungeonEnemy
var boss_defeated := false
## Escadas para o próximo andar (só liberadas após derrotar o chefe).
var stairs: Dictionary = {}
var floor_seed: int = 0
## Resource único de balanceamento (arquétipos, chefe, elites e escala por andar).
var balance: BalanceData
var current_room: int = -1
var toast_cooldown := 0.0
var loot_rng := RandomNumberGenerator.new()
var _torch_lights: Array[PointLight2D] = []
var _torch_clock := 0.0

func _ready() -> void:
	add_to_group("dungeon_world")
	SaveManager.load_game()
	# Buffs de altar valem só no andar atual.
	GameState.clear_buffs()
	balance = BalanceData.load_default()
	RunStats.begin_floor()
	floor_seed = _resolve_seed()
	GameState.dungeon_seed = floor_seed
	loot_rng.seed = floor_seed + 991
	_roll_floor_event()
	walls_root = Node2D.new()
	walls_root.name = "Walls"
	add_child(walls_root)
	props_root = Node2D.new()
	props_root.name = "Props"
	add_child(props_root)
	_setup_hd_atmosphere()
	_discover_enemy_sprites()
	_generate_floor()
	floor_layer = FloorPainter.paint(self, rooms, corridors, floor_seed)
	_has_floor_tiles = floor_layer != null and is_instance_valid(floor_layer) and not floor_layer.get_used_cells().is_empty()
	PropPlacement.populate(props_root, rooms, doors, floor_seed)
	_spawn_player()
	_populate_floor()
	PropPlacement.populate_hero_props(self, rooms, chests, altars, floor_seed)
	GameState.loot_message.connect(_on_loot_message)
	AudioDirector.play_music("explore")
	GameState.loot_message.emit("Masmorra gerada com a semente %d." % floor_seed)

func _process(delta: float) -> void:
	if _torch_lights.is_empty():
		return
	_torch_clock += delta
	for index in range(_torch_lights.size() - 1, -1, -1):
		var light := _torch_lights[index]
		if not is_instance_valid(light):
			_torch_lights.remove_at(index)
			continue
		var phase := _torch_clock * (2.1 + float(index % 4) * 0.23) + float(index) * 1.7
		light.energy = 1.3 + sin(phase) * 0.08 + sin(phase * 2.7) * 0.035

## Evento do andar escolhido de forma determinística pela seed.
func _roll_floor_event() -> void:
	var ids: Array = GameState.EVENTS.keys()
	ids.sort()
	if ids.is_empty():
		GameState.set_floor_event("")
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = floor_seed + 4242
	GameState.set_floor_event(str(ids[rng.randi_range(0, ids.size() - 1)]))
	if not GameState.floor_event.is_empty():
		GameState.loot_message.emit("Evento do andar: %s." % GameState.floor_event_label())

func _discover_enemy_sprites() -> void:
	enemy_sprite_folders = _list_sprite_folders(ENEMY_SPRITE_ROOT)

## Subpastas de sprites de um diretório, ordenadas (vazio quando o pack não existe).
func _list_sprite_folders(root: String) -> Array[String]:
	var folders: Array[String] = []
	var dir := DirAccess.open(root)
	if dir == null:
		return folders
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir() and not entry.begins_with("."):
			folders.append(root.path_join(entry))
		entry = dir.get_next()
	dir.list_dir_end()
	folders.sort()
	return folders

## `sprite_id` do arquétipo manda; sem ele, mantém a escolha por índice (comportamento antigo).
func _sprite_folder_for_archetype(index: int) -> String:
	if balance != null:
		var sprite_id := str(balance.archetype(index).get("sprite_id", ""))
		if not sprite_id.is_empty():
			var path := ENEMY_SPRITE_ROOT.path_join(sprite_id)
			if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)):
				return path
	if enemy_sprite_folders.is_empty():
		return ""
	return enemy_sprite_folders[index % enemy_sprite_folders.size()]

## `sprite_id` da variante manda; sem ele, mantém a última pasta alfabética.
func _boss_sprite_folder(variant: String = "guardian") -> String:
	if balance != null:
		var sprite_id := balance.boss_sprite_id(variant)
		if not sprite_id.is_empty():
			var path := BOSS_SPRITE_ROOT.path_join(sprite_id)
			if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)):
				return path
	var bosses := _list_sprite_folders(BOSS_SPRITE_ROOT)
	if not bosses.is_empty():
		return bosses[bosses.size() - 1]
	if enemy_sprite_folders.is_empty():
		return ""
	return enemy_sprite_folders[enemy_sprite_folders.size() - 1]

func _resolve_seed() -> int:
	for raw_arg in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		var arg := str(raw_arg)
		if arg.begins_with("--seed="):
			return absi(int(arg.trim_prefix("--seed="))) % 1000000
		if arg == "--daily":
			GameState.daily_challenge = true
	if GameState.daily_challenge:
		return GameState.daily_seed_value()
	if GameState.dungeon_seed > 0:
		return GameState.dungeon_seed
	var generated := absi(int(Time.get_unix_time_from_system()) ^ randi())
	return generated % 1000000

func _generate_floor() -> void:
	var data := generator.generate(floor_seed)
	generation = data
	rooms.clear()
	corridors.clear()
	doors.clear()
	for room in data["rooms"]:
		rooms.append(room)
	for corridor in data["corridors"]:
		corridors.append(corridor)
	for room in rooms:
		_build_room_walls(room)
		_build_room_doors(room)
		_add_hd_room_details(room)
	_build_key_door()
	queue_redraw()

func _setup_hd_atmosphere() -> void:
	var darkness := CanvasModulate.new()
	darkness.name = "DungeonDarkness"
	darkness.color = Color(0.52, 0.47, 0.52)
	add_child(darkness)

func _add_torch(position: Vector2) -> void:
	if not ResourceLoader.exists(HD_TORCH) or not ResourceLoader.exists(HD_LIGHT):
		return
	var sprite := Sprite2D.new()
	sprite.name = "CajuWallTorch"
	sprite.texture = load(HD_TORCH) as Texture2D
	sprite.position = position
	sprite.scale = Vector2.ONE * (112.0 / maxf(float(sprite.texture.get_height()), 1.0))
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.z_index = -2
	props_root.add_child(sprite)
	var light := PointLight2D.new()
	light.name = "CajuTorchLight"
	light.texture = load(HD_LIGHT) as Texture2D
	light.texture_scale = 4.0
	light.color = Color(1.0, 0.62, 0.35)
	light.energy = 1.3
	light.position = position + Vector2(0, -18)
	light.shadow_enabled = false
	props_root.add_child(light)
	_torch_lights.append(light)

func _add_hd_room_details(room: Dictionary) -> void:
	var rect: Rect2 = room.get("rect", Rect2())
	if ResourceLoader.exists(HD_WALL):
		var wall := Sprite2D.new()
		wall.name = "CajuNorthWall_%d" % int(room.get("id", 0))
		wall.texture = load(HD_WALL) as Texture2D
		wall.position = Vector2(rect.get_center().x, rect.position.y - 12.0)
		wall.scale = Vector2(rect.size.x / wall.texture.get_width(), 58.0 / wall.texture.get_height())
		wall.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		wall.z_index = -2
		props_root.add_child(wall)
	_add_torch(Vector2(rect.position.x + 72.0, rect.position.y + 36.0))
	_add_torch(Vector2(rect.end.x - 72.0, rect.position.y + 36.0))

## Porta trancada: fica fechada até o jogador usar uma chave no lugar.
func _build_key_door() -> void:
	key_door = {}
	var info: Dictionary = generation.get("locked_door", {})
	if info.is_empty():
		return
	var room_id := int(info.get("room", -1))
	if room_id < 0 or room_id >= rooms.size():
		return
	var side := str(info.get("side", ""))
	var key_room_size: Vector2 = rooms[room_id].get("size", DungeonGenerator.ROOM_SIZE)
	var position := DungeonGenerator.door_position(rooms[room_id]["center"], side, key_room_size)
	var vertical_wall: bool = side == "east" or side == "west"
	var bar_size := Vector2(DungeonGenerator.WALL_THICKNESS, DungeonGenerator.DOOR_WIDTH) if vertical_wall else Vector2(DungeonGenerator.DOOR_WIDTH, DungeonGenerator.WALL_THICKNESS)
	var body := StaticBody2D.new()
	body.name = "KeyDoor_%d" % room_id
	body.collision_layer = WALL_LAYER
	body.collision_mask = 0
	body.position = position
	var shape := RectangleShape2D.new()
	shape.size = bar_size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	body.add_child(collider)
	walls_root.add_child(body)
	key_door = {
		"room": room_id,
		"side": side,
		"rect": Rect2(position - bar_size * 0.5, bar_size),
		"body": body,
		"collider": collider,
		"open": false,
	}

## Tenta destrancar a porta com uma chave do inventário.
func try_open_key_door() -> bool:
	if key_door.is_empty() or bool(key_door.get("open", false)):
		return false
	if GameState.keys <= 0:
		GameState.loot_message.emit("Trancada. Encontre a chave do andar.")
		return false
	GameState.keys -= 1
	GameState.player_stats_changed.emit()
	key_door["open"] = true
	GameState.play_cue("door")
	var collider: CollisionShape2D = key_door["collider"]
	if is_instance_valid(collider):
		collider.set_deferred("disabled", true)
	GameState.loot_message.emit("Porta destrancada. Restam %d chave(s)." % GameState.keys)
	queue_redraw()
	return true

func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate() as PlayerCharacter
	player.add_to_group("player")
	add_child(player)
	player.global_position = rooms[0]["center"] + Vector2(0, 40)
	var class_path := "res://resources/characters/%s.tres" % GameState.selected_character_id
	var class_data := load(class_path) as CharacterClassData
	if class_data != null:
		player.configure_class(class_data)
	player.player_died.connect(_on_player_died)
	_mark_room_visited(rooms[0])
	current_room = 0
	# RunStats começa em -1; registra a sala inicial para contar o tempo dela.
	RunStats.enter_room(0)

func _build_room_walls(room: Dictionary) -> void:
	var center: Vector2 = room["center"]
	var room_size: Vector2 = room.get("size", DungeonGenerator.ROOM_SIZE)
	var half := room_size * 0.5
	var thickness := DungeonGenerator.WALL_THICKNESS
	var door_half := DungeonGenerator.DOOR_WIDTH * 0.5
	var door_sides: Array = room["door_sides"]
	var rects: Array[Rect2] = []
	for side in ["north", "south"]:
		var y := center.y + (-half.y if side == "north" else half.y)
		if door_sides.has(side):
			var segment_width := half.x - door_half
			rects.append(Rect2(center.x - half.x, y - thickness * 0.5, segment_width, thickness))
			rects.append(Rect2(center.x + door_half, y - thickness * 0.5, segment_width, thickness))
		else:
			rects.append(Rect2(center.x - half.x, y - thickness * 0.5, half.x * 2.0, thickness))
	for side in ["west", "east"]:
		var x := center.x + (-half.x if side == "west" else half.x)
		if door_sides.has(side):
			var segment_height := half.y - door_half
			rects.append(Rect2(x - thickness * 0.5, center.y - half.y, thickness, segment_height))
			rects.append(Rect2(x - thickness * 0.5, center.y + door_half, thickness, segment_height))
		else:
			rects.append(Rect2(x - thickness * 0.5, center.y - half.y, thickness, half.y * 2.0))
	room["wall_rects"] = rects
	var body := StaticBody2D.new()
	body.name = "Walls_%d" % int(room["id"])
	body.collision_layer = WALL_LAYER
	body.collision_mask = 0
	body.position = center
	for rect in rects:
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		var collider := CollisionShape2D.new()
		collider.shape = shape
		collider.position = rect.position + rect.size * 0.5 - center
		body.add_child(collider)
	walls_root.add_child(body)

func _build_room_doors(room: Dictionary) -> void:
	var center: Vector2 = room["center"]
	var room_size: Vector2 = room.get("size", DungeonGenerator.ROOM_SIZE)
	var door_sides: Array = room["door_sides"]
	for side in door_sides:
		var position := DungeonGenerator.door_position(center, side, room_size)
		var vertical_wall: bool = str(side) == "east" or str(side) == "west"
		var bar_size := Vector2(DungeonGenerator.WALL_THICKNESS, DungeonGenerator.DOOR_WIDTH) if vertical_wall else Vector2(DungeonGenerator.DOOR_WIDTH, DungeonGenerator.WALL_THICKNESS)
		var rect := Rect2(position - bar_size * 0.5, bar_size)
		var room_type := str(room.get("type", ""))
		if room_type == "boss" or room_type == "treasure":
			_add_hd_gate(position, vertical_wall)
		# A câmara secreta só se abre quebrando a parede do seu único acesso.
		if String(room["type"]) == "secret":
			_build_secret_wall(room, rect, vertical_wall)
			continue
		var body := StaticBody2D.new()
		body.name = "Door_%d_%s" % [int(room["id"]), side]
		body.collision_layer = WALL_LAYER
		body.collision_mask = 0
		body.position = position
		var shape := RectangleShape2D.new()
		shape.size = bar_size
		var collider := CollisionShape2D.new()
		collider.shape = shape
		collider.disabled = true
		body.add_child(collider)
		walls_root.add_child(body)
		doors.append({
			"room": int(room["id"]),
			"side": side,
			"rect": rect,
			"body": body,
			"collider": collider,
			"closed": false,
		})

func _add_hd_gate(position: Vector2, vertical_wall: bool) -> void:
	if not ResourceLoader.exists(HD_GATE):
		return
	var gate := Sprite2D.new()
	gate.name = "CajuGate"
	gate.texture = load(HD_GATE) as Texture2D
	gate.position = position
	gate.scale = Vector2(250.0 / gate.texture.get_width(), 150.0 / gate.texture.get_height())
	if vertical_wall:
		gate.rotation = PI * 0.5
	gate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	gate.z_index = -1
	props_root.add_child(gate)

func _build_secret_wall(room: Dictionary, rect: Rect2, vertical_wall: bool) -> void:
	var wall := BreakableWall.new()
	wall.name = "SecretWall_%d" % int(room["id"])
	wall.setup(rect.size, vertical_wall, 54)
	wall.position = rect.get_center()
	wall.broken.connect(_on_secret_wall_broken.bind(int(room["id"])))
	walls_root.add_child(wall)
	secret_wall = wall

func _on_secret_wall_broken(room_id: int) -> void:
	secret_wall = null
	GameState.play_cue("secret")
	GameState.loot_message.emit("A parede cede: uma câmara secreta se revela!")
	if room_id >= 0 and room_id < rooms.size():
		rooms[room_id]["frontier"] = true
	queue_redraw()

func _set_room_locked(room: Dictionary, locked: bool) -> void:
	room["locked"] = locked
	for door in doors:
		if int(door["room"]) != int(room["id"]):
			continue
		door["closed"] = locked
		var collider: CollisionShape2D = door["collider"]
		if is_instance_valid(collider):
			collider.set_deferred("disabled", not locked)
	queue_redraw()

func _populate_floor() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = floor_seed + 77
	for room in rooms:
		var room_id: int = room["id"]
		var room_type: String = room["type"]
		match room_type:
			"start":
				_spawn_npcs(room)
				continue
			"boss":
				chests.append({"position": _offset_in_room(room, rng, 150.0) + Vector2(-150, 70), "opened": false, "kind": "boss_reward", "room": room_id})
				boss = _spawn_boss(_offset_in_room(room, rng, 130.0), room_id)
				var boss_center: Vector2 = room["center"]
				var boss_rect: Rect2 = room["rect"]
				stairs = {"position": boss_center + Vector2(0, boss_rect.size.y * 0.28), "revealed": false}
				room["enemies_total"] = 1
				room["enemies_alive"] = 1
			"secret":
				chests.append({"position": _offset_in_room(room, rng, 60.0), "opened": false, "kind": "secret_reward", "room": room_id})
				room["cleared"] = true
			"treasure":
				chests.append({"position": _offset_in_room(room, rng, 150.0), "opened": false, "kind": "treasure", "room": room_id})
				if rng.randf() < 0.5:
					var guard := _spawn_enemy(_offset_in_room(room, rng, 150.0), room_id)
					room["enemies_total"] = 1
					room["enemies_alive"] = 1
					guard.set_meta("room_index", room_id)
				else:
					room["cleared"] = true
			_:
				var enemy_count := rng.randi_range(2, 4)
				var roster := _room_archetypes(rng, enemy_count)
				for i in range(enemy_count):
					_spawn_enemy(_offset_in_room(room, rng, 150.0), room_id, roster[i], rng.randf() < balance.elite_chance)
				room["enemies_total"] = enemy_count
				room["enemies_alive"] = enemy_count
				if rng.randf() < 0.8:
					chests.append({"position": _offset_in_room(room, rng, 170.0), "opened": false, "kind": "normal", "room": room_id})
				if rng.randf() < 0.65:
					_spawn_trap(_offset_in_room(room, rng, 170.0), rng)
		if room_type != "start":
			var trap_roll := rng.randf()
			if trap_roll < 0.4:
				_spawn_trap(_offset_in_room(room, rng, 170.0), rng)
	_spawn_key(rng)
	_spawn_altars(rng)

## Coloca a chave na sala escolhida pelo gerador (sempre alcançável sem a porta).
func _spawn_key(rng: RandomNumberGenerator) -> void:
	key_pickup = {}
	var info: Dictionary = generation.get("locked_door", {})
	if info.is_empty():
		return
	var key_room := int(info.get("key_room", -1))
	if key_room < 0 or key_room >= rooms.size():
		return
	key_pickup = {
		"position": _offset_in_room(rooms[key_room], rng, 140.0),
		"room": key_room,
		"collected": false,
	}

## Um ou dois altares por andar, com buff temporário e custo de vida.
func _spawn_altars(rng: RandomNumberGenerator) -> void:
	altars.clear()
	var candidates: Array[int] = []
	for room in rooms:
		if String(room["type"]) == "combat" or String(room["type"]) == "treasure":
			candidates.append(int(room["id"]))
	if candidates.is_empty():
		return
	var placed := 0
	while placed < 2 and not candidates.is_empty():
		var pick := rng.randi_range(0, candidates.size() - 1)
		var room_id: int = candidates[pick]
		candidates.remove_at(pick)
		altars.append({
			"position": _offset_in_room(rooms[room_id], rng, 170.0),
			"room": room_id,
			"buff": ALTAR_IDS[placed % ALTAR_IDS.size()],
			"used": false,
		})
		placed += 1
		if rng.randf() < 0.45:
			break

func _offset_in_room(room: Dictionary, rng: RandomNumberGenerator, margin: float) -> Vector2:
	var rect: Rect2 = room["rect"]
	var inner := rect.grow(-margin)
	var position := Vector2(
		rng.randf_range(inner.position.x, inner.end.x),
		rng.randf_range(inner.position.y, inner.end.y)
	)
	return position

## Embaralha os quatro arquétipos por sala, evitando repetir o mesmo em sequência.
func _room_archetypes(rng: RandomNumberGenerator, count: int) -> Array[int]:
	var order: Array[int] = [0, 1, 2, 3]
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := order[i]
		order[i] = order[j]
		order[j] = swap
	var result: Array[int] = []
	for i in range(count):
		result.append(order[i % order.size()])
	return result

func _spawn_enemy(at: Vector2, room_id: int, archetype: int = -1, elite: bool = false) -> DungeonEnemy:
	var enemy := ENEMY_SCENE.instantiate() as DungeonEnemy
	enemy.position = at
	enemy.set_meta("room_index", room_id)
	add_child(enemy)
	var chosen := archetype
	if chosen < 0:
		var archetype_rng := RandomNumberGenerator.new()
		archetype_rng.seed = floor_seed + room_id * 31 + int(at.x) * 7 + int(at.y)
		chosen = archetype_rng.randi_range(0, maxi(balance.archetypes.size() - 1, 0))
	var stats: Dictionary = GameState.apply_difficulty(balance.enemy_stats(chosen, GameState.floor_number))
	if stats.is_empty():
		stats = GameState.apply_difficulty(balance.enemy_stats(0, GameState.floor_number))
	var tint: Color = stats.get("tint", Color.WHITE)
	if bool(stats.get("ranged", false)):
		enemy.configure_ranged(str(stats.get("name", "Atirador")), int(stats.get("health", 40)), float(stats.get("speed", 60.0)), int(stats.get("damage", 8)), int(stats.get("xp", 30)), tint)
	else:
		enemy.configure_archetype(str(stats.get("name", "Criatura")), int(stats.get("health", 42)), float(stats.get("speed", 68.0)), int(stats.get("damage", 7)), int(stats.get("xp", 24)), tint)
	if elite:
		enemy.make_elite(balance.elite_health_multiplier, balance.elite_damage_multiplier, balance.elite_xp_multiplier)
	enemy.bestiary_id = str(stats.get("id", ""))
	if elite:
		enemy.bestiary_id += "_elite"
	# O atirador usa a folha com rifle (survivor).
	enemy.setup_visual(_sprite_folder_for_archetype(1 if bool(stats.get("ranged", false)) else chosen), ENEMY_SPRITE_HEIGHT)
	GameState.register_bestiary_entry(enemy)
	enemy.defeated.connect(_on_enemy_defeated.bind(room_id))
	return enemy

func _spawn_boss(at: Vector2, room_id: int) -> DungeonEnemy:
	var spawned := ENEMY_SCENE.instantiate() as DungeonEnemy
	spawned.position = at
	spawned.set_meta("room_index", room_id)
	add_child(spawned)
	# Segundo chefe (Marco 0.54): andares pares trazem a Ceifadora.
	var variant := "guardian"
	if GameState.floor_number % 2 == 0:
		variant = "reaver"
	var stats: Dictionary = GameState.apply_difficulty(balance.boss_stats(GameState.floor_number, variant))
	spawned.configure_archetype(
		str(stats.get("name", "O Guardião Abissal")),
		int(stats.get("health", 520)),
		float(stats.get("speed", 48.0)),
		int(stats.get("damage", 20)),
		int(stats.get("xp", 260)),
		stats.get("tint", Color("#a52d58"))
	)
	spawned.is_boss = true
	spawned.configure_boss_kind(variant)
	spawned.bestiary_id = "boss_" + variant
	AudioDirector.play_music("boss", 1.2)
	spawned.setup_visual(_boss_sprite_folder(variant), BOSS_SPRITE_HEIGHT)
	GameState.register_bestiary_entry(spawned)
	spawned.defeated.connect(_on_enemy_defeated.bind(room_id))
	return spawned

## NPCs decorativos na sala inicial, apenas quando há pack em `assets/characters/npcs`.
## Inclui um Ferreiro real, configurado com as propriedades da loja (slot/raridade/moeda).
func _spawn_npcs(room: Dictionary) -> void:
	var center: Vector2 = room["center"]
	# Ferreiro: loja com escolha de slot/raridade e moeda (ouro/essência).
	var ferreiro := DungeonNpc.new()
	ferreiro.position = center + Vector2(0.0, 96.0)
	ferreiro.shop_slot = "weapon"
	ferreiro.shop_rarity = 2
	ferreiro.shop_use_gold = false
	if ferreiro.setup("res://assets/characters/hero", "Ferreiro"):
		props_root.add_child(ferreiro)
	else:
		ferreiro.queue_free()
	var folders := _list_sprite_folders(NPC_SPRITE_ROOT)
	if folders.is_empty():
		return
	for i in range(mini(folders.size(), 2)):
		var npc := DungeonNpc.new()
		npc.position = center + Vector2(-90.0 + float(i) * 180.0, 74.0)
		if npc.setup(str(folders[i]), "Viajante %d" % (i + 1)):
			props_root.add_child(npc)

func _spawn_trap(at: Vector2, rng: RandomNumberGenerator) -> void:
	var trap := DungeonTrap.new()
	trap.position = at
	trap.damage = rng.randi_range(10, 16)
	trap.trigger_radius = rng.randf_range(52.0, 64.0)
	trap.player = player
	trap.disarmed.connect(func() -> void:
		GameState.loot_message.emit("Armadilha desarmada.")
	)
	add_child(trap)
	traps.append(trap)

func _on_enemy_defeated(at: Vector2, xp: int, room_id: int) -> void:
	GameState.add_xp(xp)
	GameState.register_daily("kills")
	_roll_loot(at, false)
	if room_id < 0 or room_id >= rooms.size():
		return
	var room: Dictionary = rooms[room_id]
	room["enemies_alive"] = maxi(int(room["enemies_alive"]) - 1, 0)
	if int(room["enemies_alive"]) > 0:
		return
	room["cleared"] = true
	GameState.register_daily("rooms")
	_set_room_locked(room, false)
	if room["type"] == "boss":
		boss_defeated = true
		if not stairs.is_empty():
			stairs["revealed"] = true
		GameState.play_cue("boss")
		var boss_label := boss.display_name if is_instance_valid(boss) else "O chefe"
		GameState.loot_message.emit("%s caiu! A recompensa final está disponível." % boss_label)
		_show_floor_summary()
		SaveManager.save_game()
	elif room["type"] == "combat":
		GameState.loot_message.emit("Sala limpa. Portas abertas.")

func _roll_loot(at: Vector2, boss_drop: bool) -> void:
	var item: ItemData = LootGenerator.roll(loot_rng, GameState.player_level, "", boss_drop, GameState.item_sets)
	loot_drops.append({"position": at, "item": item})
	if loot_rng.randf() < (0.6 if not boss_drop else 1.0):
		GameState.add_gold(loot_rng.randi_range(5, 12) if not boss_drop else 120)
	queue_redraw()

func _physics_process(delta: float) -> void:
	toast_cooldown = maxf(toast_cooldown - delta, 0.0)
	RunStats.tick(delta)
	GameState.tick_buffs(delta)
	_update_stairs_prompt()
	if not is_instance_valid(player):
		return
	_update_room_occupancy()
	_collect_key_if_near()
	_auto_collect_loot()
	if Input.is_action_just_pressed("interact"):
		_interact_nearby()

func _collect_key_if_near() -> void:
	if key_pickup.is_empty() or bool(key_pickup["collected"]):
		return
	if player.global_position.distance_to(key_pickup["position"]) > KEY_PICKUP_RADIUS:
		return
	key_pickup["collected"] = true
	GameState.add_key(1)
	queue_redraw()

func _update_room_occupancy() -> void:
	var position := player.global_position
	var found := -1
	for room in rooms:
		var rect: Rect2 = room["rect"]
		if rect.grow(-6.0).has_point(position):
			found = int(room["id"])
			break
	if found == current_room:
		return
	current_room = found
	RunStats.enter_room(found)
	if found < 0:
		return
	var room: Dictionary = rooms[found]
	if not bool(room["visited"]):
		_mark_room_visited(room)
	if int(room["enemies_alive"]) > 0 and not bool(room["locked"]):
		_set_room_locked(room, true)
		GameState.loot_message.emit("As portas se fecharam! Derrote todos os inimigos.")

func _mark_room_visited(room: Dictionary) -> void:
	room["visited"] = true
	var room_id: int = room["id"]
	for corridor in corridors:
		var other := -1
		if int(corridor["a_room"]) == room_id:
			other = int(corridor["b_room"])
		elif int(corridor["b_room"]) == room_id:
			other = int(corridor["a_room"])
		if other >= 0:
			rooms[other]["frontier"] = true
	queue_redraw()

func _interact_nearby() -> void:
	if _near_stairs():
		descend()
		return
	if not key_door.is_empty() and not bool(key_door["open"]):
		if player.global_position.distance_to((key_door["rect"] as Rect2).get_center()) <= KEY_DOOR_REACH:
			if try_open_key_door():
				return
			# Sem chave: não consome a interação; permite desarmar armadilha etc.
	for i in range(altars.size()):
		if bool(altars[i]["used"]):
			continue
		if player.global_position.distance_to(altars[i]["position"]) <= ALTAR_REACH:
			_activate_altar(i)
			return
	for trap in get_tree().get_nodes_in_group("dungeon_traps"):
		if not is_instance_valid(trap):
			continue
		if trap.is_disarmable() and player.global_position.distance_to(trap.global_position) <= 78.0:
			trap.disarm()
			return
	# NPCs próximos: interação por proximidade (Ferreiro etc.).
	var best_npc: Node = null
	var best_npc_distance := 80.0
	for npc in get_tree().get_nodes_in_group("npcs"):
		if not is_instance_valid(npc):
			continue
		var distance: float = player.global_position.distance_to(npc.global_position)
		if distance < best_npc_distance:
			best_npc_distance = distance
			best_npc = npc
	if best_npc != null and best_npc.has_method("interact"):
		best_npc.interact()
		return
	var best_chest := -1
	var best_distance := 72.0
	for i in range(chests.size()):
		if bool(chests[i]["opened"]):
			continue
		var distance: float = player.global_position.distance_to(chests[i]["position"])
		if distance < best_distance:
			best_distance = distance
			best_chest = i
	if best_chest >= 0:
		_open_chest(best_chest)
		return
	_pickup_nearest_loot()

func _open_chest(index: int) -> void:
	var chest: Dictionary = chests[index]
	var kind: String = chest["kind"]
	if kind == "boss_reward" and not boss_defeated:
		GameState.loot_message.emit("Derrote o Guardião Abissal para abrir este baú.")
		return
	chest["opened"] = true
	GameState.play_cue("chest")
	match kind:
		"boss_reward":
			GameState.add_gold(120)
			_roll_loot(chest["position"], true)
			GameState.loot_message.emit("Baú do chefe aberto: +120 ouro e relíquia mítica!")
		"treasure":
			GameState.add_gold(70)
			_roll_loot(chest["position"], false)
			GameState.loot_message.emit("Baú do tesouro: +70 ouro e equipamento.")
		"secret_reward":
			GameState.add_gold(90)
			_roll_loot(chest["position"], true)
			GameState.loot_message.emit("Baú secreto: +90 ouro e uma relíquia rara!")
		_:
			GameState.add_gold(12)
			GameState.loot_message.emit("Baú aberto: +12 ouro.")
	queue_redraw()

## Altar troca vida por um buff temporário do andar (risco real: nunca deixa a 0).
func _activate_altar(index: int) -> bool:
	if index < 0 or index >= altars.size() or bool(altars[index]["used"]):
		return false
	var altar: Dictionary = altars[index]
	var cost := maxi(int(ceil(player.max_health * ALTAR_HEALTH_COST)), 1)
	if player.current_health <= cost:
		GameState.loot_message.emit("Vida insuficiente para pagar o altar (%d)." % cost)
		return false
	if not GameState.apply_buff(str(altar["buff"]), ALTAR_DURATION):
		return false
	altar["used"] = true
	GameState.play_cue("altar")
	player.spend_health(cost)
	var label := str(GameState.BUFFS[altar["buff"]]["label"])
	GameState.loot_message.emit("Altar de %s: -%d de vida, efeito por %.0fs." % [label, cost, ALTAR_DURATION])
	queue_redraw()
	return true

## Coleta automática (filtro de loot) dos drops próximos do jogador.
func _auto_collect_loot() -> void:
	if loot_drops.is_empty():
		return
	var remaining: Array[Dictionary] = []
	for drop in loot_drops:
		var item := drop["item"] as ItemData
		var near: bool = player.global_position.distance_to(drop["position"]) <= AUTO_PICKUP_RADIUS
		if near and GameState.loot_allowed(item) and GameState.add_item(item):
			GameState.register_daily("loot")
			continue
		remaining.append(drop)
	if remaining.size() != loot_drops.size():
		loot_drops = remaining
		queue_redraw()

func _pickup_nearest_loot() -> void:
	var best_index := -1
	var best_distance := 64.0
	for i in range(loot_drops.size()):
		var distance: float = player.global_position.distance_to(loot_drops[i]["position"])
		if distance < best_distance:
			best_distance = distance
			best_index = i
	if best_index >= 0:
		var item := loot_drops[best_index]["item"] as ItemData
		if GameState.add_item(item):
			GameState.register_daily("loot")
			loot_drops.remove_at(best_index)
			queue_redraw()

func _on_player_died() -> void:
	RunStats.register_death()
	GameState.floor_deaths += 1
	Transition.flash(Color("#8d2b3a"), 0.28)
	GameState.play_cue("death")
	var _totals: Dictionary = RunStats.floor_totals()
	var killer := player.last_attacker if is_instance_valid(player) and not player.last_attacker.is_empty() else "causa desconhecida"
	GameState.loot_message.emit("Você caiu para %s... renascendo na entrada da masmorra." % killer)
	GameState.loot_message.emit("Recap: %.1fs, %d kills, %d dano tomado, %d dano causado, %d ouro." % [float(_totals["time"]), int(_totals["kills"]), int(_totals["damage_taken"]), int(_totals["damage_dealt"]), int(_totals["gold"])])
	if is_instance_valid(player):
		player.revive_full()
		player.global_position = rooms[0]["center"] + Vector2(0, 40)
	current_room = 0
	RunStats.enter_room(0)
	queue_redraw()

func _near_stairs() -> bool:
	if not boss_defeated or stairs.is_empty() or not is_instance_valid(player):
		return false
	return player.global_position.distance_to(stairs["position"]) <= STAIRS_REACH

func _update_stairs_prompt() -> void:
	if not _near_stairs() or toast_cooldown > 0.0:
		return
	toast_cooldown = 5.0
	GameState.loot_message.emit("Escadas para o andar %d: pressione F." % (GameState.floor_number + 1))

func elapsed_floor_seconds() -> float:
	return RunStats.floor_time

## Dados da tela de fim de andar (inclui telemetria local do andar).
func get_floor_summary() -> Dictionary:
	var totals: Dictionary = RunStats.floor_totals()
	return {
		"floor": GameState.floor_number,
		"time": elapsed_floor_seconds(),
		"deaths": int(totals["deaths"]),
		"damage_taken": int(totals["damage_taken"]),
		"gold_earned": int(totals["gold"]),
		"xp_earned": int(totals["xp"]),
		"rooms": int(totals["rooms"]),
		"average_room_time": float(totals["average_room_time"]),
		"gold": GameState.gold,
		"xp": GameState.player_xp,
		"level": GameState.player_level,
		"kills": int(totals["kills"]),
		"damage_dealt": int(totals["damage_dealt"]),
		"boss_defeated": boss_defeated,
	}

func telemetry_line() -> String:
	var totals: Dictionary = RunStats.floor_totals()
	return "[TELEMETRIA] andar %d | tempo %.1fs | mortes %d | dano tomado %d | dano dado %d | kills %d | ouro %d | xp %d | salas %d | media %.1fs/sala" % [
		GameState.floor_number, float(totals["time"]), int(totals["deaths"]),
		int(totals["damage_taken"]), int(totals["damage_dealt"]), int(totals["kills"]),
		int(totals["gold"]), int(totals["xp"]),
		int(totals["rooms"]), float(totals["average_room_time"]),
	]

func _show_floor_summary() -> void:
	print(telemetry_line())
	var summary := get_tree().get_first_node_in_group("floor_summary")
	if summary != null and summary.has_method("show_summary"):
		summary.show_summary(get_floor_summary())

func can_descend() -> bool:
	return boss_defeated

## Desce para o próximo andar: sobe a dificuldade, zera buffs e gera outro andar.
func descend() -> bool:
	if not boss_defeated:
		return false
	GameState.floor_number += 1
	GameState.dungeon_seed = 0
	GameState.register_weekly("floors")
	GameState.clear_buffs()
	GameState.set_floor_event("")
	GameState.play_cue("door")
	SaveManager.save_game()
	var summary := get_tree().get_first_node_in_group("floor_summary")
	if summary != null and summary.has_method("hide_summary"):
		summary.hide_summary()
	# Em testes/capturas o mundo é filho de outra cena: não troca de cena.
	if get_tree().current_scene == self:
		Transition.fade_to_scene("res://scenes/main/main.tscn")
	return true

## Revela todas as salas (visitadas + fronteira) para o minimapa (gancho do Guarda).
func reveal_all_rooms() -> void:
	for room in rooms:
		room["visited"] = true
		room["frontier"] = true
	queue_redraw()

func get_minimap_data() -> Dictionary:
	var bounds := Rect2(rooms[0]["rect"])
	for room in rooms:
		bounds = bounds.merge(room["rect"])
	var camera_rotation := 0.0
	if is_instance_valid(player) and is_instance_valid(player.camera):
		camera_rotation = player.camera.global_rotation - PI * 0.5
	return {
		"rooms": rooms,
		"corridors": corridors,
		"player": player.global_position if is_instance_valid(player) else Vector2.ZERO,
		"bounds": bounds,
		"seed": floor_seed,
		"current_room": current_room,
		"boss_defeated": boss_defeated,
		"camera_rotation": camera_rotation,
		"key_door": key_door,
		"key_pickup": key_pickup,
	}

func _on_loot_message(message: String) -> void:
	print("[TEMPESTADE] %s" % message)

## Desenha o selo gótico centralizado na abertura da porta fechada, sem
## deformar a textura: 120×120 sobre a abertura de 120×18, girado 90° nas
## portas laterais. Os vãos da grade deixam o piso aparecer. Retorna false
## quando a textura não existe (o chamador cai no retângulo vermelho antigo).
func _draw_door_seal(rect: Rect2) -> bool:
	if not ResourceLoader.exists(DOOR_SEAL):
		return false
	if _seal_texture == null:
		_seal_texture = load(DOOR_SEAL) as Texture2D
	if _seal_texture == null:
		return false
	var half := DOOR_SEAL_SIZE * 0.5
	var rotation := PI * 0.5 if rect.size.y > rect.size.x else 0.0
	draw_set_transform(rect.get_center(), rotation, Vector2.ONE)
	draw_texture_rect(_seal_texture, Rect2(Vector2(-half, -half), Vector2(DOOR_SEAL_SIZE, DOOR_SEAL_SIZE)), false, Color(1.0, 0.93, 0.93))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true

func _draw() -> void:
	# Quando o piso (TileMapLayer) existe, pula os preenchimentos de sala/corredor.
	if not _has_floor_tiles:
		for corridor in corridors:
			draw_rect(corridor["rect"], Color("#3b352c"))
		for room in rooms:
			var rect: Rect2 = room["rect"]
			draw_rect(rect, Color("#4b4338"))
			draw_rect(rect.grow(-12), Color("#23252b"))
	for room in rooms:
		for wall in room["wall_rects"]:
			draw_rect(wall, Color("#15161a"))
	for door in doors:
		var rect: Rect2 = door["rect"]
		if bool(door["closed"]):
			if not _draw_door_seal(rect):
				draw_rect(rect, Color("#8d2b3a"))
				draw_rect(rect.grow(-3), Color("#e0768a"), false, 2.0)
		else:
			draw_rect(rect, Color("#4d4034"), false, 2.0)
	if not key_door.is_empty():
		var key_rect: Rect2 = key_door["rect"]
		if bool(key_door["open"]):
			draw_rect(key_rect, Color("#a88a4a"), false, 2.0)
		else:
			draw_rect(key_rect, Color("#b08a3c"))
			draw_rect(key_rect.grow(-3), Color("#f2d98a"), false, 2.0)
			var center := key_rect.get_center()
			draw_circle(center, 8.0, Color("#3a2f16"))
			draw_circle(center, 4.0, Color("#f2d98a"))
	for room in rooms:
		var rect: Rect2 = room["rect"]
		var label := ""
		var color := Color("#d7c79c")
		match String(room["type"]):
			"start":
				label = "ENTRADA"
			"boss":
				label = "SANTUÁRIO DO ABISMO"
				color = Color("#e7a0b5")
			"treasure":
				label = "CÂMARA DO TESOURO"
				color = Color("#e8c96a")
			"secret":
				label = "CÂMARA SECRETA"
				color = Color("#b9a0e0")
			_:
				label = "SALA %d" % (int(room["id"]) + 1)
		if bool(room["visited"]):
			draw_string(ThemeDB.fallback_font, rect.position + Vector2(26, 40), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
		if bool(room["cleared"]) and int(room["enemies_total"]) > 0:
			draw_string(ThemeDB.fallback_font, rect.position + Vector2(26, 62), "LIMPA", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7fb08d"))
	for chest in chests:
		if bool(chest["opened"]):
			draw_rect(Rect2(chest["position"] - Vector2(12, 9), Vector2(24, 18)), Color("#40352a"))
			continue
		var chest_color := Color("#a87535")
		if String(chest["kind"]) == "boss_reward":
			chest_color = Color("#8d5470")
		elif String(chest["kind"]) == "treasure":
			chest_color = Color("#c9a34a")
		draw_rect(Rect2(chest["position"] - Vector2(12, 9), Vector2(24, 18)), chest_color)
		draw_line(chest["position"] + Vector2(-12, 0), chest["position"] + Vector2(12, 0), Color("#e4c36a"), 3.0)
	for drop in loot_drops:
		var pos: Vector2 = drop["position"]
		var item := drop["item"] as ItemData
		var color := item.rarity_color() if item != null else Color("#dddddd")
		draw_circle(pos, 8, color)
		draw_circle(pos, 3, Color(0.1, 0.1, 0.12))
	for altar in altars:
		var altar_pos: Vector2 = altar["position"]
		if bool(altar["used"]):
			draw_circle(altar_pos, 14.0, Color("#2b2a33"))
			draw_arc(altar_pos, 14.0, 0.0, TAU, 20, Color("#4a4658"), 2.0)
			continue
		draw_circle(altar_pos, 20.0, Color(0.55, 0.4, 0.85, 0.16))
		draw_arc(altar_pos, 20.0, 0.0, TAU, 24, Color("#a98be0"), 2.0)
		draw_circle(altar_pos, 9.0, Color("#6a4fa0"))
		var label_color := Color("#d8c6ff")
		var buff_label := str(GameState.BUFFS.get(altar["buff"], {}).get("label", "Altar"))
		draw_string(ThemeDB.fallback_font, altar_pos + Vector2(-30, -28), buff_label.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, label_color)
	if not stairs.is_empty():
		var stairs_position: Vector2 = stairs["position"]
		if bool(stairs["revealed"]):
			draw_rect(Rect2(stairs_position - Vector2(26, 16), Vector2(52, 32)), Color("#121319"))
			for i in range(4):
				draw_rect(Rect2(stairs_position - Vector2(22, 12) + Vector2(0, i * 7), Vector2(44, 5)), Color("#6f6250").lightened(0.12 * i))
			draw_string(ThemeDB.fallback_font, stairs_position + Vector2(-46, -24), "DESCER", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f2d98a"))
		else:
			draw_rect(Rect2(stairs_position - Vector2(26, 16), Vector2(52, 32)), Color("#1b1c22"))
			draw_rect(Rect2(stairs_position - Vector2(26, 16), Vector2(52, 32)), Color("#4a4457"), false, 2.0)
	if not key_pickup.is_empty() and not bool(key_pickup["collected"]):
		var key_pos: Vector2 = key_pickup["position"]
		draw_circle(key_pos, 13.0, Color(0.95, 0.82, 0.4, 0.18))
		var points := PackedVector2Array([
			key_pos + Vector2(0, -10), key_pos + Vector2(7, 0),
			key_pos + Vector2(0, 10), key_pos + Vector2(-7, 0),
		])
		draw_colored_polygon(points, Color("#f2d98a"))
		draw_circle(key_pos, 3.0, Color("#7a5a1e"))
