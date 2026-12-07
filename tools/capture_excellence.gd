extends Node

## Vitrine da Excelência (pós-60): pontos, trilhas e dificuldade na ficha.
##   godot --path . res://tools/capture_excellence.tscn
## Gera screenshots/excellence.png.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Save isolado: a vitrine não pode ler nem escrever o save do jogador.
	SaveManager.save_path = "user://capture_excellence_save.json"
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	GameState.player_level = GameState.MAX_LEVEL
	GameState.player_xp = 120
	GameState.attribute_points = 4
	GameState.excellence_level = 3
	GameState.excellence_points = 2
	GameState.excellence = {"damage": 1, "health": 1, "defense": 0}
	GameState.set_difficulty(1)
	var sheet: CanvasLayer = main.get_node("CharacterSheet")
	sheet.open()
	for i in range(6):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/excellence.png")
	print("EXCELLENCE_SAVED: ", error, " size=", image.get_size(), " aberta=", sheet.visible, " escala=", GameState.difficulty_scale())
	get_tree().paused = false
	get_tree().quit(0 if error == OK else 1)
