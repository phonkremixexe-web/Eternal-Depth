extends Node

## Teste headless do núcleo jogável. Roda com:
##   godot --headless --path . res://tools/smoke_test.tscn
## Sai com código 1 se qualquer verificação falhar.

## Piso de verificações: se um erro de script abortar uma etapa, o teste falha
## em vez de passar com menos checks.
const MIN_CHECKS := 611

var failures: Array[String] = []
var checks := 0

func _ready() -> void:
	await _run()

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)
		print("FAIL: ", label)

func _run() -> void:
	# Nunca gravar no save do jogador durante a validação.
	SaveManager.save_path = "user://smoke_test_save.json"
	for stale in [SaveManager.save_path, SaveManager.backup_path()]:
		if FileAccess.file_exists(stale):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(stale))
	_test_generator_determinism()
	_test_floor_puzzles()
	_test_asset_manifest()
	_test_export_presets()
	_test_telemetry_counters()
	_test_fx_director()
	_test_audio_streams()
	_test_lote2_infrastructure()
	_test_npc_interact()
	_test_ferreiro_shop()
	_test_npc_shop_choice()
	_test_sprite_ids()
	await _test_props_and_transition()
	_test_floor_painter()
	_test_directional_sprites()
	await _test_playable_world()
	_test_excellence()
	_test_floor_events()
	_test_daily_tasks()
	_test_skills_and_status()
	_test_weekly_and_recipes()
	_test_save_versioning()
	_test_credits_ui()
	for stale in [SaveManager.save_path, SaveManager.backup_path()]:
		if FileAccess.file_exists(stale):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(stale))
	SaveManager.save_path = SaveManager.SAVE_PATH
	check(checks >= MIN_CHECKS, "todas as etapas rodaram (%d de %d verificações)" % [checks + 1, MIN_CHECKS])
	AudioDirector.stop_all()
	print("CHECKS: %d  FAILURES: %d" % [checks, failures.size()])
	if failures.is_empty():
		print("SMOKE RESULT: PASS")
		get_tree().quit(0)
	else:
		print("SMOKE RESULT: FAIL")
		for failure in failures:
			print(" - ", failure)
		get_tree().quit(1)

## Build exportável: preset Windows válido e script de exportação presentes.
func _test_export_presets() -> void:
	check(FileAccess.file_exists("res://export_presets.cfg"), "export_presets.cfg existe")
	var config := ConfigFile.new()
	var err := config.load("res://export_presets.cfg")
	check(err == OK, "export_presets.cfg é um ConfigFile válido")
	if err != OK:
		return
	check(str(config.get_value("preset.0", "name", "")) == "Windows Desktop", "preset Windows Desktop nomeado")
	check(str(config.get_value("preset.0", "platform", "")) == "Windows Desktop", "preset aponta para a plataforma Windows")
	check(str(config.get_value("preset.0", "export_path", "")).begins_with("build/"), "preset exporta para build/")
	check(FileAccess.file_exists("res://tools/export_build.sh"), "script de exportação presente")

## Telemetria automática headless: contadores novos do RunStats.
func _test_telemetry_counters() -> void:
	check(FileAccess.file_exists("res://tools/telemetry_run.tscn") and FileAccess.file_exists("res://tools/telemetry_run.gd"), "runner de telemetria headless presente")
	RunStats.begin_floor()
	RunStats.register_kill()
	RunStats.register_kill()
	RunStats.register_damage_dealt(25)
	GameState.report_damage(7)
	RunStats.tick(2.0)
	var totals: Dictionary = RunStats.floor_totals()
	check(int(totals["kills"]) == 2, "telemetria conta abates")
	check(int(totals["damage_dealt"]) == 25, "telemetria conta dano causado")
	check(int(totals["damage_taken"]) == 7, "telemetria mantém o dano tomado")
	check(is_equal_approx(float(totals["time"]), 2.0), "telemetria acumula tempo")
	RunStats.begin_floor()

## Dois nós da árvore compartilham o nível pedido (escolha 1 de 2).
func _nodes_share_level(nodes: Array, level: int) -> bool:
	var count := 0
	for node in nodes:
		if int(node["level"]) == level:
			count += 1
	return count >= 2

## Segundo chefe: números próprios e ataques de arremetida/salva.
func _test_boss_variants(world: Node) -> void:
	var balance := BalanceData.load_default()
	var guardian := balance.boss_stats(2)
	var reaver := balance.boss_stats(2, "reaver")
	check(not reaver.is_empty(), "segundo chefe tem números no balanceamento")
	check(str(reaver.get("name", "")) != str(guardian.get("name", "")), "segundo chefe tem nome próprio")
	check(float(reaver.get("speed", 0.0)) > float(guardian.get("speed", 0.0)), "segundo chefe é mais rápido")
	var enemy := DungeonEnemy.new()
	world.add_child(enemy)
	enemy.configure_boss_kind("reaver")
	enemy.is_boss = true
	enemy.target = world.player
	enemy.max_health = 300
	enemy.current_health = 300
	enemy.boss_phase = 2
	check(enemy.boss_kind_label() == "CEIFADORA", "placa do segundo chefe tem nome curto")
	enemy._start_reaver_attack(260.0)
	check(enemy.boss_action in ["charge", "volley"], "segundo chefe escolhe entre arremetida e salva")
	enemy.boss_action = "volley"
	enemy.boss_action_timer = 0.0
	var before := _count_projectiles(world)
	enemy._resolve_boss_action()
	check(_count_projectiles(world) >= before + 3, "salva do segundo chefe dispara três projéteis")
	enemy.queue_free()

func _test_generator_determinism() -> void:
	var generator := DungeonGenerator.new()
	var first := generator.generate(424242)
	var second := DungeonGenerator.new().generate(424242)
	var third := DungeonGenerator.new().generate(999)
	check(first["rooms"].size() >= DungeonGenerator.MIN_ROOMS and first["rooms"].size() <= DungeonGenerator.MAX_ROOMS, "número de salas dentro do intervalo")
	check(first["rooms"].size() == second["rooms"].size(), "mesma semente gera a mesma contagem de salas")
	var same := true
	for i in range(first["rooms"].size()):
		if first["rooms"][i]["center"] != second["rooms"][i]["center"]:
			same = false
	check(same, "mesma semente gera os mesmos centros")
	check(third["rooms"].size() != first["rooms"].size() or third["rooms"][0]["center"] != first["rooms"][0]["center"] or third["links"] != first["links"], "sementes diferentes geram andares diferentes")
	check(_graph_is_connected(first), "grafo conectado a partir da entrada")
	check(_rooms_do_not_overlap(first["rooms"]), "salas não se sobrepõem")
	check(_corridors_between_rooms(first), "corredores ligam portas opostas")

## Chaves, sala secreta e altares: layout reproduzível e sempre resolvível.
func _test_floor_puzzles() -> void:
	for seed_value in [424242, 479921, 777]:
		var data := DungeonGenerator.new().generate(seed_value)
		var rooms: Array = data["rooms"]
		var corridors: Array = data["corridors"]
		var locked: Dictionary = data["locked_door"]
		check(not locked.is_empty(), "porta com chave existe (seed %d)" % seed_value)
		if locked.is_empty():
			continue
		var secret_id := -1
		for room in rooms:
			if String(room["type"]) == "secret":
				secret_id = int(room["id"])
		check(secret_id >= 0, "andar tem câmara secreta (seed %d)" % seed_value)
		if secret_id < 0:
			continue
		check(_link_count(corridors, secret_id) == 1, "câmara secreta é um beco sem saída")
		var secret_corridor := _corridor_of(corridors, secret_id)
		var secret_link_open := false
		if secret_corridor >= 0:
			secret_link_open = bool(corridors[secret_corridor].get("secret", false))
		check(secret_link_open, "acesso à câmara é o corredor secreto")
		check(not _reachable_rooms(corridors, -1, true).has(secret_id), "câmara secreta fica fora do caminho principal")
		check(_reachable_rooms(corridors, -1, false).has(secret_id), "câmara secreta é alcançável quebrando a parede")
		# A chave precisa estar do lado de cá da porta trancada.
		var blocked := int(locked["corridor"])
		var reachable := _reachable_rooms(corridors, blocked, false)
		check(reachable.has(int(locked["key_room"])), "chave alcançável sem a porta (seed %d)" % seed_value)
		check(not reachable.has(int(locked["room"])), "sala trancada inalcançável sem a chave (seed %d)" % seed_value)
		check(not bool(corridors[blocked].get("secret", false)), "porta trancada não é o atalho secreto")
		var rejoin := _reachable_rooms(corridors, -1, false)
		check(rejoin.has(int(locked["room"])), "sala trancada alcançável com a chave (seed %d)" % seed_value)

func _link_count(corridors: Array, room_id: int) -> int:
	var count := 0
	for corridor in corridors:
		if int(corridor["a_room"]) == room_id or int(corridor["b_room"]) == room_id:
			count += 1
	return count

func _corridor_of(corridors: Array, room_id: int) -> int:
	for i in range(corridors.size()):
		if int(corridors[i]["a_room"]) == room_id or int(corridors[i]["b_room"]) == room_id:
			return i
	return -1

func _reachable_rooms(corridors: Array, blocked_index: int, ignore_secret: bool) -> Dictionary:
	var adjacency: Dictionary = {0: []}
	for i in range(corridors.size()):
		if i == blocked_index:
			continue
		if ignore_secret and bool(corridors[i].get("secret", false)):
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

func _graph_is_connected(data: Dictionary) -> bool:
	var adjacency: Dictionary = {}
	for room in data["rooms"]:
		adjacency[int(room["id"])] = []
	for link in data["links"]:
		adjacency[link.x].append(link.y)
		adjacency[link.y].append(link.x)
	var visited: Dictionary = {0: true}
	var queue: Array[int] = [0]
	while not queue.is_empty():
		var current: int = queue.pop_front()
		for neighbour in adjacency[current]:
			if not visited.has(neighbour):
				visited[neighbour] = true
				queue.append(neighbour)
	return visited.size() == data["rooms"].size()

func _rooms_do_not_overlap(rooms: Array) -> bool:
	for i in range(rooms.size()):
		for j in range(i + 1, rooms.size()):
			var a: Rect2 = rooms[i]["rect"]
			var b: Rect2 = rooms[j]["rect"]
			if a.intersects(b):
				return false
	return true

func _corridors_between_rooms(data: Dictionary) -> bool:
	var rooms: Array = data["rooms"]
	for corridor in data["corridors"]:
		if corridor["a_room"] == corridor["b_room"]:
			return false
		var a_door: Vector2 = corridor["a_door"]
		var b_door: Vector2 = corridor["b_door"]
		var rect: Rect2 = corridor["rect"]
		if not rect.has_point(a_door) and not rect.grow(1.0).has_point(a_door):
			return false
		if not rect.grow(1.0).has_point(b_door):
			return false
		if a_door.distance_to(b_door) <= 0.0:
			return false
	return true

