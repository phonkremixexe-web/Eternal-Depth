extends Node

## Corrida automática headless: um bot simples joga a masmorra por N quadros de
## física e imprime a telemetria real do RunStats. Serve de ponte para a sessão
## humana do Marco 0.49: dá números reproduzíveis sem abrir janela.
##
## Uso:
##   godot --headless --path . res://tools/telemetry_run.tscn --fixed-fps 120 \
##     -- --seed=12345 --class=kael --frames=3600
##
## Saída: uma linha [TELEMETRIA-AUTO] e "TELEMETRY RESULT: PASS".

const MAIN_SCENE := "res://scenes/main/main.tscn"
## 60 s de jogo a 60 Hz por padrão.
const DEFAULT_FRAMES := 3600
const MOVE_ACTIONS: Array[String] = ["move_left", "move_right", "move_up", "move_down"]

var world: Node2D
var player: PlayerCharacter
var frames_left := DEFAULT_FRAMES
var running := false
var seed_value := 12345
var class_id := "kael"
## Desvio simples: sem pathfinding, o bot contorna a parede em que travou.
var last_position := Vector2.ZERO
var stuck_frames := 0
var detour_timer := 0.0
var detour_sign := 1.0
## Waypoint atual (porta da sala seguinte ou alvo); a sala é recalculada por posição.
var goal := Vector2.ZERO

func _ready() -> void:
	# Nunca contaminar o save do jogador.
	SaveManager.save_path = "user://telemetry_auto_save.json"
	_parse_args(OS.get_cmdline_user_args())
	GameState.selected_character_id = class_id
	GameState.dungeon_seed = seed_value
	GameState.player_level = 1
	world = load(MAIN_SCENE).instantiate() as Node2D
	add_child(world)
	await get_tree().process_frame
	player = world.player
	if player == null:
		push_error("telemetry_run: jogador ausente em main.tscn")
		get_tree().quit(1)
		return
	player.aim_with_mouse = false
	last_position = player.global_position
	# O mundo já zera o RunStats ao gerar o andar; não zerar de novo aqui
	# (isso perderia a sala inicial registrada por _spawn_player).
	running = true

func _parse_args(args: PackedStringArray) -> void:
	for raw in args:
		var arg := str(raw)
		if arg.begins_with("--seed="):
			seed_value = absi(int(arg.trim_prefix("--seed="))) % 1000000
		elif arg.begins_with("--class="):
			class_id = arg.trim_prefix("--class=")
		elif arg.begins_with("--frames="):
			frames_left = maxi(int(arg.trim_prefix("--frames=")), 60)

func _physics_process(_delta: float) -> void:
	if not running:
		return
	if frames_left <= 0:
		_finish()
		return
	frames_left -= 1
	if not is_instance_valid(player) or player.is_dead:
		return
	_release_move_actions()
	var target := _nearest_enemy()
	if target == null:
		return
	player.aim_point_override = target.global_position
	_update_goal(target)
	var distance_to_goal := player.global_position.distance_to(goal)
	var distance_to_target := player.global_position.distance_to(target.global_position)
	if distance_to_goal > 24.0:
		if detour_timer > 0.0:
			detour_timer = maxf(detour_timer - _delta, 0.0)
			var side := (goal - player.global_position).normalized().rotated(PI * 0.5 * detour_sign)
			_move_towards(player.global_position + side * 90.0)
		else:
			_move_towards(goal)
		if player.global_position.distance_to(last_position) < 0.4:
			stuck_frames += 1
		else:
			stuck_frames = 0
		last_position = player.global_position
		if stuck_frames > 18:
			detour_timer = 0.7
			detour_sign = -detour_sign
			stuck_frames = 0
	elif distance_to_target <= player.attack_range * 0.72 and player.attack_timer <= 0.0:
		player.try_attack()
	var health_ratio := float(player.current_health) / maxf(float(player.max_health), 1.0)
	if health_ratio < 0.3 and player.dodge_cooldown_timer <= 0.0:
		player.try_dodge(player.global_position - target.global_position)

## Escolhe o waypoint: alvo na mesma sala ou a porta que leva à sala seguinte.
func _update_goal(target: DungeonEnemy) -> void:
	var current_room := _room_at(player.global_position)
	var target_room := _room_at(target.global_position)
	if current_room >= 0 and target_room >= 0 and current_room != target_room:
		goal = _next_door(current_room, target_room)
	elif current_room >= 0 and current_room == target_room:
		goal = target.global_position
	elif goal == Vector2.ZERO:
		goal = target.global_position

