extends Node2D

## Vitrine dos sprites de personagem: uma coluna por direção de tela.
##   godot --path . res://tools/capture_characters.tscn
## Gera screenshots/characters.png para conferir ordem de linhas, escala e pivô.

const ROWS := [
	{"label": "HEROI Knight HD", "folder": "res://assets/characters/hero", "height": 90.0},
	{"label": "VILAO Thug 16-bit", "folder": "res://assets/characters/enemies/1_thug", "height": 90.0},
	{"label": "CHEFE Survivor HD", "folder": "res://assets/characters/enemies/2_survivor", "height": 150.0},
]
const COLUMN_GAP := 118.0
const ORIGIN := Vector2(110, 120)

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#101826"))
	var row_gap := 150.0
	for row in range(ROWS.size()):
		var entry: Dictionary = ROWS[row]
		for sector in range(8):
			var sprite := DirectionalSprite.new()
			sprite.position = ORIGIN + Vector2(sector * COLUMN_GAP, row * row_gap)
			add_child(sprite)
			var config := CharacterSpriteSet.new()
			config.folder = entry["folder"]
			config.target_height = entry["height"]
			if not sprite.apply(config):
				print("FALHOU ao carregar ", entry["folder"])
				continue
			sprite.play_state("idle", _sector_vector(sector))
			if sector == 0:
				print("row %d %s pos=%s visible=%s scale=%s offset=%s" % [
					row, entry["label"], sprite.global_position, sprite.is_visible_in_tree(), sprite.scale, sprite.offset,
				])
	queue_redraw()
	for i in range(12):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	for child in get_children():
		if child is DirectionalSprite:
			print("  sprite at ", child.global_position, " visible=", child.is_visible_in_tree(), " anim=", child.animation)
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var error := image.save_png("res://screenshots/characters.png")
	print("CHARACTERS_SAVED: ", error, " size=", image.get_size())
	get_tree().quit(0 if error == OK else 1)

func _sector_vector(sector: int) -> Vector2:
	return Vector2.RIGHT.rotated(sector * PI / 4.0 + PI / 2.0)

func _draw() -> void:
	var font := ThemeDB.fallback_font
	for sector in range(8):
		var label: String = CharacterSpriteSet.sector_name(sector).to_upper()
		var text_position := ORIGIN + Vector2(sector * COLUMN_GAP - 10.0, -14.0)
		draw_string(font, text_position, label, HORIZONTAL_ALIGNMENT_LEFT, 60, 16, Color("#8fb6e0"))
	for row in range(ROWS.size()):
		var text_position := Vector2(8, ORIGIN.y + row * 150.0 + 34.0)
		draw_string(font, text_position, ROWS[row]["label"], HORIZONTAL_ALIGNMENT_LEFT, 200, 12, Color("#d8c9a3"))