func _generate_sheet(path: String, frames: int) -> void:
	const CELL := 32
	var image := Image.create_empty(CELL * frames, CELL * 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for row in range(8):
		for column in range(frames):
			var color := Color.from_hsv(float(row) / 8.0, 0.55, 0.85, 1.0)
			var origin := Vector2i(column * CELL, row * CELL)
			image.fill_rect(Rect2i(origin + Vector2i(6, 4), Vector2i(20, 26)), color)
			image.fill_rect(Rect2i(origin + Vector2i(10, 8), Vector2i(12, 8)), color.lightened(0.3))
	image.save_png(ProjectSettings.globalize_path(path))

func _test_directional_sprites() -> void:
	var folder := "user://sprite_test"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	_generate_sheet(folder.path_join("Idle.png"), 4)
	_generate_sheet(folder.path_join("Walk.png"), 6)
	_generate_sheet(folder.path_join("Attack1.png"), 5)
	var config := CharacterSpriteSet.new()
	config.folder = folder
	config.target_height = 46.0
	var sprite := DirectionalSprite.new()
	add_child(sprite)
	check(sprite.apply(config), "sprites 8 direções carregam de uma pasta")
	check(sprite.sprite_frames.has_animation("walk_e"), "animação por direção criada")
	check(sprite.sprite_frames.get_frame_count("walk_e") == 6, "frames por direção corretos")
	check(sprite.sprite_frames.get_frame_count("idle_s") == 4, "idle tem os frames da folha")
	sprite.play_state("walk", Vector2.RIGHT)
	check(sprite.animation == "walk_e", "direção leste seleciona walk_e")
	sprite.play_state("walk", Vector2.DOWN)
	check(sprite.animation == "walk_s", "direção sul seleciona walk_s")
	check(DirectionalSprite.direction_sector(Vector2(-1, -1)) == 3, "noroeste mapeado para índice 3")
	check(DirectionalSprite.direction_sector(Vector2(0, 1)) == 0, "sul mapeado para índice 0")
	# Ordem real das linhas dos packs: leste, sudeste, sul, sudoeste, oeste, noroeste, norte, nordeste.
	check(config.row_directions.size() == 8 and CharacterSpriteSet.sector_names().size() == 8, "oito linhas e oito setores")
	var east_frame := sprite.sprite_frames.get_frame_texture("walk_e", 0) as AtlasTexture
	var south_frame := sprite.sprite_frames.get_frame_texture("walk_s", 0) as AtlasTexture
	var north_frame := sprite.sprite_frames.get_frame_texture("walk_n", 0) as AtlasTexture
	var west_frame := sprite.sprite_frames.get_frame_texture("walk_w", 0) as AtlasTexture
	check(east_frame != null and east_frame.region.position.y == 0.0, "leste usa a linha 0 da folha")
	check(south_frame != null and south_frame.region.position.y == 64.0, "sul usa a linha 2 da folha")
	check(west_frame != null and west_frame.region.position.y == 128.0, "oeste usa a linha 4 da folha")
	check(north_frame != null and north_frame.region.position.y == 192.0, "norte usa a linha 6 da folha")
	sprite.queue_free()

	var player_scene: PackedScene = load("res://scenes/player/player.tscn")
	var test_player: PlayerCharacter = player_scene.instantiate()
	add_child(test_player)
	check(test_player.visual.apply(config), "jogador usa sprite 8 direções quando a pasta existe")
	test_player.queue_free()

	var enemy_scene: PackedScene = load("res://scenes/enemies/enemy.tscn")
	var test_enemy: DungeonEnemy = enemy_scene.instantiate()
	add_child(test_enemy)
	test_enemy.setup_visual(folder, 44.0)
	check(test_enemy.visual.active, "inimigo usa sprite 8 direções quando a pasta existe")
	test_enemy.queue_free()

	# --- Arte real do projeto (packs importados em assets/characters) ---
	var hero_config := CharacterSpriteSet.new()
	hero_config.folder = "res://assets/characters/hero"
	hero_config.target_height = 58.0
	var hero_sprite := DirectionalSprite.new()
	add_child(hero_sprite)
	var hero_loaded := hero_sprite.apply(hero_config)
	check(hero_loaded, "folha real do herói (knight HD) carrega")
	if hero_loaded:
		check(hero_sprite.sprite_frames.has_animation("attack_se"), "herói tem ataque por direção")
		check(hero_sprite.sprite_frames.has_animation("die_n"), "herói tem animação de morte")
		check(hero_sprite.sprite_frames.has_animation("roll_se"), "herói tem animação de rolamento")
		check(hero_sprite.sprite_frames.has_animation("block_n"), "herói tem animação de bloqueio")
		check(hero_sprite.sprite_frames.get_frame_count("idle_s") == 15, "idle do herói tem 15 frames")
		check(hero_sprite.scale.x > 0.4 and hero_sprite.scale.x < 1.6, "escala do herói coerente com a altura alvo")
		check(hero_sprite.content_size.y > 40.0 and hero_sprite.content_size.y < 90.0, "altura medida do herói dentro do frame")
		# Regressão: o offset local é multiplicado pela escala do nó, então o pé deve cair na origem.
		var hero_texture := load("res://assets/characters/hero/Idle.png") as Texture2D
		var hero_frame_size := DirectionalSprite.infer_frame_size(hero_texture, 8)
		var hero_bbox := DirectionalSprite.measure_content(hero_texture, hero_frame_size, 0, 0)
		check(is_equal_approx(hero_sprite.offset.y, -(hero_bbox.end.y - hero_frame_size.y * 0.5)), "pivô do herói ancorado nos pés")
		check(is_equal_approx(hero_sprite.scale.y * hero_bbox.size.y, hero_config.target_height), "altura final do herói igual à alvo")
	hero_sprite.queue_free()

	var defeated_enemy: DungeonEnemy = load("res://scenes/enemies/enemy.tscn").instantiate()
	add_child(defeated_enemy)
	defeated_enemy.setup_visual("res://assets/characters/enemies/1_thug", 44.0)
	check(defeated_enemy.visual.active, "vilão usa a folha do thug")
	defeated_enemy.take_damage(999999)
	check(defeated_enemy.dying and is_instance_valid(defeated_enemy), "morte toca animação antes de liberar o vilão")
	check(not defeated_enemy.is_in_group("enemies"), "vilão morto sai do grupo de combate")
	await get_tree().create_timer(1.4).timeout
	check(not is_instance_valid(defeated_enemy), "vilão liberado após a animação de morte")

	var missing := CharacterSpriteSet.new()
	missing.folder = "res://assets/characters/pasta_inexistente"
	var fallback := DirectionalSprite.new()
	add_child(fallback)
	check(not fallback.apply(missing) and not fallback.active, "sem sprites o placeholder continua")
	fallback.queue_free()
	await get_tree().process_frame

func _test_playable_world() -> void:
	# Semente fixa: o teste não pode depender do save nem do andar sorteado.
	GameState.dungeon_seed = 479921
	var scene: PackedScene = load("res://scenes/main/main.tscn")
	check(scene != null, "main.tscn carrega")
	if scene == null:
		return
	var main: Node = scene.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().physics_frame
	var world: Node2D = main
	var rooms: Array = world.rooms
	var should_have_boss := false
	for room in rooms:
		if String(room["type"]) == "boss":
			should_have_boss = true
	check(should_have_boss, "andar possui sala de chefe")
	check(rooms.size() >= DungeonGenerator.MIN_ROOMS, "andar possui salas de combate")
	check(world.player != null, "jogador instanciado")
	check(world.player.visual.active, "jogador renderiza o knight importado")
	check(world.player.selected_class != null and world.player.selected_class.class_id == GameState.selected_character_id, "jogador carrega a classe escolhida")
	var selected_class_before := GameState.selected_character_id
	var runtime_class_health: Array[int] = []
	var runtime_class_damage: Array[int] = []
	var runtime_attack_ranges: Array[float] = []
	for class_path in [
		"res://resources/characters/kael.tres",
		"res://resources/characters/lyra.tres",
		"res://resources/characters/eldrin.tres",
		"res://resources/characters/ragnor.tres",
	]:
		var class_data := load(class_path) as CharacterClassData
		if class_data == null:
			continue
		world.player.configure_class(class_data)
		runtime_class_health.append(world.player.max_health)
		runtime_class_damage.append(world.player.attack_damage)
		runtime_attack_ranges.append(world.player.attack_range)
		if class_data.class_id == "kael":
			var kael_frames: SpriteFrames = world.player.visual.sprite_frames
			var kael_directions_ok := kael_frames != null
			for direction in ["s", "n", "e", "w", "sw", "nw", "ne", "se"]:
				kael_directions_ok = kael_directions_ok and kael_frames.has_animation("idle_%s" % direction)
			if kael_directions_ok:
				kael_directions_ok = (
					kael_frames.get_frame_texture("idle_s", 0).resource_path.ends_with("kael_sul.png")
					and kael_frames.get_frame_texture("idle_n", 0).resource_path.ends_with("kael_norte.png")
					and kael_frames.get_frame_texture("idle_e", 0).resource_path.ends_with("kael_leste.png")
					and kael_frames.get_frame_texture("idle_w", 0).resource_path.ends_with("kael_oeste.png")
					and kael_frames.get_frame_texture("idle_sw", 0).resource_path.ends_with("kael_sul.png")
				)
			check(kael_directions_ok, "Kael usa os quatro PNGs direcionais HD e fallback diagonal")
			var kael_world_position: Vector2 = world.player.global_position
			world.player.visual.apply_still_walk_motion(Vector2.RIGHT, PI / 2.0, true)
			var kael_walk_motion_ok: bool = (
				world.player.visual.position.y < 0.0
				and absf(world.player.visual.rotation) <= deg_to_rad(5.0) + 0.0001
			)
			check(kael_walk_motion_ok, "Kael aplica bob e inclinação limitados a 5 graus ao caminhar")
			world.player.visual.apply_still_walk_motion(Vector2.RIGHT, PI / 2.0, false)
			check(
				world.player.visual.position == Vector2.ZERO
				and is_zero_approx(world.player.visual.rotation)
				and world.player.global_position == kael_world_position,
				"idle do Kael retorna ao repouso sem alterar posição real"
			)
		check(world.player._class_skill_ids()[0] == class_data.starting_skill_ids[0],
			"%s aplica sua habilidade na tecla 1" % class_data.class_id)
	check(runtime_class_health.size() == 4 and runtime_class_health[0] != runtime_class_health[1]
		and runtime_class_health[1] != runtime_class_health[2] and runtime_class_health[2] != runtime_class_health[3],
		"configuração real do jogador mantém vida distinta por classe")
	check(runtime_class_damage.size() == 4 and runtime_class_damage[0] != runtime_class_damage[1]
		and runtime_class_damage[1] != runtime_class_damage[2] and runtime_class_damage[2] != runtime_class_damage[3],
		"configuração real do jogador mantém dano distinto por classe")
	check(runtime_attack_ranges.size() == 4 and runtime_attack_ranges[0] != runtime_attack_ranges[1]
		and runtime_attack_ranges[1] != runtime_attack_ranges[2] and runtime_attack_ranges[2] != runtime_attack_ranges[3],
		"configuração real do jogador aplica alcance básico por classe")
	var restore_path := "res://resources/characters/%s.tres" % selected_class_before
	var restore_class := load(restore_path) as CharacterClassData
	if restore_class != null:
		world.player.configure_class(restore_class)
	await get_tree().process_frame
	var hud: CanvasLayer = world.get_node_or_null("HUD") as CanvasLayer
	check(hud != null and hud.class_label != null and "Kael" in hud.class_label.text, "HUD mostra a identidade da classe")
	check(hud != null and hud.info_label is RichTextLabel and hud.skill_label is RichTextLabel,
		"HUD usa RichTextLabel para hierarquia e destaque das informações")
	var class_select_scene: PackedScene = load("res://scenes/ui/character_select.tscn")
	check(class_select_scene != null, "seletor de personagem carrega")
	if class_select_scene != null:
		var selection_ui := class_select_scene.instantiate()
		add_child(selection_ui)
		await get_tree().process_frame
		check(selection_ui.story_label is RichTextLabel, "seletor usa RichTextLabel para descrição da classe")
		check(selection_ui.portrait_image.visible and selection_ui.portrait_image.texture != null,
			"seletor mostra o retrato HD do Kael")
		var selection_text: String = selection_ui.story_label.get_parsed_text()
		check("VIDA 155" in selection_text and "ATAQUE BÁSICO" in selection_text,
			"seletor apresenta stats e estilo do ataque em texto legível")
		selection_ui.queue_free()
		await get_tree().process_frame
	check(world.enemy_sprite_folders.size() >= 2, "pastas de vilões descobertas")
	check(world.doors.size() >= rooms.size(), "portas construídas para as conexões")
	check((world.player.collision_mask & 4) != 0, "jogador colide com paredes")
	check(rooms[0]["rect"].has_point(world.player.global_position), "jogador começa na sala de entrada")

	var enemy_nodes := world.get_tree().get_nodes_in_group("enemies")
	check(enemy_nodes.size() > 0, "inimigos populados")
	check(not GameState.bestiary.is_empty(), "bestiário registra inimigos descobertos")
	var enemies_inside_rooms := true
	for enemy in enemy_nodes:
		var room_id := int(enemy.get_meta("room_index", -1))
		if room_id < 0 or not (rooms[room_id]["rect"] as Rect2).grow(4.0).has_point(enemy.global_position):
			enemies_inside_rooms = false
	check(enemies_inside_rooms, "inimigos nascem dentro da própria sala")

	# --- Bestiário: abate incrementa e sobrevive ao save/load ---
	var first_enemy = enemy_nodes[0]
	var bestiary_key := str(first_enemy.bestiary_id)
	if bestiary_key.is_empty():
		bestiary_key = str(first_enemy.display_name)
	var kills_before := int(GameState.bestiary.get(bestiary_key, {}).get("kills", 0))
	first_enemy.take_damage(999999)
	await get_tree().process_frame
	await get_tree().physics_frame
	var kills_after := int(GameState.bestiary.get(bestiary_key, {}).get("kills", 0))
	check(kills_after == kills_before + 1, "abater inimigo incrementa bestiário (%d -> %d)" % [kills_before, kills_after])
	check(SaveManager.save_game(), "save com bestiário")
	var saved_kills := int(GameState.bestiary.get(bestiary_key, {}).get("kills", 0))
	GameState.bestiary.clear()
	check(SaveManager.load_game(), "load com bestiário")
	check(int(GameState.bestiary.get(bestiary_key, {}).get("kills", 0)) == saved_kills, "abates do bestiário sobrevivem ao save/load")

	# --- Portas trancam ao entrar e abrem ao limpar ---
	var combat_room_id := -1
	for room in rooms:
		if String(room["type"]) == "combat" and int(room["enemies_alive"]) > 0:
			combat_room_id = int(room["id"])
			break
	check(combat_room_id >= 0, "existe sala de combate com inimigos")
	if combat_room_id >= 0:
		world.player.global_position = rooms[combat_room_id]["center"]
		await get_tree().physics_frame
		await get_tree().physics_frame
		check(bool(rooms[combat_room_id]["locked"]), "sala tranca ao entrar")
		check(_room_doors_closed(world, combat_room_id), "portas fecham quando trancadas")
		for enemy in world.get_tree().get_nodes_in_group("enemies"):
			if int(enemy.get_meta("room_index", -1)) == combat_room_id:
				enemy.take_damage(999999)
		await get_tree().physics_frame
		await get_tree().physics_frame
		check(not bool(rooms[combat_room_id]["locked"]), "sala destranca ao limpar")
		check(not _room_doors_closed(world, combat_room_id), "portas abrem ao limpar")

	# --- Baú e ouro ---
	var gold_before: int = GameState.gold
	var chest_index := -1
	for i in range(world.chests.size()):
		if String(world.chests[i]["kind"]) == "normal":
			chest_index = i
			break
	if chest_index >= 0:
		world._open_chest(chest_index)
		check(bool(world.chests[chest_index]["opened"]), "baú abre")
		check(GameState.gold > gold_before, "baú concede ouro")
	else:
		check(false, "andar possui baú comum")

	# --- Armadilha com telegraph ---
	var trap = load("res://scripts/world/dungeon_trap.gd").new()
	world.add_child(trap)
	trap.player = world.player
	trap.trigger_radius = 70.0
	trap.arm_time = 0.15
	trap.cooldown_time = 0.2
	trap.global_position = world.player.global_position + Vector2(12, 0)
	world.player.invulnerable_time = 0.0
	var health_before: int = world.player.current_health
	for i in range(8):
		await get_tree().physics_frame
	check(trap.state != 0, "armadilha arma com o jogador próximo")
	for i in range(30):
		await get_tree().physics_frame
	check(world.player.current_health < health_before, "armadilha causa dano depois do telegraph")
	check(not trap.is_disarmable() or trap.state == 2, "armadilha entra em recarga depois de disparar")

	# --- Chefe: fases e ataque telegrafado ---
	var boss: DungeonEnemy = world.boss
	check(boss != null and boss.is_boss, "chefe instanciado")
	if boss != null:
		check(boss.visual.active, "chefe usa a folha do survivor")
		check(world._boss_sprite_folder().ends_with("2_survivor"), "última pasta vira o chefe")
	if boss != null:
		boss.take_damage(int(boss.max_health * 0.4))
		await get_tree().process_frame
		check(boss.boss_phase == 2, "chefe muda para fase 2 em 60% de vida")
		boss.take_damage(int(boss.max_health * 0.4))
		await get_tree().process_frame
		check(boss.boss_phase == 3, "chefe muda para fase 3 em 20% de vida")
		boss._start_boss_attack(120.0)
		check(boss.boss_action != "", "chefe inicia ataque telegrafado")
		for i in range(90):
			await get_tree().physics_frame
		check(boss.boss_action == "", "ataque do chefe resolve após o telegraph")
		check(boss.boss_kind == "guardian", "primeiro andar traz o Guardião")
		_test_boss_variants(world)

	# --- Ataque corpo a corpo: impacto atrasado e só à frente ---
	world.player.global_position = rooms[0]["center"]
	world.player.facing = Vector2.DOWN
	var dummy: DungeonEnemy = world._spawn_enemy(world.player.global_position + Vector2(0, 46), 0)
	var behind: DungeonEnemy = world._spawn_enemy(world.player.global_position + Vector2(0, -46), 0)
	await get_tree().physics_frame
	var dummy_health: int = dummy.current_health
	var behind_health: int = behind.current_health
	var feedback_before: Dictionary = {}
	for node in world.get_tree().get_nodes_in_group("hit_feedback"):
		feedback_before[node] = true
	world.player.attack_timer = 0.0
	world.player.try_attack()
	check(dummy.current_health == dummy_health, "dano só sai no quadro de impacto")
	for i in range(int(world.player.attack_windup * 60.0) + 8):
		await get_tree().physics_frame
	check(dummy.current_health < dummy_health, "ataque básico causa dano no inimigo à frente")
	check(behind.current_health == behind_health, "ataque não acerta inimigo atrás")
	check(Fx.request_count("slash_arc") > 0, "golpe solicita o VFX do arco")
	check(Fx.request_count("hit_spark") > 0, "dano no inimigo solicita o VFX de impacto")
	var fresh_feedback := false
	for node in world.get_tree().get_nodes_in_group("hit_feedback"):
		if not feedback_before.has(node):
			fresh_feedback = true
	check(fresh_feedback, "impacto cria número de dano")
	dummy.take_damage(999999)
	behind.take_damage(999999)
	await get_tree().physics_frame

	# --- Mira pelo mouse: direção, animação e golpe seguem o cursor ---
	world.player.global_position = rooms[0]["center"]
	world.player.current_health = world.player.max_health
	world.player.is_dead = false
	world.player.aim_with_mouse = true
	var aim_enemy: DungeonEnemy = world._spawn_enemy(world.player.global_position + Vector2(-46, 0), 0)
	await get_tree().physics_frame
	world.player.facing = Vector2.RIGHT
	world.player.aim_point_override = aim_enemy.global_position
	await get_tree().physics_frame
	check(world.player.facing.x < -0.9, "cursor vira o herói para o alvo apontado")
	if world.player.visual != null and world.player.visual.active:
		var aim_screen: Vector2 = world.player.facing.rotated(-world.player.camera.global_rotation)
		check(world.player.visual.current_direction == DirectionalSprite.direction_sector(aim_screen), "animação da direção acompanha a mira")
	else:
		check(true, "animação da direção acompanha a mira (sem sprites, direção verificada acima)")
	Input.action_press("move_right")
	await get_tree().physics_frame
	Input.action_release("move_right")
	check(world.player.facing.x < -0.9, "andar não sobrescreve a mira do mouse")
	var aim_health: int = aim_enemy.current_health
	world.player.attack_timer = 0.0
	world.player.try_attack()
	for i in range(int(world.player.attack_windup * 60.0) + 8):
		await get_tree().physics_frame
	check(aim_enemy.current_health < aim_health, "ataque acerta o alvo do cursor, mesmo atrás do movimento")
	check(world.player.aim_direction_from(world.player.global_position + Vector2(0, 60)) == Vector2.DOWN, "aim_direction_from converte ponto do mundo em direção")
	check(world.player.aim_direction_from(world.player.global_position + Vector2(2, 0)) == Vector2.ZERO, "cursor sobre o herói não gera direção")
	world.player.aim_point_override = Vector2.INF
	world.player.aim_with_mouse = false
	aim_enemy.take_damage(999999)
	await get_tree().physics_frame

	# --- Golpe do vilão comum com telegraph ---
	world.player.global_position = rooms[0]["center"]
	world.player.current_health = world.player.max_health
	world.player.invulnerable_time = 0.0
	world.player.is_dead = false
	var striker: DungeonEnemy = world._spawn_enemy(world.player.global_position + Vector2(20, 0), 0)
	await get_tree().physics_frame
	var health_before_strike: int = world.player.current_health
	check(striker.chaser_windup > 0.0, "vilão arma o golpe antes de ferir")
	check(world.player.current_health == health_before_strike, "vilão não fere no mesmo quadro")
	for i in range(30):
		await get_tree().physics_frame
	check(world.player.current_health < health_before_strike, "vilão fere depois do telegraph")
	striker.take_damage(999999)
	await get_tree().physics_frame

	# --- Esquiva: stamina, i-frames e fim do i-frame ---
	world.player.global_position = rooms[0]["center"]
	world.player.current_health = world.player.max_health
	world.player.invulnerable_time = 0.0
	world.player.dodge_cooldown_timer = 0.0
	world.player._set_stamina(world.player.max_stamina)
	var stamina_full: float = world.player.stamina
	check(world.player.try_dodge(Vector2.RIGHT), "esquiva inicia com stamina cheia")
	check(world.player.is_dodging and world.player.dodge_invulnerable, "esquiva concede i-frames")
	check(world.player.stamina < stamina_full, "esquiva consome stamina")
	world.player.take_damage(30)
	check(world.player.current_health == world.player.max_health, "i-frames da esquiva ignoram o dano")
	check(not world.player.try_dodge(Vector2.LEFT), "esquiva não pode ser repetida em sequência")
	for i in range(int((world.player.dodge_duration + 0.12) * 60.0)):
		await get_tree().physics_frame
	check(not world.player.is_dodging, "esquiva termina depois do tempo")
	check(not world.player.dodge_invulnerable, "i-frames acabam com a esquiva")
	world.player.invulnerable_time = 0.0
	var health_before_hit: int = world.player.current_health
	world.player.take_damage(20)
	check(world.player.current_health < health_before_hit, "fora do i-frame o dano volta a valer")
	check(Fx.request_count("hurt_flash") > 0, "dano no herói solicita o VFX de flash")
	world.player.shake(6.0, 0.4)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(world.player.camera.offset.length() > 0.0, "tremor desloca a câmera no impacto")
	world.player.shake_time = 0.0
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(world.player.camera.offset == Vector2.ZERO, "câmera volta ao centro quando o tremor acaba")

	# --- Bloqueio: reduz dano e gasta stamina ---
	world.player.invulnerable_time = 0.0
	world.player.current_health = world.player.max_health
	world.player._set_stamina(60.0)
	world.player.is_blocking = true
	var health_before_block: int = world.player.current_health
	world.player.take_damage(40)
	var blocked_damage: int = health_before_block - world.player.current_health
	check(blocked_damage > 0 and blocked_damage < 20, "bloqueio reduz o dano em mais da metade")
	check(world.player.stamina < 60.0, "bloqueio consome stamina")

	# --- Regeneração de stamina com atraso ---
	world.player.is_blocking = false
	world.player.spend_stamina(50.0)
	var stamina_after_spend: float = world.player.stamina
	for i in range(int(world.player.stamina_regen_delay * 60.0) + 20):
		await get_tree().physics_frame
	check(world.player.stamina > stamina_after_spend, "stamina regenera depois do atraso")

	# --- Elites e atirador ---
	world.player.global_position = rooms[0]["center"]
	var elite: DungeonEnemy = world._spawn_enemy(rooms[0]["center"] + Vector2(180, 0), 0, 0, true)
	check(elite.is_elite and elite.display_name.begins_with("Elite"), "elite nasce marcado")
	check(elite.max_health == 84 and elite.xp_reward >= 36, "elite tem mais vida e XP")
	elite.queue_free()
	var shooter: DungeonEnemy = world._spawn_enemy(rooms[0]["center"] + Vector2(0, 200), 0, 3)
	check(shooter.is_ranged and shooter.display_name == "Atirador", "arquétipo à distância configurado")
	check(not shooter.is_elite, "atirador comum não é elite")

	# --- Projétil: atinge o alvo e é bloqueado por parede ---
	world.player.invulnerable_time = 0.0
	world.player.current_health = world.player.max_health
	var shot: Projectile = Projectile.spawn(world, world.player.global_position + Vector2(-46, 0), Vector2.RIGHT, 9, Color("#ffb066"), null, world.player)
	check(shot != null, "projétil é criado")
	for i in range(10):
		await get_tree().physics_frame
	check(world.player.current_health < world.player.max_health, "projétil fere o jogador")
	check(not is_instance_valid(shot), "projétil some depois de acertar")
	world.player.current_health = world.player.max_health
	# Parede dedicada: não depender da geometria sorteada do andar.
	var test_wall := StaticBody2D.new()
	test_wall.collision_layer = 4
	test_wall.collision_mask = 0
	var wall_shape := CollisionShape2D.new()
	var wall_rect := RectangleShape2D.new()
	wall_rect.size = Vector2(10, 160)
	wall_shape.shape = wall_rect
	test_wall.add_child(wall_shape)
	test_wall.position = world.player.global_position + Vector2(0, 160)
	world.add_child(test_wall)
	var wall_shot: Projectile = Projectile.spawn(world, world.player.global_position + Vector2(0, 40), Vector2.DOWN, 9, Color("#ffb066"), null, world.player)
	check(wall_shot != null, "projétil de teste criado")
	for i in range(20):
		await get_tree().physics_frame
	check(not is_instance_valid(wall_shot), "projétil para na parede")
	test_wall.queue_free()

	# --- Atirador dispara depois do telegraph ---
	world.player.global_position = rooms[0]["center"]
	for i in range(60):
		await get_tree().physics_frame
		if _count_projectiles(world) > 0:
			break
	check(_count_projectiles(world) > 0, "atirador dispara depois do telegraph")
	shooter.take_damage(999999)
	await get_tree().physics_frame

	# --- Porta com chave ---
	GameState.keys = 0
	check(not world.key_door.is_empty(), "andar atual tem porta trancada")
	if not world.key_door.is_empty():
		var key_collider: CollisionShape2D = world.key_door["collider"]
		check(not key_collider.disabled, "porta trancada bloqueia a passagem")
		check(not world.try_open_key_door(), "porta não abre sem chave")
		check(not bool(world.key_door["open"]), "porta continua fechada sem chave")
		check(not world.key_pickup.is_empty(), "chave do andar existe")
		if not world.key_pickup.is_empty():
			world.player.global_position = world.key_pickup["position"]
			await get_tree().physics_frame
			await get_tree().physics_frame
			check(bool(world.key_pickup["collected"]), "chave é coletada ao chegar perto")
			check(GameState.keys == 1, "chave entra no inventário")
		check(world.try_open_key_door(), "porta abre com chave")
		check(GameState.keys == 0, "chave é consumida pela porta")
		await get_tree().physics_frame
		check(key_collider.disabled, "colisão da porta é desligada ao abrir")

	# --- Parede quebrável e câmara secreta ---
	var secret_room_id := -1
	for room in rooms:
		if String(room["type"]) == "secret":
			secret_room_id = int(room["id"])
	check(secret_room_id >= 0, "andar tem câmara secreta")
	check(world.secret_wall != null and is_instance_valid(world.secret_wall), "parede quebrável construída")
	if world.secret_wall != null:
		var wall_health_before: int = world.secret_wall.health
		world.player.global_position = world.secret_wall.global_position + Vector2(-40, 0)
		world.player.facing = Vector2.RIGHT
		world.player._resolve_attack()
		check(world.secret_wall.health < wall_health_before, "ataque do jogador danifica a parede secreta")
		var wall: BreakableWall = world.secret_wall
		wall.take_damage(999999)
		await get_tree().process_frame
		check(not is_instance_valid(wall), "parede some ao ser quebrada")
		check(bool(rooms[secret_room_id]["frontier"]), "câmara secreta é revelada no mapa")
		var secret_chest := -1
		for i in range(world.chests.size()):
			if String(world.chests[i]["kind"]) == "secret_reward":
				secret_chest = i
		check(secret_chest >= 0, "câmara secreta guarda um baú raro")
		if secret_chest >= 0:
			var secret_gold: int = GameState.gold
			world._open_chest(secret_chest)
			check(GameState.gold > secret_gold, "baú secreto concede recompensa")

	# --- Altar: buff temporário com custo de vida ---
	check(not world.altars.is_empty(), "andar tem ao menos um altar")
	if not world.altars.is_empty():
		var buff_id := str(world.altars[0]["buff"])
		world.player.current_health = world.player.max_health
		var health_before_altar: int = world.player.current_health
		var speed_before_altar: float = world.player.move_speed
		var defense_before_altar: int = world.player.defense_value
		var damage_before_altar: int = world.player.attack_damage
		world.player.global_position = world.altars[0]["position"]
		world._interact_nearby()
		await get_tree().process_frame
		check(bool(world.altars[0]["used"]), "altar é consumido ao interagir")
		check(GameState.active_buffs.has(buff_id), "altar aplica o buff")
		check(world.player.current_health < health_before_altar, "altar cobra vida")
		var buff_applied: bool = world.player.move_speed > speed_before_altar or world.player.defense_value > defense_before_altar or world.player.attack_damage > damage_before_altar
		check(buff_applied, "buff do altar altera os derivados")
		GameState.tick_buffs(1000.0)
		await get_tree().process_frame
		check(GameState.active_buffs.is_empty(), "buff expira com o tempo")
		check(world.player.attack_damage == damage_before_altar and world.player.defense_value == defense_before_altar and is_equal_approx(world.player.move_speed, speed_before_altar), "derivados voltam ao normal depois do buff")
		check(not world._activate_altar(0), "altar usado não pode ser reativado")
		# Sanidade: buffs não vazam para o andar seguinte.
		GameState.apply_buff(buff_id, 60.0)
		GameState.clear_buffs()
		check(GameState.active_buffs.is_empty(), "buffs são limpos ao trocar de andar")

	# --- Progressão: pontos, equipamento e save ---
	var health_before_points: int = world.player.max_health
	GameState.attribute_points = 1
	check(GameState.spend_point("vitality"), "ponto de atributo é gasto")
	await get_tree().process_frame
	check(world.player.max_health > health_before_points, "vitalidade aumenta a vida máxima")
	check(GameState.attribute_points == 0, "ponto consumido")
	var damage_before_gear: int = world.player.attack_damage
	var test_weapon := _make_test_item("Lâmina de Teste", "weapon", ItemData.Rarity.RARE, 14, [["damage", 4]])
	GameState.add_item(test_weapon)
	check(GameState.equip(test_weapon), "arma pode ser equipada")
	await get_tree().process_frame
	check(world.player.attack_damage > damage_before_gear, "arma equipada aumenta o dano")
	check(not GameState.inventory.has(test_weapon) and (GameState.equipment.get("weapon") as ItemData) == test_weapon, "item sai do inventário ao equipar")
	var test_armor := _make_test_item("Couraça de Teste", "armor", ItemData.Rarity.RARE, 10, [["defense", 2]])
	GameState.add_item(test_armor)
	GameState.equip(test_armor)
	var spare_weapon := _make_test_item("Outra Arma", "weapon", ItemData.Rarity.NORMAL, 3, [])
	GameState.add_item(spare_weapon)
	GameState.equip(spare_weapon)
	check(GameState.inventory.has(test_weapon) and not GameState.inventory.has(spare_weapon), "item trocado volta para o inventário")
	check(SaveManager.save_game(), "save com equipamento")
	GameState.equipment.clear()
	world.player.apply_derived()
	check(SaveManager.load_game(), "load com equipamento")
	check(GameState.equipment.has("weapon") and GameState.equipment.has("armor"), "equipamento volta do save")
	check(world.player.attack_damage == int(GameState.derived()["damage"]), "dano do jogador segue os derivados")

	# --- Ficha do personagem: abre pausando, fecha despausando ---
	var sheet: CanvasLayer = world.get_node_or_null("CharacterSheet") as CanvasLayer
	check(sheet != null, "ficha do personagem na cena principal")
	if sheet != null:
		sheet.open()
		check(sheet.visible and get_tree().paused, "ficha abre e pausa o jogo")
		sheet.close()
		check(not sheet.visible and not get_tree().paused, "ficha fecha e despausa")

	# --- Desarme de armadilha ---
	# Isola o cenário: remove armadilhas do andar para não competir com a manual.
	for existing_trap in get_tree().get_nodes_in_group("dungeon_traps"):
		if is_instance_valid(existing_trap):
			existing_trap.queue_free()
	await get_tree().process_frame
	var disarm_trap = load("res://scripts/world/dungeon_trap.gd").new()
	disarm_trap.player = world.player
	disarm_trap.trigger_radius = 52.0
	disarm_trap.position = world.player.global_position + Vector2(72, 0)
	world.add_child(disarm_trap)
	await get_tree().physics_frame
	world._interact_nearby()
	check(disarm_trap.state == 3, "armadilha pode ser desarmada com F")

	# --- Seleção de personagem ---
	var select_scene: PackedScene = load("res://scenes/ui/character_select.tscn")
	var select := select_scene.instantiate()
	add_child(select)
	await get_tree().process_frame
	check(select.character_data.size() == 4, "quatro classes carregadas na seleção")
	check(not select.title_label.text.is_empty(), "seleção exibe o personagem escolhido")
	select.queue_free()
	await get_tree().process_frame

	# --- Morte e renascimento ---
	world.player.invulnerable_time = 0.0
	world.player.take_damage(999999)
	await get_tree().physics_frame
	check(world.player.current_health == world.player.max_health, "jogador renasce com vida cheia")
	check(rooms[0]["rect"].has_point(world.player.global_position), "jogador renasce na entrada")

	# --- Minimapa ---
	var data: Dictionary = world.get_minimap_data()
	check(data.has("rooms") and data.has("player") and data.has("bounds") and data.has("seed"), "dados do minimapa completos")
	check(rooms[0]["visited"], "sala inicial revelada no minimapa")
	var frontier := false
	for room in rooms:
		if bool(room.get("frontier", false)):
			frontier = true
	check(frontier, "fog of war revela fronteira")

	# --- Save roundtrip ---
	var saved_gold: int = GameState.gold
	GameState.gold = 777
	check(SaveManager.save_game(), "save grava arquivo")
	GameState.gold = 1
	check(SaveManager.load_game(), "load lê arquivo")
	check(GameState.gold == 777, "ouro restaurado do save")
	GameState.gold = saved_gold

	# --- Desafio diário: seed determinística do dia ---
	var daily_seed_a := GameState.daily_seed_value()
	var daily_seed_b := GameState.daily_seed_value()
	check(daily_seed_a == daily_seed_b, "seed diária é determinística")
	check(daily_seed_a >= 0 and daily_seed_a < 1000000, "seed diária no intervalo")
	var prior_challenge := GameState.daily_challenge
	GameState.daily_challenge = true
	SaveManager.save_game()
	var daily_main: PackedScene = load("res://scenes/main/main.tscn")
	var daily_instance: Node = daily_main.instantiate()
	add_child(daily_instance)
	await get_tree().process_frame
	await get_tree().physics_frame
	check((daily_instance as Node2D).floor_seed == GameState.daily_seed_value(), "desafio diário usa a seed do dia")
	daily_instance.queue_free()
	await get_tree().process_frame
	GameState.daily_challenge = prior_challenge
	SaveManager.save_game()

	_test_milestone_039(world, main)
	_test_balance_and_telemetry(world, main)
	await _test_items(world, main)
	await _test_keybindings(main)
	main.queue_free()
	await get_tree().process_frame

## Marco 0.39: áudio, pausa/opções e fim de andar.
func _test_milestone_039(world: Node, main: Node) -> void:
	# --- Buses e síntese procedural ---
	check(AudioServer.get_bus_index("SFX") >= 0, "bus SFX existe")
	check(AudioServer.get_bus_index("Music") >= 0, "bus Music existe")
	for cue in ["slash", "hit", "death", "chest", "door", "trap", "altar", "boss", "level", "secret"]:
		check(AudioDirector.has_stream(cue), "stream sintetizado: %s" % cue)
	check(AudioDirector.has_stream("ambient"), "ambiente sintetizado")
	var cue_count := {"value": 0}
	var handler := func(_cue: String) -> void: cue_count["value"] += 1
	AudioDirector.cue_played.connect(handler)
	GameState.play_cue("chest")
	check(cue_count["value"] == 1, "cue do GameState chega ao AudioDirector")
	AudioDirector.cue_played.disconnect(handler)
	var playing_on_sfx := false
	for voice in AudioDirector._voices:
		if voice.playing and voice.bus == "SFX" and voice.stream != null:
			playing_on_sfx = true
			break
	check(playing_on_sfx, "cue toca em uma voz do bus SFX")
	GameState.set_volumes(0.5, 0.25)
	AudioDirector.apply_volumes(GameState.sfx_volume, GameState.music_volume)
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")), linear_to_db(0.5)), "volume do bus SFX aplicado")
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), linear_to_db(0.25)), "volume do bus Music aplicado")

	# --- Menu de pausa e opções ---
	var pause_menu: CanvasLayer = main.get_node_or_null("PauseMenu") as CanvasLayer
	check(pause_menu != null, "menu de pausa na cena principal")
	if pause_menu != null:
		pause_menu.open()
		check(pause_menu.visible and get_tree().paused, "menu de pausa abre e congela o jogo")
		pause_menu.sfx_slider.value = 0.3
		pause_menu.music_slider.value = 0.45
		pause_menu.close()
		check(not pause_menu.visible and not get_tree().paused, "menu de pausa fecha e despausa")
		check(is_equal_approx(GameState.sfx_volume, 0.3) and is_equal_approx(GameState.music_volume, 0.45), "sliders gravam volumes no GameState")
		GameState.set_volumes(1.0, 1.0)
		check(SaveManager.load_game(), "load das opções")
		check(is_equal_approx(GameState.sfx_volume, 0.3) and is_equal_approx(GameState.music_volume, 0.45), "volumes persistem no save")
		AudioDirector.apply_volumes(GameState.sfx_volume, GameState.music_volume)

	# --- Fim de andar: chefe, escadas e resumo ---
	var boss_room := -1
	for room in world.rooms:
		if String(room["type"]) == "boss":
			boss_room = int(room["id"])
			break
	check(boss_room >= 0, "sala do chefe existe")
	check(not world.stairs.is_empty(), "escadas posicionadas na sala do chefe")
	var summary: CanvasLayer = main.get_node_or_null("FloorSummary") as CanvasLayer
	check(summary != null, "tela de resumo de andar na cena principal")
	var deaths_before: int = RunStats.deaths
	world._on_player_died()
	check(RunStats.deaths == deaths_before + 1, "morte conta para o resumo do andar")
	if boss_room >= 0:
		world.rooms[boss_room]["enemies_alive"] = 1
		world._on_enemy_defeated(world.player.global_position, 10, boss_room)
		check(world.boss_defeated, "chefe derrotado libera o fim do andar")
		check(bool(world.stairs.get("revealed", false)), "escadas reveladas após o chefe")
		check(summary != null and summary.is_showing(), "resumo de andar aparece")
		var floor_data: Dictionary = world.get_floor_summary()
		check(floor_data.has("floor") and floor_data.has("time") and floor_data.has("deaths") and floor_data.has("gold"), "resumo traz andar, tempo, mortes e ouro")
		check(float(floor_data["time"]) >= 0.0 and int(floor_data["level"]) >= 1, "resumo traz tempo e nível")
		check(world.can_descend(), "descida liberada com o chefe derrotado")
		var floor_before: int = GameState.floor_number
		check(world.descend(), "descida para o próximo andar")
		check(GameState.floor_number == floor_before + 1, "andar avança ao descer")
		check(summary != null and not summary.is_showing(), "resumo fecha ao descer")
		check(GameState.difficulty_scale() > 1.0, "dificuldade cresce no andar seguinte")
		check(GameState.active_buffs.is_empty(), "buffs não passam de andar")
		var scaled: DungeonEnemy = world._spawn_enemy(world.player.global_position + Vector2(220, 0), 0, 0, false)
		check(scaled.max_health > 42, "inimigo do andar 2 tem mais vida")
		scaled.queue_free()
		GameState.dungeon_seed = 0

