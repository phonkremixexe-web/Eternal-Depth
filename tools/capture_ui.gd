extends Node

## Vitrine de menus: pausa/opções e resumo de fim de andar.
##   godot --path . res://tools/capture_ui.tscn
## Gera screenshots/pause.png e screenshots/floor_summary.png.

var _failures: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = "user://capture_save.json"
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	GameState.add_gold(240)
	GameState.add_xp(70)
	var pause_menu: CanvasLayer = main.get_node("PauseMenu")
	pause_menu.open()
	pause_menu._toggle_options()
	for i in range(8):
		await get_tree().process_frame
	await _save_frame("res://screenshots/pause.png", "pause")
	# Painel de remapeamento de teclas.
	pause_menu._toggle_controls()
	for i in range(8):
		await get_tree().process_frame
	await _save_frame("res://screenshots/controls.png", "controls")
	pause_menu.close()
	await get_tree().process_frame

	# Fim de andar: derruba o chefe pela via real (sala do chefe sem inimigos vivos).
	var boss_room := -1
	for room in main.rooms:
		if String(room["type"]) == "boss":
			boss_room = int(room["id"])
			break
	if boss_room < 0:
		_failures.append("sem sala de chefe")
	else:
		main.player.global_position = main.rooms[boss_room]["center"]
		main._update_room_occupancy()
		for i in range(24):
			await get_tree().physics_frame
		if is_instance_valid(main.boss):
			main.boss.take_damage(999999)
		else:
			main.rooms[boss_room]["enemies_alive"] = 1
			main._on_enemy_defeated(main.player.global_position, 10, boss_room)
	for i in range(90):
		await get_tree().process_frame
	await _save_frame("res://screenshots/floor_summary.png", "summary")
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	get_tree().paused = false
	AudioDirector.stop_all()
	get_tree().quit(0 if _failures.is_empty() else 1)

func _save_frame(path: String, label: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png(path)
	if error != OK:
		_failures.append("%s: erro %d" % [label, error])
	print("CAPTURE_%s: %d size=%s" % [label.to_upper(), error, str(image.get_size())])
