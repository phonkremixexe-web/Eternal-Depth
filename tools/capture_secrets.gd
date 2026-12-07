extends Node

## Vitrine de segredos: parede rachada, altar ativo no HUD e chave do andar.
##   godot --path . res://tools/capture_secrets.tscn
## Gera screenshots/secrets.png.

func _ready() -> void:
	# Save isolado: a vitrine não pode ler nem escrever o save do jogador.
	SaveManager.save_path = "user://capture_secrets.json"
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	# Semente fixa: a vitrine precisa mostrar sempre o mesmo andar.
	GameState.dungeon_seed = 15504
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	main.player.camera.position_smoothing_enabled = false
	main.player.camera.zoom = Vector2(1.05, 1.05)
	# A vitrine fixa a direção da parede; a mira do mouse sobrescreveria o facing.
	main.player.aim_with_mouse = false
	GameState.add_key(1)
	# Usa o altar mais próximo para o buff aparecer no HUD.
	var altar_index := 0
	if not main.altars.is_empty():
		main.player.global_position = main.altars[altar_index]["position"]
		await get_tree().physics_frame
		main._activate_altar(altar_index)
	# A foto fica na parede secreta, com o herói pronto para quebrá-la.
	if main.secret_wall != null and is_instance_valid(main.secret_wall):
		var wall_pos: Vector2 = main.secret_wall.global_position
		main.player.global_position = wall_pos + Vector2(-64, 12)
		main.player.facing = Vector2.RIGHT
		main.player.try_attack()
	for i in range(14):
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/secrets.png")
	print("SECRETS_SAVED: ", error, " size=", image.get_size(), " chaves=", GameState.keys, " parede=", main.secret_wall != null, " altares=", main.altars.size(), " buffs=", GameState.active_buffs.keys(), " porta=", not main.key_door.is_empty())
	get_tree().quit(0 if error == OK else 1)