## Marco 0.40: balanceamento em Resource único e telemetria local de sessão.
func _test_balance_and_telemetry(world: Node, main: Node) -> void:
	var balance := BalanceData.load_default()
	check(balance.archetypes.size() == 4, "resource de balanceamento carrega 4 arquétipos")
	check(balance.boss.has("health") and not balance.boss.is_empty(), "resource traz os dados do chefe")
	var base := balance.enemy_stats(0, 1)
	var deep := balance.enemy_stats(0, 3)
	check(not base.is_empty() and not deep.is_empty(), "estatísticas por arquétipo disponíveis")
	check(int(deep["health"]) > int(base["health"]), "vida escala com o andar no resource")
	check(int(deep["damage"]) > int(base["damage"]), "dano escala com o andar no resource")
	check(int(deep["xp"]) > int(base["xp"]), "XP escala com o andar no resource")
	check(is_equal_approx(float(deep["speed"]), float(base["speed"])), "velocidade não escala por andar")
	check(is_equal_approx(GameState.difficulty_scale(), balance.floor_health_multiplier(GameState.floor_number)), "dificuldade do GameState vem do resource")
	var elite := balance.elite_stats(base)
	check(int(elite["health"]) == int(round(float(base["health"]) * balance.elite_health_multiplier)), "elite usa os multiplicadores do resource")
	check(int(elite["damage"]) > int(base["damage"]) and int(elite["xp"]) > int(base["xp"]), "elite ganha dano e XP do resource")
	var boss := balance.boss_stats(2)
	check(int(boss["health"]) > int(balance.boss["health"]), "chefe escala vida no andar 2")
	check(int(boss["xp"]) > int(balance.boss["xp"]), "chefe escala XP no andar 2")

	# --- Telemetria local do andar ---
	var summary: CanvasLayer = main.get_node_or_null("FloorSummary") as CanvasLayer
	check(summary != null and "Dano tomado" in summary.stats_label.text, "resumo mostra dano tomado do andar")
	RunStats.begin_floor()
	check(RunStats.deaths == 0 and RunStats.damage_taken == 0 and RunStats.gold_earned == 0, "telemetria zera ao começar o andar")
	GameState.report_damage(17)
	GameState.add_gold(30)
	GameState.add_xp(12)
	RunStats.tick(2.5)
	RunStats.enter_room(3)
	RunStats.tick(1.5)
	RunStats.register_death()
	check(RunStats.damage_taken == 17, "dano tomado é contado")
	check(RunStats.gold_earned == 30, "ouro ganho é contado")
	check(RunStats.xp_earned >= 12, "XP ganho é contado")
	check(is_equal_approx(RunStats.floor_time, 4.0), "tempo do andar acumula por quadro")
	check(RunStats.room_times.has(3) and is_equal_approx(float(RunStats.room_times[3]), 1.5), "tempo por sala é registrado")
	check(RunStats.deaths == 1, "morte entra na telemetria")
	var totals: Dictionary = RunStats.floor_totals()
	check(int(totals["rooms"]) == 1 and is_equal_approx(float(totals["average_room_time"]), 1.5), "totais trazem salas e média por sala")
	check(world.telemetry_line().begins_with("[TELEMETRIA]"), "linha de telemetria formatada para o log")
	RunStats.begin_floor()

