extends Node

## Captura determinística da integração Fase 2 (piso, paredes e luzes).

const OUTPUT_PATH := "res://screenshots/phase2_hd_environment.png"

func _ready() -> void:
	SaveManager.save_path = "user://capture_phase2_hd_save.json"
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	GameState.dungeon_seed = 314159
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	main.player.global_position = main.rooms[0]["center"] + Vector2(0, 32)
	main.player.camera.zoom = Vector2(0.86, 0.86)
	main.player.camera.position_smoothing_enabled = false
	var hud: Node = main.get_node("HUD")
	hud.set("toast_time", 0.0)
	(hud.get_node("ToastLabel") as Label).text = ""
	for _frame in range(36):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(OUTPUT_PATH)
	print("PHASE2_HD_CAPTURE: %s error=%d size=%s floor_hd=%s torches=%d" % [
		OUTPUT_PATH, error, str(image.get_size()),
		str(main.floor_layer != null and FloorPainter._find_atlas() == FloorPainter.HD_FLOOR),
		main._torch_lights.size()
	])
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	get_tree().quit(0 if error == OK else 1)
