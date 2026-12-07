extends Node

## Captura única da sala de combate com a escala compacta da UI v3.

const OUTPUT_PATH := "res://screenshots/v3_combat_combined.png"

func _ready() -> void:
	SaveManager.save_path = "user://capture_v3_combat_save.json"
	GameState.selected_character_id = "kael"
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	for _frame in range(3):
		await get_tree().process_frame
	var combat_room: Dictionary = {}
	for room in main.rooms:
		if str(room.get("type", "")) == "combat":
			combat_room = room
			break
	if combat_room.is_empty():
		push_error("Sala de combate não encontrada para captura.")
		get_tree().quit(1)
		return
	main.player.global_position = combat_room["center"]
	main.player.camera.zoom = Vector2(1.75, 1.75)
	main.player.camera.position_smoothing_enabled = false
	main.player.aim_with_mouse = false
	var target: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(142, -8), 0)
	var chaser: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(-150, 16), 0)
	main.player.aim_point_override = target.global_position
	var hud: Node = main.get_node("HUD")
	hud.set("toast_time", 0.0)
	(hud.get_node("ToastLabel") as Label).text = ""
	for _frame in range(6):
		await get_tree().process_frame
	main.player.attack_timer = 0.0
	main.player.try_attack()
	for _frame in range(9):
		await get_tree().physics_frame
	for _frame in range(150):
		await get_tree().physics_frame
		if chaser.chaser_windup > 0.16 and chaser.chaser_windup < 0.30:
			break
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(OUTPUT_PATH)
	print("V3_COMBAT_CAPTURE: %s error=%d size=%s kael_height=%.0f zoom=%.2f floor_scale=%.5f" % [
		OUTPUT_PATH, error, str(image.get_size()), PlayerCharacter.KAEL_HD_SPRITE_HEIGHT,
		main.player.camera.zoom.x, FloorPainter.SCALE
	])
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	get_tree().quit(0 if error == OK else 1)
