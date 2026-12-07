extends Node

## Vitrine de esquiva: herói rolando com i-frames e a barra de stamina no HUD.
##   godot --path . res://tools/capture_dodge.tscn
## Gera screenshots/dodge.png.

func _ready() -> void:
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	main.player.global_position = main.rooms[0]["center"]
	main.player.facing = Vector2.RIGHT
	main.player.camera.zoom = Vector2(1.3, 1.3)
	main.player.camera.position_smoothing_enabled = false
	var chaser: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(74, 6), 0)
	for i in range(6):
		await get_tree().process_frame
	var started: bool = main.player.try_dodge(Vector2.RIGHT)
	for i in range(7):
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/dodge.png")
	print("DODGE_SAVED: ", error, " iniciou=", started, " rolando=", main.player.is_dodging, " stamina=%.0f" % main.player.stamina, " telegraph=", chaser.chaser_windup > 0.0)
	get_tree().quit(0 if error == OK else 1)
