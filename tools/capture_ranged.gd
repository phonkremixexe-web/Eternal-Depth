extends Node

## Vitrine de ameaça à distância: elite, atirador mirando e projétil em voo.
##   godot --path . res://tools/capture_ranged.tscn
## Gera screenshots/ranged.png.

func _ready() -> void:
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	main.player.global_position = main.rooms[0]["center"]
	main.player.facing = Vector2.RIGHT
	main.player.camera.zoom = Vector2(1.15, 1.15)
	main.player.camera.position_smoothing_enabled = false
	var shooter: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(215, -46), 0, 3)
	var elite: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(-96, 46), 0, 1, true)
	# Mira determinística no atirador (o mouse real está onde o usuário deixou o cursor).
	main.player.aim_point_override = shooter.global_position
	var shots := 0
	for i in range(200):
		await get_tree().physics_frame
		shots = _count_projectiles(main)
		if shots > 0:
			break
	for i in range(2):
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/ranged.png")
	print("RANGED_SAVED: ", error, " size=", image.get_size(), " elite=", elite.is_elite, " elite_hp=", elite.max_health, " tiros=", _count_projectiles(main), " mira=", shooter.shot_windup > 0.0)
	get_tree().quit(0 if error == OK else 1)

func _count_projectiles(world: Node) -> int:
	var total := 0
	for child in world.get_children():
		if child is Projectile:
			total += 1
	return total