## Remapeamento de teclas: UI, conflito, InputMap e persistência.
func _test_keybindings(main: Node) -> void:
	var pause_menu: CanvasLayer = main.get_node_or_null("PauseMenu") as CanvasLayer
	check(pause_menu != null, "menu de pausa disponível para remapear")
	if pause_menu == null:
		return
	var attack_default := InputBindings.key_for("attack")
	var dodge_default := InputBindings.key_for("dodge")
	check(attack_default > 0 and dodge_default > 0, "teclas padrão de ataque e esquiva existem")
	check(InputBindings.BINDABLE.size() >= 14, "ações remapeáveis listadas")
	pause_menu.open()
	pause_menu._toggle_controls()
	check(pause_menu.controls_panel.visible, "painel de controles abre")
	check(pause_menu.controls_rows.get_child_count() == InputBindings.BINDABLE.size(), "painel lista todas as ações")
	pause_menu._start_capture("attack")
	check(pause_menu.awaiting_action == "attack", "Definir aguarda a próxima tecla")
	var key_event := InputEventKey.new()
	key_event.physical_keycode = KEY_J
	key_event.pressed = true
	pause_menu._input(key_event)
	check(pause_menu.awaiting_action == "", "captura termina após a tecla")
	check(InputBindings.key_for("attack") == KEY_J and _action_has_physical_key("attack", KEY_J), "nova tecla aplica no InputMap")
	check(not _action_has_physical_key("attack", attack_default), "tecla antiga sai do InputMap")
	InputBindings.set_keybinding("dodge", KEY_J)
	check(InputBindings.key_for("dodge") == KEY_J and InputBindings.key_for("attack") == dodge_default, "tecla em conflito troca entre as ações")
	check(_action_has_physical_key("attack", dodge_default), "ação conflitante recebe a tecla antiga")
	InputBindings.reset_to_defaults()
	InputBindings.set_keybinding("attack", KEY_J)
	check(SaveManager.save_game(), "save guarda remapeamento")
	InputBindings.reset_to_defaults()
	check(InputBindings.key_for("attack") == attack_default, "restaurar padrão volta a tecla original")
	check(SaveManager.load_game(), "load lê remapeamento")
	check(InputBindings.key_for("attack") == KEY_J and _action_has_physical_key("attack", KEY_J), "remapeamento persiste e reaplica")
	check(InputBindings.key_label("attack") != "—", "rótulo da tecla para a UI")
	pause_menu._cancel_capture()
	pause_menu.close()
	check(not pause_menu.visible and not get_tree().paused, "menu fecha após remapear")
	# A tecla nova precisa alimentar a ação no Input (o golpe em si é coberto acima).
	InputBindings.set_keybinding("attack", KEY_J)
	var press := InputEventKey.new()
	press.physical_keycode = KEY_J
	press.keycode = KEY_J
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await get_tree().physics_frame
	await get_tree().process_frame
	check(Input.is_action_pressed("attack"), "tecla remapeada pressiona a ação no Input")
	var release := InputEventKey.new()
	release.physical_keycode = KEY_J
	release.keycode = KEY_J
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	await get_tree().physics_frame
	InputBindings.reset_to_defaults()

