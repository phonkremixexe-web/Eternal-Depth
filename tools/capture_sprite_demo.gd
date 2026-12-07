extends Node

## Demonstração do pipeline de sprites 8 direções sem arte de terceiros:
## gera folhas sintéticas (8 direções x 4 frames), aplica no herói e nos inimigos
## e salva `screenshots/sprite_pipeline_test.png`. Roda com janela:
##   godot --path . res://tools/capture_sprite_demo.tscn

const CELL := 48

func _generate_sheet(path: String, frames: int, base_hue: float) -> void:
	var image := Image.create_empty(CELL * frames, CELL * 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for row in range(8):
		for column in range(frames):
			var color := Color.from_hsv(fmod(base_hue + float(row) / 16.0, 1.0), 0.6, 0.9, 1.0)
			var origin := Vector2i(column * CELL, row * CELL)
			image.fill_rect(Rect2i(origin + Vector2i(14, 8), Vector2i(20, 34)), Color(0.08, 0.07, 0.08))
			image.fill_rect(Rect2i(origin + Vector2i(15, 9), Vector2i(18, 30)), color)
			image.fill_rect(Rect2i(origin + Vector2i(18, 12), Vector2i(12, 10)), color.lightened(0.35))
	image.save_png(ProjectSettings.globalize_path(path))

func _ready() -> void:
	for state_file in [["Idle.png", 4], ["Walk.png", 6], ["Attack1.png", 5]]:
		_generate_sheet("user://sprite_test/%s" % state_file[0], int(state_file[1]), 0.55)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://sprite_enemy"))
	for state_file in [["Idle.png", 4], ["Walk.png", 6], ["Attack1.png", 5]]:
		_generate_sheet("user://sprite_enemy/%s" % state_file[0], int(state_file[1]), 0.02)

	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var hero_config := CharacterSpriteSet.new()
	hero_config.folder = "user://sprite_test"
	hero_config.target_height = 64.0
	main.player.visual.apply(hero_config)

	var enemy_config := CharacterSpriteSet.new()
	enemy_config.folder = "user://sprite_enemy"
	enemy_config.target_height = 52.0
	var applied := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.visual.apply(enemy_config)
		applied += 1
		if applied >= 3:
			break

	main.player.camera.position_smoothing_enabled = false
	main.player.camera.zoom = Vector2(0.85, 0.85)
	for i in range(30):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png("res://screenshots/sprite_pipeline_test.png")
	print("SPRITE_DEMO_SAVED: ", error, " size=", image.get_size(), " hero_active=", main.player.visual.active)
	get_tree().quit(0 if error == OK else 1)
