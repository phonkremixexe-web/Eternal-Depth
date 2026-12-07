extends SceneTree

func _init() -> void:
	var image := Image.load_from_file("res://screenshots/gameplay.png")
	if image == null:
		print("FAIL: imagem não carrega")
		quit(1)
		return
	var width := image.get_width()
	var height := image.get_height()
	var colors: Dictionary = {}
	var bright := 0
	var samples := 0
	for x in range(0, width, 6):
		for y in range(0, height, 6):
			var color := image.get_pixel(x, y)
			colors[color.to_rgba32()] = true
			samples += 1
			if color.v > 0.25:
				bright += 1
	var minimap_colors: Dictionary = {}
	for x in range(990, 1250, 4):
		for y in range(20, 220, 4):
			minimap_colors[image.get_pixel(x, y).to_rgba32()] = true
	print("SIZE=%dx%d DISTINCT=%d BRIGHT_RATIO=%.3f MINIMAP_DISTINCT=%d" % [width, height, colors.size(), float(bright) / float(samples), minimap_colors.size()])
	var ok := width == 1280 and height == 720 and colors.size() > 40 and float(bright) / float(samples) > 0.05 and minimap_colors.size() > 6
	print("SCREENSHOT_RESULT: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