## Marco 0.4: ItemData, afixos, gerador de loot, limite e comparação.
func _test_items(world: Node, main: Node) -> void:
	var weapon := _make_test_item("Lâmina", "weapon", ItemData.Rarity.RARE, 10, [["damage", 4]])
	var armor := _make_test_item("Couraça", "armor", ItemData.Rarity.MAGIC, 9, [["defense", 2]])
	var amulet := _make_test_item("Amuleto", "amulet", ItemData.Rarity.LEGENDARY, 8, [["health", 10]])
	var ring := _make_test_item("Anel", "ring", ItemData.Rarity.NORMAL, 9, [])
	check(int(weapon.bonuses()["damage"]) == 14, "arma soma poder base e afixo de dano")
	check(int(armor.bonuses()["defense"]) == 6, "armadura converte poder em defesa e soma afixo")
	check(int(amulet.bonuses()["health"]) == 26, "amuleto dobra o poder em vida e soma afixo")
	check(int(ring.bonuses()["damage"]) == 3, "anel converte poder em dano reduzido")
	check(weapon.rarity_label() == "Raro" and weapon.affix_text() == "+4 Dano", "rótulo e afixos legíveis")
	check("Raro" in weapon.summary() and "+4 Dano" in weapon.summary(), "resumo do item para a UI")

	# Serialização e compatibilidade com saves antigos.
	var restored := ItemData.from_dict(weapon.to_dict())
	check(restored != null and restored.item_name == weapon.item_name and restored.rarity == weapon.rarity, "ItemData volta do dicionário")
	check(restored != null and restored.affixes.size() == 1 and int(restored.affixes[0]["value"]) == 4, "afixos sobrevivem à serialização")
	var legacy := ItemData.from_legacy({"name": "Lâmina Antiga", "rarity": "Lendário", "type": "weapon", "power": 7})
	check(legacy != null and legacy.slot == "weapon" and legacy.rarity == ItemData.Rarity.LEGENDARY and legacy.base_power == 7, "save antigo em dicionário é convertido")

	# Gerador determinístico, raridade e afixos.
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 909
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 909
	var loot_a := LootGenerator.roll(rng_a, 3, "weapon", true)
	var loot_b := LootGenerator.roll(rng_b, 3, "weapon", true)
	check(JSON.stringify(loot_a.to_dict()) == JSON.stringify(loot_b.to_dict()), "loot é determinístico por seed")
	check(loot_a.slot == "weapon", "gerador respeita o slot pedido")
	check(loot_a.rarity >= ItemData.Rarity.LEGENDARY, "chefe garante loot lendário ou mítico")
	var affix_counts: Array[int] = [0, 1, 2, 3, 4]
	var counts_ok := true
	var boss_ok := true
	var rng_c := RandomNumberGenerator.new()
	rng_c.seed = 123
	for i in range(60):
		var item := LootGenerator.roll(rng_c, 2)
		if item.affixes.size() != affix_counts[item.rarity]:
			counts_ok = false
		var boss_item := LootGenerator.roll(rng_c, 2, "", true)
		if boss_item.rarity < ItemData.Rarity.LEGENDARY:
			boss_ok = false
	check(counts_ok, "número de afixos segue a raridade")
	check(boss_ok, "loot de chefe nunca abaixo do lendário")

	# Comparação com o equipado e limite de inventário.
	var equipped_before := GameState.equipment.get("weapon", null) as ItemData
	var better := _make_test_item("Lâmina Melhor", "weapon", ItemData.Rarity.RARE, 16, [["damage", 6]])
	var deltas := GameState.compare_with_equipped(better)
	check(int(deltas["damage"]) == better.bonuses()["damage"] - (equipped_before.bonuses()["damage"] if equipped_before != null else 0), "comparação calcula o delta de dano")
	check(GameState.compare_with_equipped(null).is_empty(), "comparação sem item é vazia")
	var snapshot: Array[ItemData] = GameState.inventory.duplicate()
	GameState.inventory.clear()
	for i in range(GameState.INVENTORY_LIMIT):
		GameState.add_item(_make_test_item("Item %d" % i, "ring", ItemData.Rarity.NORMAL, 2, []))
	check(GameState.inventory_is_full(), "inventário atinge o limite")
	var full_messages := {"count": 0}
	var handler := func(message: String) -> void:
		if "cheio" in message:
			full_messages["count"] += 1
	GameState.loot_message.connect(handler)
	check(not GameState.add_item(_make_test_item("Item extra", "ring", ItemData.Rarity.NORMAL, 2, [])), "item extra é recusado com inventário cheio")
	GameState.loot_message.disconnect(handler)
	check(full_messages["count"] == 1, "inventário cheio avisa o jogador")
	check(not GameState.unequip("weapon"), "desequipar falha com inventário cheio")
	# O drop não pode sumir do chão se o inventário recusar.
	world.loot_drops.clear()
	world._roll_loot(world.player.global_position + Vector2(10, 0), false)
	world.player.global_position = world.loot_drops[0]["position"]
	world._pickup_nearest_loot()
	check(world.loot_drops.size() == 1, "drop permanece no chão com inventário cheio")
	world.loot_drops.clear()
	GameState.inventory = snapshot

	# Coleta real pelo caminho do mundo.
	var inventory_before_pickup := GameState.inventory.size()
	world.loot_drops.clear()
	world._roll_loot(world.player.global_position + Vector2(10, 0), false)
	check(world.loot_drops.size() == 1, "drop de loot criado no mundo")
	var drop_item := world.loot_drops[0]["item"] as ItemData
	check(drop_item != null and not drop_item.rarity_label().is_empty(), "drop carrega um ItemData")
	world._pickup_nearest_loot()
	check(GameState.inventory.size() == inventory_before_pickup + 1 and world.loot_drops.is_empty(), "loot do chão entra no inventário")
	check(GameState.inventory.back().item_name == drop_item.item_name, "item coletado é o do drop")
	GameState.inventory.erase(drop_item)

	# Persistência com ItemData no save.
	var persisted := _make_test_item("Relíquia Persistente", "amulet", ItemData.Rarity.MYTHIC, 11, [["health", 9]])
	GameState.add_item(persisted)
	GameState.equip(persisted)
	check(SaveManager.save_game(), "save grava item com afixos")
	GameState.equipment.erase("amulet")
	check(SaveManager.load_game(), "load restaura item com afixos")
	var loaded := GameState.equipment.get("amulet", null) as ItemData
	check(loaded != null and loaded.item_name == "Relíquia Persistente" and loaded.rarity == ItemData.Rarity.MYTHIC, "item persistido volta como ItemData")
	check(loaded != null and loaded.affixes.size() == 1 and int(loaded.affixes[0]["value"]) == 9, "afixos persistidos no save")
	GameState.unequip("amulet")

	# Save antigo (itens em dicionário) converte para ItemData no load.
	GameState.reset_from_save({
		"inventory": [{"name": "Item Legado", "type": "ring", "power": 6, "rarity": "Raro"}],
		"equipment": {"weapon": {"name": "Arma Legada", "type": "weapon", "power": 9, "rarity": "Mágico"}},
	})
	check(GameState.inventory.size() == 1 and GameState.inventory[0] is ItemData, "save antigo com dicionários vira ItemData")
	var legacy_equipped := GameState.equipment.get("weapon", null) as ItemData
	check(legacy_equipped != null and legacy_equipped.item_name == "Arma Legada" and legacy_equipped.rarity == ItemData.Rarity.MAGIC, "equipamento antigo é convertido no load")

	# Conjuntos: peças equipadas liberam degraus de bônus.
	check(GameState.item_sets.has("abyss_guard") and GameState.item_sets.has("ember_vigil"), "conjuntos carregados dos resources")
	var equipment_snapshot: Dictionary = GameState.equipment.duplicate()
	var inventory_snapshot: Array[ItemData] = GameState.inventory.duplicate()
	GameState.equipment.clear()
	var guard_weapon := _make_test_item("Lâmina do Abismo", "weapon", ItemData.Rarity.RARE, 10, [], "abyss_guard")
	var guard_armor := _make_test_item("Couraça do Abismo", "armor", ItemData.Rarity.RARE, 10, [], "abyss_guard")
	check(GameState.add_item(guard_weapon) and GameState.equip(guard_weapon), "peça de conjunto pode ser equipada")
	GameState.add_item(guard_armor)
	GameState.equip(guard_armor)
	var set_counts := GameState.equipped_set_counts()
	check(int(set_counts.get("abyss_guard", 0)) == 2, "conta peças do conjunto equipadas")
	var progress := GameState.set_progress("abyss_guard")
	check(int(progress["count"]) == 2 and int(progress["next"]) == 4 and int(progress["bonus"]["health"]) == 8, "conjunto libera o degrau de 2 peças e aponta o próximo")
	check(GameState.set_name_for("abyss_guard") == "Guarda do Abismo", "nome do conjunto legível")
	var with_set := int(GameState.derived()["max_health"])
	guard_weapon.set_id = ""
	guard_armor.set_id = ""
	var without_set := int(GameState.derived()["max_health"])
	check(with_set - without_set == 8, "bônus de conjunto entra nos valores derivados")
	guard_weapon.set_id = "abyss_guard"
	guard_armor.set_id = "abyss_guard"

	# Conjuntos aparecem na ficha com progresso.
	var set_sheet := main.get_node_or_null("CharacterSheet") as CanvasLayer
	if set_sheet != null:
		set_sheet.open()
		var set_text := _sheet_text(set_sheet)
		check("CONJUNTOS" in set_text and "Guarda do Abismo — 2/4" in set_text, "ficha mostra o conjunto equipado")
		check("+8 Vida" in set_text, "ficha mostra o bônus ativo do conjunto")
		set_sheet.close()

	# set_id sobrevive ao save.
	check(SaveManager.save_game(), "save grava peça de conjunto")
	check(SaveManager.load_game(), "load restaura peça de conjunto")
	var reloaded_set := GameState.equipment.get("armor", null) as ItemData
	check(reloaded_set != null and reloaded_set.set_id == "abyss_guard", "set_id persistido no save")
	GameState.equipment = equipment_snapshot
	GameState.inventory = inventory_snapshot
	GameState.inventory_changed.emit()
	GameState.equipment_changed.emit()
	GameState.derived_changed.emit()

	# Peças de conjunto só caem de raro para cima.
	var set_rng := RandomNumberGenerator.new()
	set_rng.seed = 4242
	var set_drops := 0
	var low_rarity_sets := 0
	for i in range(200):
		var rolled := LootGenerator.roll(set_rng, 5, "", false, GameState.item_sets)
		if not rolled.set_id.is_empty():
			set_drops += 1
			if rolled.rarity < ItemData.Rarity.RARE:
				low_rarity_sets += 1
	check(set_drops > 0, "gerador entrega peças de conjunto")
	check(low_rarity_sets == 0, "peças de conjunto só caem de raro para cima")

	# Descarte só remove itens do inventário.
	var discardable := _make_test_item("Item Descartável", "ring", ItemData.Rarity.NORMAL, 3, [])
	GameState.add_item(discardable)
	check(GameState.discard_item(discardable) and not GameState.inventory.has(discardable), "descarte remove item do inventário")
	var equipped_now := GameState.equipment.get("weapon", null) as ItemData
	check(not GameState.discard_item(equipped_now) and GameState.equipment.get("weapon", null) == equipped_now, "item equipado não pode ser descartado")

	# Desmontagem: item do inventário vira essência pela raridade.
	var essence_before := GameState.essence
	var junk := _make_test_item("Sucata Rara", "ring", ItemData.Rarity.RARE, 2, [])
	GameState.add_item(junk)
	check(GameState.salvage_value(junk) == 4, "valor de desmontagem segue a raridade")
	check(GameState.salvage_item(junk) == 4 and GameState.essence == essence_before + 4, "desmontar rende essência")
	check(not GameState.inventory.has(junk), "item desmontado sai do inventário")
	check(GameState.salvage_item(equipped_now) == 0 and GameState.equipment.get("weapon", null) == equipped_now, "item equipado não pode ser desmontado")

	# Encantamento: custa essência e mantém o número de afixos da raridade.
	GameState.essence = 0
	var unstable := _make_test_item("Anel Instável", "ring", ItemData.Rarity.RARE, 5, [["damage", 1], ["health", 2]])
	GameState.add_item(unstable)
	check(not GameState.enchant_item(unstable), "encantar sem essência falha")
	GameState.essence = 50
	var enchant_cost := GameState.enchant_cost(unstable)
	GameState.item_rng.seed = 77
	check(GameState.enchant_item(unstable) and GameState.essence == 50 - enchant_cost, "encantar gasta essência")
	check(unstable.affixes.size() == 2, "encantamento mantém os afixos da raridade")
	var common_ring := _make_test_item("Anel Comum", "ring", ItemData.Rarity.NORMAL, 2, [])
	GameState.add_item(common_ring)
	check(not GameState.enchant_item(common_ring), "item normal não pode ser encantado")

	# Essência persiste no save.
	var saved_essence := GameState.essence
	check(SaveManager.save_game(), "save grava essência")
	GameState.essence = 0
	check(SaveManager.load_game() and GameState.essence == saved_essence, "essência volta do save")
	GameState.inventory = inventory_snapshot
	GameState.inventory_changed.emit()

	# Forja: slot/raridade pedidos pagando essência.
	GameState.essence = 100
	var crafted := GameState.craft_item("armor", ItemData.Rarity.RARE)
	check(crafted != null and crafted.slot == "armor" and crafted.rarity == ItemData.Rarity.RARE, "forja cria o slot e a raridade pedidos")
	check(crafted != null and crafted.affixes.size() == 2, "item forjado tem os afixos da raridade")
	check(GameState.essence == 100 - GameState.craft_cost(ItemData.Rarity.RARE), "forjar gasta essência")
	GameState.essence = 0
	check(GameState.craft_item("weapon", ItemData.Rarity.MAGIC) == null, "forjar sem essência falha")
	check(GameState.craft_item("shield", ItemData.Rarity.MAGIC) == null, "slot inválido não é forjado")
	check(GameState.craft_item("ring", ItemData.Rarity.NORMAL) == null, "raridade normal não é forjável")

	# Encantamento dirigido: o primeiro afixo segue o stat escolhido.
	var guided := _make_test_item("Anel Guiado", "ring", ItemData.Rarity.RARE, 5, [])
	GameState.add_item(guided)
	GameState.essence = 50
	check(GameState.enchant_item(guided, "health"), "encantamento dirigido funciona")
	check(not guided.affixes.is_empty() and str(guided.affixes[0]["stat"]) == "health", "afixo escolhido vem primeiro")
	check(guided.affixes.size() == 2, "encantamento dirigido mantém a quantidade de afixos")
	# Filtro de loot: a coleta automática respeita a raridade mínima.
	GameState.loot_filter = ItemData.Rarity.RARE
	GameState.inventory = []
	world.loot_drops.clear()
	var saved_player_pos: Vector2 = world.player.global_position
	world.player.global_position = Vector2(5000, 5000)
	world.loot_drops.append({"position": world.player.global_position + Vector2(10, 0), "item": _make_test_item("Comum Perto", "ring", ItemData.Rarity.NORMAL, 2, [])})
	world.loot_drops.append({"position": world.player.global_position + Vector2(12, 0), "item": _make_test_item("Raro Perto", "ring", ItemData.Rarity.RARE, 4, [])})
	world._auto_collect_loot()
	var kept := world.loot_drops[0]["item"] as ItemData
	check(world.loot_drops.size() == 1 and kept != null and kept.item_name == "Comum Perto", "filtro deixa item abaixo da raridade no chão")
	check(GameState.inventory.size() == 1 and GameState.inventory[0].item_name == "Raro Perto", "coleta automática pega item permitido")
	GameState.loot_filter = 0
	world.loot_drops.clear()
	world.player.global_position = saved_player_pos
	GameState.essence = 0
	GameState.inventory = inventory_snapshot
	GameState.inventory_changed.emit()

	# Ficha mostra limite e comparação.
	var sheet := main.get_node_or_null("CharacterSheet") as CanvasLayer
	check(sheet != null, "ficha disponível para inspecionar itens")
	if sheet != null:
		sheet.open()
		var joined := _sheet_text(sheet)
		check("INVENTÁRIO (" in joined and "/%d)" % GameState.INVENTORY_LIMIT in joined, "ficha mostra inventário com limite")
		check("Essência:" in joined, "ficha mostra a essência de craft")
		check("FORJA" in joined and "Encantar buscando:" in joined and "Coletar:" in joined, "ficha mostra forja, afixo buscado e filtro de loot")
		check("slot vazio" in joined or "Dano" in joined, "ficha mostra comparação do item")
		sheet.close()

## Excelência pós-60 e dificuldades liberadas no nível 60.
func _test_excellence() -> void:
	GameState.player_level = 1
	check(not GameState.set_difficulty(1), "dificuldade bloqueada antes do nível 60")
	GameState.player_level = GameState.MAX_LEVEL
	GameState.player_xp = 0
	GameState.excellence_level = 0
	GameState.excellence_points = 0
	GameState.excellence = {"damage": 0, "health": 0, "defense": 0}
	GameState.add_xp(GameState.excellence_required(1))
	check(GameState.excellence_level == 1 and GameState.excellence_points == 1, "XP pós-60 vira nível de Excelência")
	check(GameState.player_xp == 0 and GameState.player_level == GameState.MAX_LEVEL, "XP de Excelência é descontado sem passar do nível 60")
	var damage_before := int(GameState.derived()["damage"])
	var health_before := int(GameState.derived()["max_health"])
	var defense_before := int(GameState.derived()["defense"])
	check(GameState.spend_excellence("damage"), "ponto de Excelência pode ser gasto")
	check(int(GameState.derived()["damage"]) == damage_before + 2, "Excelência em dano soma +2")
	check(not GameState.spend_excellence("health"), "sem pontos de Excelência não dá para gastar")
	GameState.add_xp(GameState.excellence_required(2))
	GameState.spend_excellence("health")
	check(int(GameState.derived()["max_health"]) == health_before + 10, "Excelência em vida soma +10")
	GameState.add_xp(GameState.excellence_required(3))
	GameState.spend_excellence("defense")
	check(int(GameState.derived()["defense"]) == defense_before + 1, "Excelência em defesa soma +1")
	check(GameState.set_difficulty(3), "dificuldade é liberada no nível 60")
	var hard: Dictionary = GameState.apply_difficulty({"health": 100, "damage": 10})
	check(int(hard["health"]) == 210 and int(hard["damage"]) == 21, "Infernal dobra vida e dano (2,1×)")
	check(SaveManager.save_game(), "save grava Excelência")
	GameState.excellence_level = 0
	GameState.excellence = {"damage": 0, "health": 0, "defense": 0}
	GameState.difficulty = 0
	check(SaveManager.load_game(), "load restaura Excelência")
	check(GameState.excellence_level == 3 and int(GameState.excellence["damage"]) == 1 and GameState.difficulty == 3, "Excelência e dificuldade voltam do save")
	# Ficha lista Excelência e dificuldades no nível 60.
	var sheet := get_tree().current_scene.get_node_or_null("Main/CharacterSheet")
	if sheet == null:
		sheet = get_tree().current_scene.find_child("CharacterSheet", true, false)
	if sheet != null:
		sheet.open()
		var text := _sheet_text(sheet)
		check("EXCELÊNCIA" in text and "Dificuldade vale para o próximo andar." in text, "ficha mostra Excelência e dificuldades")
		sheet.close()

