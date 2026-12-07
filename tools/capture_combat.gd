extends Node

## Vitrine de combate: prepara um ataque do herói e um golpe telegrafado de vilão.
##   godot --path . res://tools/capture_combat.tscn
## Gera screenshots/combat.png com arco do golpe, número de dano e telegraph.

func _ready() -> void:
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	main.player.global_position = main.rooms[0]["center"]
	main.player.facing = Vector2.RIGHT
	main.player.camera.zoom = Vector2(1.3, 1.3)
	main.player.camera.position_smoothing_enabled = false
	var target: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(72, -8), 0)
	var chaser: DungeonEnemy = main._spawn_enemy(main.player.global_position + Vector2(-66, 16), 0)
	# Mira determinística no alvo (o mouse real está onde o usuário deixou o cursor).
	main.player.aim_point_override = target.global_position
	for i in range(6):
		await get_tree().process_frame
	main.player.attack_timer = 0.0
	main.player.try_attack()
	for i in range(9):
		await get_tree().physics_frame
	for i in range(150):
		await get_tree().physics_frame
		if chaser.chaser_windup > 0.16 and chaser.chaser_windup < 0.30:
			break
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/combat.png")
	print("COMBAT_SAVED: ", error, " size=", image.get_size(), " dano_aplicado=", target.max_health - target.current_health, " telegraph=", chaser.chaser_windup > 0.0)
	get_tree().quit(0 if error == OK else 1)