## Sala cujo retângulo contém o ponto (-1 nos corredores).
func _room_at(point: Vector2) -> int:
	for index in range(world.rooms.size()):
		if (world.rooms[index]["rect"] as Rect2).grow(8.0).has_point(point):
			return index
	return -1

## Porta da sala atual em direção à sala-alvo, um pouco para dentro da seguinte.
func _next_door(from_room: int, to_room: int) -> Vector2:
	var previous := {from_room: -1}
	var queue: Array[int] = [from_room]
	while not queue.is_empty():
		var room: int = queue.pop_front()
		if room == to_room:
			break
		for corridor in world.corridors:
			if bool(corridor.get("secret", false)):
				continue
			var a := int(corridor["a_room"])
			var b := int(corridor["b_room"])
			var other := b if a == room else (a if b == room else -1)
			if other < 0 or previous.has(other):
				continue
			previous[other] = room
			queue.append(other)
	if not previous.has(to_room):
		return world.rooms[to_room]["center"]
	var step: int = to_room
	while int(previous.get(step, -1)) != from_room and int(previous.get(step, -1)) != -1:
		step = int(previous[step])
	for corridor in world.corridors:
		var a := int(corridor["a_room"])
		var b := int(corridor["b_room"])
		if (a == from_room and b == step) or (b == from_room and a == step):
			var door: Vector2 = corridor["a_door"] if a == from_room else corridor["b_door"]
			var outward: Vector2 = (world.rooms[step]["center"] as Vector2 - world.rooms[from_room]["center"] as Vector2).normalized()
			return door + outward * 70.0
	return world.rooms[step]["center"]

func _nearest_enemy() -> DungeonEnemy:
	var current_room := _room_at(player.global_position)
	var reachable := _reachable_rooms(current_room)
	var best: DungeonEnemy = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as DungeonEnemy
		if enemy == null or enemy.dying:
			continue
		var enemy_room := _room_at(enemy.global_position)
		if current_room >= 0 and enemy_room >= 0 and not reachable.has(enemy_room):
			continue
		var distance := player.global_position.distance_squared_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best

## Índice do corredor da porta trancada (-1 = sem porta trancada).
func _locked_corridor() -> int:
	return int(world.generation.get("locked_door", {}).get("corridor", -1))

## Salas alcançáveis sem a chave (ignora o atalho secreto e a porta trancada).
func _reachable_rooms(from_room: int) -> Dictionary:
	var visited := {from_room: true}
	if from_room < 0:
		return visited
	var locked := _locked_corridor()
	var queue: Array[int] = [from_room]
	while not queue.is_empty():
		var room: int = queue.pop_front()
		for index in range(world.corridors.size()):
			if index == locked:
				continue
			var corridor: Dictionary = world.corridors[index]
			if bool(corridor.get("secret", false)):
				continue
			var a := int(corridor["a_room"])
			var b := int(corridor["b_room"])
			var other := b if a == room else (a if b == room else -1)
			if other < 0 or visited.has(other):
				continue
			visited[other] = true
			queue.append(other)
	return visited

func _move_towards(point: Vector2) -> void:
	var direction := (point - player.global_position).normalized()
	if direction.x > 0.2:
		Input.action_press("move_right")
	elif direction.x < -0.2:
		Input.action_press("move_left")
	if direction.y > 0.2:
		Input.action_press("move_down")
	elif direction.y < -0.2:
		Input.action_press("move_up")

func _release_move_actions() -> void:
	for action in MOVE_ACTIONS:
		if Input.is_action_pressed(action):
			Input.action_release(action)

func _finish() -> void:
	running = false
	_release_move_actions()
	var totals := RunStats.floor_totals()
	var seconds := maxf(float(totals["time"]), 0.001)
	var damage_dealt := int(totals["damage_dealt"])
	print("[TELEMETRIA-AUTO] seed=%d classe=%s andar=%d tempo=%.1fs salas=%d mortes=%d kills=%d dano_dado=%d dano_tomado=%d ouro=%d xp=%d dps=%.1f nivel=%d" % [
		seed_value, class_id, GameState.floor_number, seconds, int(totals["rooms"]),
		int(totals["deaths"]), int(totals["kills"]), damage_dealt, int(totals["damage_taken"]),
		int(totals["gold"]), int(totals["xp"]), float(damage_dealt) / seconds, GameState.player_level,
	])
	print("TELEMETRY RESULT: PASS")
	get_tree().quit(0)