## Eventos do andar: bônus em derived() e persistência.
func _test_floor_events() -> void:
	var ids: Array = GameState.EVENTS.keys()
	check(ids.size() >= 4, "eventos de andar definidos")
	GameState.set_floor_event("")
	var damage_base := int(GameState.derived()["damage"])
	var defense_base := int(GameState.derived()["defense"])
	var health_base := int(GameState.derived()["max_health"])
	var speed_base := float(GameState.derived()["move_speed"])
	GameState.set_floor_event("furia")
	check(GameState.floor_event_label() == "Fúria Abissal", "evento tem rótulo para o HUD")
	check(int(GameState.derived()["damage"]) > damage_base, "evento de fúria aumenta o dano")
	GameState.set_floor_event("guarda")
	check(int(GameState.derived()["defense"]) == defense_base + 3, "evento de guarda soma defesa")
	GameState.set_floor_event("vigor")
	check(int(GameState.derived()["max_health"]) == health_base + 15, "evento de vigor soma vida")
	GameState.set_floor_event("nevoa")
	check(float(GameState.derived()["move_speed"]) < speed_base, "evento de névoa reduz a velocidade")
	GameState.set_floor_event("evento_inexistente")
	check(GameState.floor_event.is_empty(), "evento inválido é ignorado")
	GameState.set_floor_event("vigor")
	check(SaveManager.save_game(), "save grava evento do andar")
	GameState.set_floor_event("")
	check(SaveManager.load_game(), "load restaura evento do andar")
	check(GameState.floor_event == "vigor" and GameState.floor_event_label() == "Vigor Antigo", "evento volta do save")

## Tarefas diárias locais: reset por data, recompensa única, save e menu.
func _test_daily_tasks() -> void:
	GameState.date_override = "2026-01-01"
	GameState.daily_date = ""
	GameState.daily_progress.clear()
	GameState.ensure_daily_tasks()
	check(GameState.daily_progress.size() == GameState.DAILY_TASKS.size(), "tarefas diárias criadas para o dia")
	var essence_before_tasks := GameState.essence
	for i in range(5):
		GameState.register_daily("loot")
	var loot_task := GameState.daily_task_state("loot")
	check(bool(loot_task["claimed"]) and int(loot_task["progress"]) == 5, "tarefa de coleta completa")
	check(GameState.essence == essence_before_tasks + 6, "tarefa paga essência uma vez")
	GameState.register_daily("loot")
	check(GameState.essence == essence_before_tasks + 6, "tarefa concluída não paga de novo")
	GameState.date_override = "2026-01-02"
	GameState.ensure_daily_tasks()
	check(int(GameState.daily_task_state("loot")["progress"]) == 0 and not bool(GameState.daily_task_state("loot")["claimed"]), "novo dia reinicia as tarefas")
	GameState.register_daily("kills", 15)
	check(SaveManager.save_game(), "save grava tarefas diárias")
	GameState.ensure_daily_tasks()
	check(SaveManager.load_game(), "load restaura tarefas diárias")
	check(GameState.daily_date == "2026-01-02" and int(GameState.daily_task_state("kills")["progress"]) == 15, "progresso diário volta do save")
	var pause_scene: PackedScene = load("res://scenes/ui/pause_menu.tscn")
	check(pause_scene != null, "cena do menu de pausa carrega")
	if pause_scene != null:
		var pause_menu: CanvasLayer = pause_scene.instantiate() as CanvasLayer
		add_child(pause_menu)
		pause_menu.open()
		pause_menu._toggle_tasks()
		check("TAREFAS DIÁRIAS" in pause_menu.tasks_label.text, "menu de pausa lista as tarefas")
		pause_menu.close()
		pause_menu.queue_free()
	GameState.date_override = ""

## Marco 0.50: árvore de habilidades por classe e efeitos de status nos inimigos.
func _test_skills_and_status() -> void:
	var class_paths := [
		"res://resources/characters/kael.tres",
		"res://resources/characters/lyra.tres",
		"res://resources/characters/eldrin.tres",
		"res://resources/characters/ragnor.tres",
	]
	var class_health: Array[int] = []
	var class_damage: Array[int] = []
	var class_attacks: Array[String] = []
	var class_skills: Array[String] = []
	for class_path in class_paths:
		var class_data := load(class_path) as CharacterClassData
		check(class_data != null, "resource de classe carrega: %s" % class_path.get_file())
		if class_data == null:
			continue
		GameState.configure_from_class(class_data)
		var derived_values := GameState.derived()
		class_health.append(int(derived_values["max_health"]))
		class_damage.append(int(derived_values["damage"]))
		class_attacks.append(class_data.basic_attack_type)
		class_skills.append(str(class_data.starting_skill_ids))
	check(class_health.size() == 4 and class_health[0] != class_health[1]
		and class_health[1] != class_health[2] and class_health[2] != class_health[3],
		"vida derivada distingue todas as classes")
	check(class_damage.size() == 4 and class_damage[0] != class_damage[1]
		and class_damage[1] != class_damage[2] and class_damage[2] != class_damage[3],
		"dano derivado distingue todas as classes")
	check(class_attacks.size() == 4 and class_attacks[0] != class_attacks[2]
		and class_attacks[1] != class_attacks[3],
		"classes corpo a corpo e à distância têm ataques básicos distintos")
	check(class_skills.size() == 4 and class_skills[0] != class_skills[1]
		and class_skills[1] != class_skills[2] and class_skills[2] != class_skills[3],
		"classes têm habilidades iniciais distintas")
	GameState.selected_character_id = "kael"
	GameState.player_level = 1
	GameState.skill_points = 0
	GameState.skill_nodes.clear()
	check(not GameState.unlock_skill_node("kael_bastion"), "nó exige ponto disponível")
	GameState.skill_points = 1
	check(not GameState.unlock_skill_node("kael_bastion"), "nó exige nível mínimo")
	GameState.player_level = 5
	var defense_before := int(GameState.derived()["defense"])
	check(GameState.unlock_skill_node("kael_bastion"), "nó é aprendido com ponto e nível")
	check(int(GameState.derived()["defense"]) == defense_before + 4, "nó soma defesa em derived()")
	check(GameState.skill_points == 0, "ponto de habilidade é gasto")
	check(not GameState.unlock_skill_node("kael_bastion"), "nó não é aprendido duas vezes")
	check(GameState.skill_tree_for().size() == 6, "cada classe tem dois nós por degrau (6 no total)")
	check(GameState.skill_point_levels().size() == 3, "três níveis rendem ponto até o 60")
	check(GameState.skill_point_levels().size() < GameState.skill_tree_for().size(), "árvore exige escolha: 3 pontos para 6 nós")
	check(_nodes_share_level(GameState.skill_tree_for(), 5), "primeiro degrau tem duas opções")
	check(SaveManager.save_game(), "save grava a árvore de habilidades")
	GameState.skill_nodes.clear()
	check(SaveManager.load_game(), "load restaura a árvore de habilidades")
	check(GameState.skill_node_unlocked("kael_bastion"), "nó aprendido volta do save")
	# Próximo ponto e nós restantes: a ficha deixa claro que o ponto vem com o nó.
	GameState.skill_nodes.clear()
	GameState.player_level = 1
	check(GameState.next_skill_point_level() == 5, "próximo ponto anunciado no nível 5")
	GameState.player_level = 5
	check(GameState.next_skill_point_level() == 12, "próximo ponto avança para o nível 12")
	GameState.player_level = 12
	check(GameState.next_skill_point_level() == 20, "próximo ponto avança para o nível 20")
	GameState.player_level = 20
	check(GameState.next_skill_point_level() == 0, "depois do nível 20 não há novos pontos")
	check(GameState.remaining_skill_nodes() == 6, "nenhum nó aprendido: seis restantes")
	var skills_sheet_scene: PackedScene = load("res://scenes/ui/character_sheet.tscn")
	check(skills_sheet_scene != null, "cena da ficha carrega para a seção de habilidades")
	if skills_sheet_scene != null:
		var skills_sheet: CanvasLayer = skills_sheet_scene.instantiate() as CanvasLayer
		add_child(skills_sheet)
		GameState.player_level = 5
		skills_sheet.open()
		check(skills_sheet.content.get_child(0) is RichTextLabel,
			"ficha usa RichTextLabel para texto com hierarquia visual")
		var skills_text := _sheet_text(skills_sheet)
		check("Próximo ponto no nível 12" in skills_text, "ficha anuncia o nível do próximo ponto")
		check("1 ponto compra 1 nó" in skills_text, "ficha liga ponto e nó na mesma frase")
		check("Nós restantes: 6 de 6" in skills_text, "ficha conta os nós restantes")
		check("DEGRAU NÍVEL 5" in skills_text, "ficha agrupa habilidades por degrau")
		var tier_options := 0
		for child in skills_sheet.content.get_children():
			if child is HBoxContainer and str(child.name).begins_with("Tier"):
				tier_options = maxi(tier_options, child.get_child_count())
		check(tier_options == 2, "cada degrau mostra duas opções lado a lado")
		skills_sheet.close()
		skills_sheet.queue_free()
	# Ritmo: um ponto por nó, no nível do nó (nenhum ponto sobra no nível 60).
	GameState.player_level = 4
	GameState.player_xp = 0
	GameState.skill_points = 0
	GameState.add_xp(GameState.xp_required_for_level(4))
	check(GameState.player_level == 5, "XP leva ao nível do primeiro nó")
	check(GameState.skill_points == 1, "nível com nó rende um ponto")
	GameState.add_xp(GameState.xp_required_for_level(5))
	check(GameState.skill_points == 1, "nível sem nó não rende ponto")
	check(GameState.skill_point_levels().size() < GameState.skill_tree_for().size(),
		"pontos do nível 60 não compram a árvore inteira")
	GameState.skill_points = 0
	var enemy := DungeonEnemy.new()
	add_child(enemy)
	check(enemy.apply_status("poison", 2.0, 1), "status é aplicado no inimigo")
	check(enemy.has_status("poison"), "inimigo registra o status")
	check(enemy.status_speed_multiplier() <= 1.0, "status não acelera o inimigo")
	enemy.apply_status("stun", 1.0)
	check(enemy.is_stunned(), "atordoamento trava o inimigo")
	var health_before := enemy.current_health
	enemy._tick_statuses(1.0)
	check(enemy.current_health == health_before - 3, "veneno tira vida por tick")
	enemy.clear_statuses()
	check(not enemy.has_status("poison"), "status pode ser limpo")
	check(not enemy.apply_status("inexistente", 1.0), "status inválido é recusado")
	enemy.queue_free()
	GameState.player_level = 1
	GameState.selected_character_id = "kael"

## Marco 0.53: tarefas semanais, receitas com materiais e ordenação de inventário.
func _test_weekly_and_recipes() -> void:
	while GameState.inventory.size() >= GameState.INVENTORY_LIMIT - 3:
		GameState.inventory.pop_back()
	GameState.week_override = 100
	GameState.weekly_key = ""
	GameState.weekly_progress.clear()
	GameState.ensure_weekly_tasks()
	check(GameState.weekly_progress.size() == GameState.WEEKLY_TASKS.size(), "tarefas semanais criadas")
	var essence_before := GameState.essence
	GameState.register_weekly("bosses")
	check(bool(GameState.weekly_task_state("bosses")["claimed"]), "tarefa semanal de chefe completa")
	check(GameState.essence == essence_before + 30, "tarefa semanal paga essência uma vez")
	GameState.register_weekly("bosses")
	check(GameState.essence == essence_before + 30, "tarefa semanal não paga de novo")
	GameState.week_override = 101
	GameState.ensure_weekly_tasks()
	check(not bool(GameState.weekly_task_state("bosses")["claimed"]), "nova semana reinicia as tarefas")
	GameState.week_override = 0
	GameState.ensure_weekly_tasks()
	GameState.fragments = 4
	GameState.essence = maxi(GameState.essence, 40)
	var inventory_before := GameState.inventory.size()
	var crafted := GameState.craft_recipe("ember_blade")
	check(crafted != null and crafted.slot == "weapon" and crafted.rarity == 3, "receita forja o item pedido")
	check(GameState.fragments == 0, "receita consome os fragmentos")
	check(GameState.inventory.size() == inventory_before + 1, "item da receita entra no inventário")
	check(GameState.craft_recipe("ember_blade") == null, "receita sem materiais é recusada")
	check(GameState.craft_recipe("inexistente") == null, "receita inválida é recusada")
	var first := LootGenerator.create(GameState.item_rng, 10, "ring", 1, GameState.item_sets)
	var second := LootGenerator.create(GameState.item_rng, 10, "amulet", 4, GameState.item_sets)
	GameState.inventory.append(first)
	GameState.inventory.append(second)
	GameState.sort_inventory()
	var ring_index := GameState.inventory.find(first)
	var amulet_index := GameState.inventory.find(second)
	check(ring_index >= 0 and amulet_index >= 0 and amulet_index < ring_index, "ordenação agrupa por slot")
	var fragments_before := GameState.fragments
	var junk := LootGenerator.create(GameState.item_rng, 5, "weapon", 1, GameState.item_sets)
	GameState.inventory.append(junk)
	GameState.salvage_item(junk)
	check(GameState.fragments == fragments_before + 1, "desmontar rende um fragmento")
	check(SaveManager.save_game(), "save grava tarefas semanais e fragmentos")
	GameState.weekly_progress.clear()
	check(SaveManager.load_game(), "load restaura tarefas semanais")
	check(GameState.weekly_key == GameState.current_week_key(), "semana volta do save")

## Save versionado: versão no arquivo, backup e recuperação de JSON corrompido.
func _test_save_versioning() -> void:
	GameState.gold = 1111
	check(SaveManager.save_game(), "save com versão grava")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.save_path))
	check(raw is Dictionary and int((raw as Dictionary).get("version", 0)) == GameState.SAVE_VERSION, "arquivo de save traz a versão atual")
	GameState.gold = 2222
	check(SaveManager.save_game(), "segundo save grava")
	check(FileAccess.file_exists(SaveManager.backup_path()), "backup .bak criado antes de sobrescrever")
	GameState.gold = 0
	var broken := FileAccess.open(SaveManager.save_path, FileAccess.WRITE)
	broken.store_string("{ isto não é json")
	broken.close()
	check(SaveManager.load_game(), "load cai no backup quando o JSON corrompe")
	check(GameState.gold == 1111, "backup restaura o estado anterior")
	check(SaveManager.last_load_used_backup, "load sinaliza o uso do backup")
	check(SaveManager.last_load_version == GameState.SAVE_VERSION, "load expõe a versão lida")
	var future := GameState.to_save_data()
	future["version"] = GameState.SAVE_VERSION + 1
	GameState.reset_from_save(future)
	check(GameState.player_level >= 1 and GameState.selected_character_id != "", "save de versão futura carrega sem quebrar")

