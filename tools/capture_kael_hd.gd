extends Node

## Teste controlado do Kael HD: seleção e dois tamanhos na gameplay.
## Executar com janela: godot --path . res://tools/capture_kael_hd.tscn

const SELECT_SCENE := "res://scenes/ui/character_select.tscn"
const MAIN_SCENE := "res://scenes/main/main.tscn"
const KAEL_CLASS := "res://resources/characters/kael.tres"
const KAEL_HD_SPRITES := {
	"s": "res://assets/characters/caju_hd/kael_sul.png",
	"n": "res://assets/characters/caju_hd/kael_norte.png",
	"e": "res://assets/characters/caju_hd/kael_leste.png",
	"w": "res://assets/characters/caju_hd/kael_oeste.png",
}
const SCREENSHOT_SELECTION := "res://screenshots/kael_hd_selection.png"
const WALK_PHASES := [
	{"name": "inicio", "phase": 0.0},
	{"name": "meio", "phase": PI / 2.0},
	{"name": "fim", "phase": 3.4},
]
const LARGE_ZOOM := 2.25

var capture_errors := 0

func _ready() -> void:
	SaveManager.save_path = "user://capture_kael_hd_save.json"
	GameState.selected_character_id = "kael"
	await _capture_selection()
	await _capture_gameplay_scales()
	get_tree().quit(1 if capture_errors > 0 else 0)

func _capture_selection() -> void:
	var selection: Node = load(SELECT_SCENE).instantiate()
	add_child(selection)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_save_viewport(SCREENSHOT_SELECTION)
	selection.queue_free()
	await get_tree().process_frame

func _capture_gameplay_scales() -> void:
	var main: Variant = load(MAIN_SCENE).instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().physics_frame
	var kael := load(KAEL_CLASS) as CharacterClassData
	if kael == null or main.player == null:
		push_error("Não foi possível configurar o Kael no mundo.")
		capture_errors += 1
		return
	main.player.configure_class(kael)
	main.player.aim_with_mouse = false
	main.player.facing = Vector2.DOWN
	main.player.camera.position_smoothing_enabled = false

	var target_room: Dictionary = {}
	for room in main.rooms:
		if str(room.get("type", "")) == "combat" and int(room.get("enemies_alive", 0)) > 0:
			target_room = room
			break
	if target_room.is_empty() and not main.rooms.is_empty():
		target_room = main.rooms[0]
	if target_room.is_empty():
		push_error("Andar sem sala para capturar o Kael.")
		capture_errors += 1
		return
	main.player.global_position = target_room.get("center", Vector2.ZERO) + Vector2(0, 48)

	main.player.camera.zoom = Vector2.ONE * LARGE_ZOOM
	main.player.visual.apply_still_directions(KAEL_HD_SPRITES, 120.0 / LARGE_ZOOM)
	main.process_mode = Node.PROCESS_MODE_DISABLED
	await _capture_walk_sequence(main.player, "120px", Vector2.RIGHT)

	main.player.camera.zoom = Vector2.ONE
	main.player.visual.apply_still_directions(KAEL_HD_SPRITES, 72.0)
	await _capture_walk_sequence(main.player, "72px", Vector2.RIGHT)

func _capture_walk_sequence(player: PlayerCharacter, scale_name: String, direction: Vector2) -> void:
	var screen_direction := direction.rotated(-player.camera.global_rotation).normalized()
	for pose in WALK_PHASES:
		player.visual.play_state("walk", screen_direction)
		player.visual.apply_still_walk_motion(screen_direction, float(pose["phase"]), true)
		await _wait_for_render(4)
		_save_viewport("res://screenshots/kael_hd_walk_%s_%s.png" % [scale_name, pose["name"]])

func _wait_for_render(frame_count: int) -> void:
	for _frame in range(frame_count):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _save_viewport(path: String) -> void:
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(path)
	if error != OK:
		push_error("Falha ao salvar captura %s: %s" % [path, error])
		capture_errors += 1
	else:
		print("KAEL_HD_CAPTURE %s (%s)" % [path, image.get_size()])
