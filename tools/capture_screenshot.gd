extends Node

## Captura um PNG do jogo rodando para inspeção visual (roda com janela):
##   godot --path . res://tools/capture_screenshot.tscn

func _ready() -> void:
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	var moved := false
	for room in main.rooms:
		if String(room["type"]) == "combat" and int(room["enemies_alive"]) > 0:
			main.player.global_position = room["center"] + Vector2(0, 80)
			moved = true
			break
	if not moved:
		main.player.global_position = main.rooms[0]["center"]
	main.player.camera.zoom = Vector2(0.85, 0.85)
	main.player.camera.position_smoothing_enabled = false
	for i in range(25):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/gameplay.png")
	print("CAPTURE_SAVED: ", error, " size=", image.get_size())
	get_tree().quit(0 if error == OK else 1)