## Créditos no jogo: mesma fonte do manifest, exibidos no menu de pausa.
func _test_credits_ui() -> void:
	var lines := AssetCredits.lines()
	check(lines.size() >= 1, "créditos listam os packs importados")
	check("SmallScaleInt" in "\n".join(lines), "créditos trazem o autor do pack atual")
	var pause_scene: PackedScene = load("res://scenes/ui/pause_menu.tscn")
	check(pause_scene != null, "cena do menu carrega para os créditos")
	if pause_scene == null:
		return
	var pause_menu: CanvasLayer = pause_scene.instantiate() as CanvasLayer
	add_child(pause_menu)
	pause_menu.open()
	pause_menu._toggle_credits()
	check("CRÉDITOS DE ASSETS" in pause_menu.credits_label.text, "menu de pausa exibe a seção de créditos")
	check("SmallScaleInt" in pause_menu.credits_label.text, "créditos no jogo citam o autor")
	pause_menu.close()
	pause_menu.queue_free()

## Props determinísticos e overlay de transição.
func _test_props_and_transition() -> void:
	var rect := Rect2(-100, -100, 200, 200)
	var center := Vector2.ZERO
	var doors: Array[Dictionary] = [{"rect": Rect2(86, -8, 12, 16)}]
	check(not PropPlacement.is_valid_spot(Vector2.ZERO, rect, center, doors), "prop não pode ficar no centro da sala")
	check(not PropPlacement.is_valid_spot(Vector2(80, 0), rect, center, doors), "prop não pode cobrir a porta")
	check(PropPlacement.is_valid_spot(Vector2(55, 55), rect, center, doors), "prop aceita canto livre da sala")
	check(not PropPlacement.is_valid_spot(Vector2(190, 0), rect, center, doors), "prop não pode ficar na parede")
	var empty_host := Node2D.new()
	add_child(empty_host)
	var placed := PropPlacement.populate(empty_host, [{"id": 0, "rect": rect, "center": center}], doors, 1234)
	if PropPlacement.list_prop_textures().is_empty():
		check(placed == 0 and empty_host.get_child_count() == 0, "sem PNGs de prop o mundo fica intacto")
	else:
		check(placed >= 1, "props são colocados quando há PNGs")
	empty_host.queue_free()
	check(Transition.get_node_or_null("Overlay") != null, "overlay de transição existe")
	Transition.fade_in(0.0)
	check(Transition.alpha() <= 0.01, "transição começa (e volta) transparente")
	Transition.fade_out(0.0)
	check(Transition.is_covering(), "fade-out instantâneo cobre a tela")
	Transition.fade_in(0.0)
	check(not Transition.is_covering(), "fade-in instantâneo limpa a tela")
	# Fade com duração real exercita o tween do shader (ou do ColorRect no fallback).
	await Transition.fade_out(0.05)
	check(Transition.is_covering(), "fade-out com duração cobre a tela")
	await Transition.fade_in(0.05)
	check(not Transition.is_covering(), "fade-in com duração limpa a tela")
	Transition.flash(Color("#8d2b3a"), 0.05)
	await get_tree().create_timer(0.12).timeout
	check(Transition.alpha() <= 0.01, "flash decai para transparente")

## Piso procedural (Onda 6): FloorPainter e fallback sem atlas.
func _test_floor_painter() -> void:
	# PNGs soltos/spritesheets não são uma configuração de tileset para pintura.
	var has_atlas := FloorPainter.has_atlas()
	check(has_atlas, "atlas de piso curado está configurado (FloorPainter ativo)")
	check(FloorPainter._find_atlas() == FloorPainter.HD_FLOOR, "piso HD Caju é a fonte ativa")
	check(FileAccess.file_exists(FloorPainter.HD_NORMAL), "normal map do piso HD está disponível")
	var host := Node2D.new()
	add_child(host)
	var gen := DungeonGenerator.new()
	var data := gen.generate(12345)
	var rooms: Array[Dictionary] = []
	var corridors: Array[Dictionary] = []
	for r in data["rooms"]:
		rooms.append(r)
	for c in data["corridors"]:
		corridors.append(c)
	var layer := FloorPainter.paint(host, rooms, corridors, 12345)
	if has_atlas:
		check(layer != null, "FloorPainter cria layer quando há atlas")
		check(layer != null and not layer.get_used_cells().is_empty(), "layer tem células pintadas")
		check(layer.z_index == -10, "layer fica abaixo do desenho (z_index -10)")
		check(layer.tile_set.tile_size == Vector2i(512, 512), "piso HD cobre 512 px por tile")
		check(is_equal_approx(FloorPainter.CELL_SIZE * FloorPainter.SCALE, 200.0),
			"atlas HD 1024 px cobre 400 px de mundo")
	else:
		check(layer == null, "sem atlas FloorPainter devolve null (fallback)")
		check(host.get_child_count() == 0, "sem atlas nenhum layer é adicionado")
	# Determinismo: mesma seed → mesmo número de células (0 sem atlas).
	var host2 := Node2D.new()
	add_child(host2)
	var layer2 := FloorPainter.paint(host2, rooms, corridors, 12345)
	var cells1 := 0
	var cells2 := 0
	if layer != null:
		cells1 = layer.get_used_cells().size()
	if layer2 != null:
		cells2 = layer2.get_used_cells().size()
	check(cells1 == cells2, "mesma seed gera mesmo número de células (%d == %d)" % [cells1, cells2])
	host.queue_free()
	host2.queue_free()
	# PropPlacement: escala 2× e prop_scale exposto.
	check(PropPlacement.PROP_SCALE == 2.0, "PropPlacement usa escala 2×")
	# is_valid_spot continua válido com a escala (só geometria).
	var rect := Rect2(-100, -100, 200, 200)
	var center := Vector2.ZERO
	var doors: Array[Dictionary] = [{"rect": Rect2(86, -8, 12, 16)}]
	check(PropPlacement.is_valid_spot(Vector2(55, 55), rect, center, doors), "prop aceita canto livre (escala não afeta geometria)")

## Mapeamento explícito de sprites: arquétipos, classes e NPC.
func _test_sprite_ids() -> void:
	var balance := BalanceData.load_default()
	check(balance != null and not balance.archetypes.is_empty(), "balanceamento carrega os arquétipos")
	var missing: Array[String] = []
	for i in range(balance.archetypes.size()):
		var sprite_id := str(balance.archetype(i).get("sprite_id", ""))
		if sprite_id.is_empty():
			continue
		var path := "res://assets/characters/enemies/" + sprite_id
		if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)):
			missing.append(sprite_id)
	check(missing.is_empty(), "todo sprite_id aponta para pasta de inimigo existente (%s)" % ", ".join(missing))
	var reaver_id := balance.boss_sprite_id("reaver")
	check(reaver_id == str(balance.boss_alt.get("sprite_id", "")), "sprite do chefe alternativo vem do boss_alt")
	check(balance.boss_sprite_id("guardian") == str(balance.boss.get("sprite_id", "")), "chefe padrão usa o sprite_id do boss")
	var classes_ok := true
	for class_id in ["kael", "lyra", "eldrin", "ragnor"]:
		var data := load("res://resources/characters/%s.tres" % class_id) as CharacterClassData
		if data == null:
			classes_ok = false
			continue
		if data.sprite_set != null and data.sprite_set.folder.is_empty():
			classes_ok = false
	check(classes_ok, "classes carregam e sprite_set, quando definido, tem pasta")
	check(load("res://scripts/world/npc.gd") != null, "script de NPC carrega")

## Áudio: todo cue tem stream (arquivo ou síntese) e a troca de faixa funciona.
func _test_audio_streams() -> void:
	var cues := ["slash", "hit", "death", "chest", "door", "trap", "altar", "boss", "level", "secret", "ambient"]
	var missing: Array[String] = []
	for cue in cues:
		if not AudioDirector.has_stream(str(cue)):
			missing.append(str(cue))
	check(missing.is_empty(), "todos os cues têm stream, arquivo ou síntese (%s)" % ", ".join(missing))
	check(AudioDirector.bus_name_for("ambient") == "Music", "ambiente toca no bus de música")
	check(AudioDirector.bus_name_for("hit") == "SFX", "efeitos tocam no bus de SFX")
	AudioDirector.play_music("boss", 0.0)
	check(AudioDirector.current_music_track == "boss", "troca de faixa registra a música do chefe")
	check(AudioDirector.music_player != null and AudioDirector.music_player.playing, "música segue tocando após a troca")
	AudioDirector.play_music("explore", 0.0)
	check(AudioDirector.current_music_track == "explore", "volta para a faixa de exploração")

## Infraestrutura do lote 2 que funciona sem os packs baixados: cues novos,
## ícones, skin, VFX que faltavam e modos de NPC.
func _test_lote2_infrastructure() -> void:
	check(AudioDirector.has_stream("ui_click"), "cue de clique de UI existe")
	check(AudioDirector.has_stream("equip"), "cue de equipar existe")
	check(AudioDirector.has_asset_stream("slash") == AudioDirector.asset_streams.has("slash"),
		"has_asset_stream reflete os arquivos carregados")
	check(AudioDirector.has_asset_stream("ambient") == AudioDirector.asset_streams.has("ambient"),
		"ambiente de arquivo é registrado quando existe")
	check(IconLibrary.skill_path("escudo") == "res://assets/ui/icons/skills/escudo.png",
		"caminho do ícone de habilidade segue a convenção")
	var icons_ok := true
	for class_id in GameState.SKILL_TREE:
		for node in GameState.SKILL_TREE[class_id]:
			if str(node.get("icon", "")).strip_edges().is_empty():
				icons_ok = false
	check(icons_ok, "todo nó da árvore tem ícone semântico")
	var sword := ItemData.new()
	sword.item_name = "Espada Longa"
	sword.slot = "weapon"
	check(IconLibrary.item_icon_id(sword) == "weapon_sword", "palavra-chave do nome escolhe o ícone")
	var relic := ItemData.new()
	relic.item_name = "Relíquia"
	relic.slot = "ring"
	check(IconLibrary.item_icon_id(relic) == "ring", "slot serve de fallback do ícone")
	var skill_texture := IconLibrary.skill_icon("escudo")
	check(skill_texture == null or skill_texture is Texture2D, "ícone ausente não quebra a ficha")
	check(UiSkin.panel_style("panel") != null, "UiSkin monta o painel")
	check(UiSkin.button_style("normal") != null, "UiSkin monta o botão")
	check(UiSkin.panel_style("panel").get_content_margin(SIDE_LEFT) > 0.0, "painel tem margem de conteúdo")
	check(UiSkin.is_using_gothic_ui() == UiSkin.texture_available(UiSkin.GOTHIC_PANEL),
		"UiSkin detecta o painel gótico somente quando o pack existe")
	check(UiSkin.is_using_texture() == (UiSkin.is_using_gothic_ui()
		or UiSkin.texture_available(UiSkin.TEXTURE_ROOT.path_join("panel.png"))),
		"UiSkin preserva a skin atual como fallback da arte gótica")
	if UiSkin.is_using_gothic_ui():
		var gothic_panel := UiSkin.panel_style("panel") as StyleBoxTexture
		check(gothic_panel != null and gothic_panel.texture_margin_left == 64.0
			and gothic_panel.texture_margin_right == 64.0
			and gothic_panel.texture_margin_top == 52.0
			and gothic_panel.texture_margin_bottom == 52.0,
			"painel gótico usa margens 9-slice do guia")
	check(Fx.has("slash_arc"), "VFX de arco tem definição")
	check(Fx.has("hurt_flash"), "VFX de dano tem definição")
	check(Fx.has("shield_break"), "VFX de escudo quebrado tem definição")
	check(Fx.has("fire_impact"), "VFX de impacto de fogo tem definição")
	check(Fx.has("water_bolt"), "VFX de projétil de água tem definição")
	check(Fx.has("fire_loop"), "VFX de fogo em loop (tocha) tem definição")
	# fire_loop loopa; one-shots não loopam.
	var loop_def := Fx.definitions["fire_loop"] as FxDefinition
	check(loop_def != null and loop_def.frames.get_animation_loop("default"), "fire_loop é animação em loop")
	var oneshot_def := Fx.definitions["fire_impact"] as FxDefinition
	check(oneshot_def != null and not oneshot_def.frames.get_animation_loop("default"), "one-shots não loopam")
	# play() devolve nó ativo.
	var fire_node := Fx.play("fire_impact", Vector2.ZERO)
	check(fire_node != null, "fire_impact toca e devolve nó")
	Fx.release_all()
	var arc := Fx.play("slash_arc", Vector2.ZERO)
	check(arc != null, "arco toca com a arte já importada")
	Fx.release_all()
	var npc := DungeonNpc.new()
	add_child(npc)
	var config := CharacterSpriteSet.new()
	config.folder = "res://assets/characters/enemies/1_thug"
	config.row_directions = PackedStringArray(["s", "sw", "w", "nw", "n", "ne", "e", "se"])
	config.target_height = 40.0
	var configured := npc.setup(config.folder, "Teste", config)
	check(configured, "NPC aceita CharacterSpriteSet com ordem própria")
	check(configured and npc.visual.sprite_set == config, "NPC usa a configuração passada")
	check(not npc.setup_static("res://nao_existe.png", "Fantasma"), "NPC estático ignora textura ausente")
	npc.queue_free()

