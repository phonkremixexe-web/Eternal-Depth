extends Node

## Captura da UI gótica isolada da Fase 1.
## Uso: godot --path . res://tools/capture_phase1_ui.tscn

const OUTPUT_PATH := "res://screenshots/phase1_gothic_hud.png"

func _ready() -> void:
	SaveManager.save_path = "user://capture_phase1_ui_save.json"
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	main.player.global_position = main.rooms[0]["center"]
	main.player.camera.zoom = Vector2(0.85, 0.85)
	main.player.camera.position_smoothing_enabled = false
	var hud: Node = main.get_node("HUD")
	hud.set("toast_time", 0.0)
	(hud.get_node("ToastLabel") as Label).text = ""
	for _frame in range(30):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(OUTPUT_PATH)
	print("PHASE1_UI_CAPTURE: %s error=%d size=%s gothic=%s" % [
		OUTPUT_PATH, error, str(image.get_size()), str(UiSkin.is_using_gothic_ui())
	])
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	get_tree().quit(0 if error == OK and UiSkin.is_using_gothic_ui() else 1)
