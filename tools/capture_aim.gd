extends Node

## Vitrine da mira pelo mouse: o herói anda para a direita mas encara e ataca o alvo
## apontado à esquerda (o cursor). Gera screenshots/aim.png.
##   godot --path . res://tools/capture_aim.tscn

func _ready() -> void:
	SaveManager.save_path = "user://capture_aim_save.json"
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	main.player.global_position = main.rooms[0]["center"]
	main.player.camera.zoom = Vector2(1.35, 1.35)
	main.player.camera.position_smoothing_enabled = false
	var target: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(-66, -4), 0)
	for i in range(4):
		await get_tree().physics_frame
	# O cursor está sobre o alvo à esquerda; o herói continua andando para a direita.
	main.player.aim_point_override = target.global_position
	main.player.attack_timer = 0.0
	Input.action_press("move_right")
	for i in range(2):
		await get_tree().physics_frame
	Input.action_release("move_right")
	main.player.try_attack()
	for i in range(9):
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/aim.png")
	var aim_screen: Vector2 = main.player.facing.rotated(-main.player.camera.global_rotation)
	print("AIM_SAVED: ", error, " size=", image.get_size(), " facing=", main.player.facing, " setor=", DirectionalSprite.direction_sector(aim_screen), " dano=", target.max_health - target.current_health)
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	Input.action_release("move_right")
	get_tree().quit(0 if error == OK else 1)