## NPCs emitem loot_message com nome e mensagem contextual ao interagir.
func _test_npc_interact() -> void:
	var texture_path := "res://assets/characters/hero/Idle.png"
	# Ferreiro usa a folha direcional, nunca a spritesheet inteira como Sprite2D.
	var ferreiro := DungeonNpc.new()
	add_child(ferreiro)
	check(ferreiro.setup("res://assets/characters/hero", "Ferreiro"), "setup monta o NPC Ferreiro com spritesheet")
	check(ferreiro.visual is DirectionalSprite, "Ferreiro usa sprite direcional recortado")
	check(ferreiro.visual.sprite_frames != null
		and ferreiro.visual.sprite_frames.has_animation("idle_s")
		and ferreiro.visual.sprite_frames.get_frame_count("idle_s") > 0,
		"Ferreiro tem frame individual de idle")
	var ferreiro_frame := ferreiro.visual.sprite_frames.get_frame_texture("idle_s", 0) as AtlasTexture
	check(ferreiro_frame != null and ferreiro_frame.region.size == Vector2(128, 128),
		"frame do Ferreiro recorta apenas um tile da spritesheet")
	check(ferreiro.is_in_group("npcs"), "NPC Ferreiro entra no grupo npcs")
	GameState.essence = 0
	var ferreiro_poor := {"msg": ""}
	var handler_poor := func(message: String) -> void:
		ferreiro_poor["msg"] = message
	GameState.loot_message.connect(handler_poor)
	ferreiro.interact()
	GameState.loot_message.disconnect(handler_poor)
	check(ferreiro_poor["msg"] == "Ferreiro: traga 20 essência e forjo uma arma.", "Ferreiro pede essência quando falta")
	check(not ferreiro.hook_used, "Ferreiro não consome o gancho sem essência")
	GameState.essence = 100
	var inv_before := GameState.inventory.size()
	var essence_before := GameState.essence
	var ferreiro_ok := {"msg": ""}
	var handler_ok := func(message: String) -> void:
		ferreiro_ok["msg"] = message
	GameState.loot_message.connect(handler_ok)
	ferreiro.interact()
	GameState.loot_message.disconnect(handler_ok)
	check(ferreiro_ok["msg"].begins_with("Ferreiro: ") and "forjado" in ferreiro_ok["msg"], "Ferreiro forja e emite mensagem contextual")
	check(ferreiro.hook_used, "Ferreiro consome o gancho após forjar")
	check(GameState.inventory.size() == inv_before + 1, "forja do Ferreiro adiciona item ao inventário")
	check(GameState.essence == essence_before - 20, "forja do Ferreiro cobra 20 essência")
	# Segunda conversa não repete a forja.
	var ferreiro_again := {"msg": ""}
	var handler_again := func(message: String) -> void:
		ferreiro_again["msg"] = message
	GameState.loot_message.connect(handler_again)
	ferreiro.interact()
	GameState.loot_message.disconnect(handler_again)
	check(ferreiro_again["msg"] == "Ferreiro: Já conversamos. Boa sorte na masmorra.", "Ferreiro não forja duas vezes")
	ferreiro.queue_free()
	for entry in [
		{"name": "Guarda", "expected": "Guarda: A masmorra é perigosa. Mantenha a guarda alta."},
		{"name": "Viajante", "expected": "Viajante: Cuidado com as salas escuras. Nem tudo que brilha é tesouro."},
	]:
		var npc := DungeonNpc.new()
		add_child(npc)
		var configured := npc.setup_static(texture_path, str(entry["name"]))
		check(configured, "setup_static monta o NPC %s" % entry["name"])
		check(npc.is_in_group("npcs"), "NPC %s entra no grupo npcs" % entry["name"])
		var captured := {"msg": ""}
		var handler := func(message: String) -> void:
			captured["msg"] = message
		GameState.loot_message.connect(handler)
		npc.interact()
		GameState.loot_message.disconnect(handler)
		check(captured["msg"] == str(entry["expected"]), "interact() de %s emite mensagem contextual" % entry["name"])
		check(captured["msg"].begins_with(str(entry["name"]) + ":"), "interact() inclui o nome do NPC")
		npc.queue_free()

## Loja do Ferreiro: compra por slot/raridade pagando ouro ou essência.
func _test_ferreiro_shop() -> void:
	var saved_gold := GameState.gold
	var saved_essence := GameState.essence
	var saved_inventory := GameState.inventory.duplicate()
	GameState.inventory.clear()
	GameState.gold = 0
	GameState.essence = 0
	check(GameState.shop_buy("weapon", ItemData.Rarity.RARE, true) == null, "loja falha sem ouro")
	check(GameState.shop_buy("weapon", ItemData.Rarity.RARE, false) == null, "loja falha sem essência")
	GameState.gold = 100
	check(GameState.shop_buy("shield", ItemData.Rarity.RARE, true) == null, "loja rejeita slot inválido")
	check(GameState.shop_buy("weapon", ItemData.Rarity.NORMAL, true) == null, "loja rejeita raridade normal")
	GameState.gold = 100
	var inv_before := GameState.inventory.size()
	var gold_before := GameState.gold
	var bought_gold := GameState.shop_buy("armor", ItemData.Rarity.RARE, true, true)
	check(bought_gold != null, "loja compra item por ouro")
	check(bought_gold != null and bought_gold.slot == "armor", "compra por ouro respeita o slot")
	check(GameState.inventory.size() == inv_before + 1, "compra por ouro adiciona item")
	check(GameState.gold == gold_before - GameState.shop_gold_cost(ItemData.Rarity.RARE), "compra por ouro cobra o preço")
	GameState.essence = 100
	var inv_before2 := GameState.inventory.size()
	var essence_before2 := GameState.essence
	var bought_essence := GameState.shop_buy("ring", ItemData.Rarity.LEGENDARY, false, true)
	check(bought_essence != null, "loja compra item por essência")
	check(bought_essence != null and bought_essence.rarity == ItemData.Rarity.LEGENDARY, "compra por essência respeita a raridade")
	check(GameState.inventory.size() == inv_before2 + 1, "compra por essência adiciona item")
	check(GameState.essence == essence_before2 - GameState.craft_cost(ItemData.Rarity.LEGENDARY), "compra por essência cobra CRAFT_COST")
	GameState.gold = saved_gold
	GameState.essence = saved_essence
	GameState.inventory = saved_inventory

## Ferreiro via DungeonNpc.interact(): escolha ouro/essência.
func _test_npc_shop_choice() -> void:
	var saved_gold := GameState.gold
	var saved_essence := GameState.essence
	var saved_inventory := GameState.inventory.duplicate()
	var texture_path := "res://assets/characters/hero/Idle.png"
	# Ouro
	var ferreiro_gold := DungeonNpc.new()
	add_child(ferreiro_gold)
	check(ferreiro_gold.setup_static(texture_path, "Ferreiro"), "Ferreiro (ouro) monta via setup_static")
	ferreiro_gold.shop_slot = "armor"
	ferreiro_gold.shop_rarity = ItemData.Rarity.RARE
	ferreiro_gold.shop_use_gold = true
	GameState.gold = 0
	GameState.essence = 0
	GameState.inventory.clear()
	var poor_msg := {"v": ""}
	var h_poor := func(message: String) -> void:
		poor_msg["v"] = message
	GameState.loot_message.connect(h_poor)
	ferreiro_gold.interact()
	GameState.loot_message.disconnect(h_poor)
	var expected_poor_gold := "Ferreiro: traga %d ouro e vendo uma armadura." % GameState.shop_gold_cost(ItemData.Rarity.RARE)
	check(poor_msg["v"] == expected_poor_gold, "Ferreiro (ouro) pede ouro quando falta")
	check(not ferreiro_gold.hook_used, "Ferreiro (ouro) não consome gancho sem ouro")
	GameState.gold = 200
	var inv_before := GameState.inventory.size()
	var gold_before := GameState.gold
	var ok_msg := {"v": ""}
	var h_ok := func(message: String) -> void:
		ok_msg["v"] = message
	GameState.loot_message.connect(h_ok)
	ferreiro_gold.interact()
	GameState.loot_message.disconnect(h_ok)
	check(ok_msg["v"].begins_with("Ferreiro: ") and "comprado" in ok_msg["v"], "Ferreiro (ouro) compra e emite mensagem contextual")
	check(ferreiro_gold.hook_used, "Ferreiro (ouro) consome gancho após comprar")
	check(GameState.inventory.size() == inv_before + 1, "compra por ouro via NPC adiciona item")
	check(GameState.gold == gold_before - GameState.shop_gold_cost(ItemData.Rarity.RARE), "compra por ouro via NPC cobra o preço")
	ferreiro_gold.queue_free()
	# Essência
	var ferreiro_ess := DungeonNpc.new()
	add_child(ferreiro_ess)
	check(ferreiro_ess.setup_static(texture_path, "Ferreiro"), "Ferreiro (essência) monta via setup_static")
	ferreiro_ess.shop_slot = "ring"
	ferreiro_ess.shop_rarity = ItemData.Rarity.LEGENDARY
	ferreiro_ess.shop_use_gold = false
	GameState.gold = 0
	GameState.essence = 0
	GameState.inventory.clear()
	var poor2 := {"v": ""}
	var h_poor2 := func(message: String) -> void:
		poor2["v"] = message
	GameState.loot_message.connect(h_poor2)
	ferreiro_ess.interact()
	GameState.loot_message.disconnect(h_poor2)
	var expected_poor_ess := "Ferreiro: traga %d essência e forjo um anel." % GameState.craft_cost(ItemData.Rarity.LEGENDARY)
	check(poor2["v"] == expected_poor_ess, "Ferreiro (essência) pede essência quando falta")
	check(not ferreiro_ess.hook_used, "Ferreiro (essência) não consome gancho sem essência")
	GameState.essence = 200
	var inv_before2 := GameState.inventory.size()
	var ess_before2 := GameState.essence
	var ok2 := {"v": ""}
	var h_ok2 := func(message: String) -> void:
		ok2["v"] = message
	GameState.loot_message.connect(h_ok2)
	ferreiro_ess.interact()
	GameState.loot_message.disconnect(h_ok2)
	check(ok2["v"].begins_with("Ferreiro: ") and "forjado" in ok2["v"], "Ferreiro (essência) forja e emite mensagem contextual")
	check(ferreiro_ess.hook_used, "Ferreiro (essência) consome gancho após forjar")
	check(GameState.inventory.size() == inv_before2 + 1, "forja por essência via NPC adiciona item")
	check(GameState.essence == ess_before2 - GameState.craft_cost(ItemData.Rarity.LEGENDARY), "forja por essência via NPC cobra o custo")
	ferreiro_ess.queue_free()
	GameState.gold = saved_gold
	GameState.essence = saved_essence
	GameState.inventory = saved_inventory

## Pool de VFX: registro, reprodução, limite e no-op sem definição.
func _test_fx_director() -> void:
	var frames := SpriteFrames.new()
	if not frames.has_animation("default"):
		frames.add_animation("default")
	frames.set_animation_speed("default", 12.0)
	var image := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 1, 1, 1))
	frames.add_frame("default", ImageTexture.create_from_image(image))
	frames.add_frame("default", ImageTexture.create_from_image(image))
	var def := FxDefinition.new()
	def.id = "test_spark"
	def.frames = frames
	def.z_index = 9
	def.rotate_to_direction = false
	check(Fx.register(def), "Fx aceita definição com frames")
	check(Fx.has("test_spark"), "Fx lista o efeito registrado")
	check(Fx.has("hit_spark") and Fx.has("death_burst"), "VFX reais dos packs instalados carregam no Fx")
	var node := Fx.play("test_spark", Vector2(40, 40))
	check(node != null and node.visible, "Fx toca o efeito no mundo")
	if node != null:
		check(node.z_index == 9, "Fx respeita o z_index da definição")
	check(Fx.active_count() >= 1, "Fx conta o efeito ativo")
	check(Fx.play("nao_existe", Vector2.ZERO) == null, "Fx ignora id sem definição")
	check(Fx.request_count("nao_existe") == 1, "Fx registra pedidos para diagnóstico")
	for i in range(Fx.MAX_ACTIVE + 5):
		Fx.play("test_spark", Vector2(i, i))
	check(Fx.active_count() <= Fx.MAX_ACTIVE, "Fx limita o pool de efeitos")
	Fx.release_all()
	check(Fx.active_count() == 0, "Fx libera os efeitos ativos")
	Fx.definitions.erase("test_spark")

## Manifest de assets: schema, caminhos importados e cobertura das pastas de pack.
func _test_asset_manifest() -> void:
	const MANIFEST := "res://data/assets_manifest.json"
	const CREDITS := "res://docs/CREDITS.md"
	check(FileAccess.file_exists(MANIFEST), "manifest de assets existe")
	if not FileAccess.file_exists(MANIFEST):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	check(typeof(parsed) == TYPE_DICTIONARY, "manifest de assets é JSON válido")
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var manifest := parsed as Dictionary
	var packs: Array = manifest.get("packs", [])
	check(packs.size() >= 10, "manifest lista os packs analisados")
	var allowed: Array[String] = ["cc0", "cc-by", "custom-commercial", "engine"]
	var fields_ok := true
	var imported_paths: Array[String] = []
	var credit_required: Array[String] = []
	var imported_count := 0
	for raw in packs:
		if typeof(raw) != TYPE_DICTIONARY:
			fields_ok = false
			continue
		var entry := raw as Dictionary
		for field in ["id", "name", "author", "license", "url"]:
			if str(entry.get(field, "")).strip_edges().is_empty():
				fields_ok = false
		if not allowed.has(str(entry.get("license", ""))):
			fields_ok = false
		if str(entry.get("status", "")) != "imported":
			continue
		imported_count += 1
		var paths: Array = entry.get("paths", [])
		if paths.is_empty():
			fields_ok = false
		for raw_path in paths:
			var path := str(raw_path)
			imported_paths.append(path)
			if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)):
				fields_ok = false
				print("FAIL: caminho do pack não existe: ", path)
		if bool(entry.get("requires_credit", false)):
			credit_required.append(str(entry.get("name", "")))
	check(fields_ok, "todo pack tem id, nome, autor, licença válida, URL e caminho existente")
	check(imported_count >= 1, "há pelo menos um pack importado registrado")
	var uncovered: Array[String] = []
	for root in [
		"res://assets/vfx",
		"res://assets/props",
		"res://assets/audio/sfx",
		"res://assets/audio/music",
		"res://assets/characters/npcs",
		"res://assets/characters/bosses",
		"res://assets/tilesets/dungeon",
		"res://assets/characters/enemies",
	]:
		_collect_uncovered_asset_dirs(str(root), imported_paths, uncovered)
	check(uncovered.is_empty(), "toda pasta de pack tem entrada no manifest (%s)" % ", ".join(uncovered))
	check(FileAccess.file_exists(CREDITS), "docs/CREDITS.md existe")
	if FileAccess.file_exists(CREDITS):
		var credits_text := FileAccess.get_file_as_string(CREDITS)
		for pack_name in credit_required:
			check(pack_name in credits_text, "crédito obrigatório presente: %s" % pack_name)

## Percorre subpastas de assets e coleta as que não estão cobertas por um caminho do manifest.
func _collect_uncovered_asset_dirs(root: String, covered: Array[String], out: Array[String]) -> void:
	var dir := DirAccess.open(root)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir() and not entry.begins_with("."):
			var child := root.path_join(entry)
			var is_covered := false
			for path in covered:
				if child == path or child.begins_with(path + "/"):
					is_covered = true
					break
			if not is_covered:
				out.append(child)
			_collect_uncovered_asset_dirs(child, covered, out)
		entry = dir.get_next()
	dir.list_dir_end()

## Texto de todas as labels da ficha (inclusive dentro de linhas).
func _sheet_text(sheet: CanvasLayer) -> String:
	var texts: Array[String] = []
	_collect_sheet_labels(sheet.content, texts)
	return " | ".join(texts)

## A ficha agrupa habilidades em cartões (VBox dentro de HBox): coleta recursiva.
func _collect_sheet_labels(node: Node, out: Array[String]) -> void:
	for child in node.get_children():
		if child is RichTextLabel:
			out.append((child as RichTextLabel).get_parsed_text())
		elif child is Label:
			out.append((child as Label).text)
		_collect_sheet_labels(child, out)

func _make_test_item(name: String, slot: String, rarity: int, power: int, affixes: Array, set_id: String = "") -> ItemData:
	var item := ItemData.new()
	item.id = name
	item.item_name = name
	item.slot = slot
	item.rarity = rarity
	item.base_power = power
	item.set_id = set_id
	for affix in affixes:
		item.affixes.append({"stat": str(affix[0]), "value": int(affix[1])})
	return item

func _action_has_physical_key(action: String, keycode: int) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == keycode:
			return true
	return false

func _count_projectiles(world: Node) -> int:
	var total := 0
	for child in world.get_children():
		if child is Projectile:
			total += 1
	return total

func _room_doors_closed(world: Node, room_id: int) -> bool:
	for door in world.doors:
		if int(door["room"]) == room_id and bool(door["closed"]):
			return true
	return false
