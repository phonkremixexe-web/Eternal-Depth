extends SceneTree

func _init() -> void:
	# Pimen Fire - Explosion SpriteSheet (256x256, try 8x8 grid of 32x32)
	_create_strip_frames("res://assets/vfx/pimen_fire/Explosion SpriteSheet.png",
		"res://assets/vfx/pimen_fire/explosion_frames.tres", 32, 32, 14.0, false)
	# Pimen Fire - Explosion 2 SpriteSheet (864x48, 18 frames of 48x48)
	_create_strip_frames("res://assets/vfx/pimen_fire/Explosion 2 SpriteSheet.png",
		"res://assets/vfx/pimen_fire/explosion2_frames.tres", 48, 48, 18.0, false)
	# Pimen Water - WaterBall Impact (256x256, 64x64 grid)
	_create_strip_frames("res://assets/vfx/pimen_water/WaterBall - Impact.png",
		"res://assets/vfx/pimen_water/waterball_impact_frames.tres", 64, 64, 14.0, false)
	# Devkidd Fire - Group 4-1 (256x48, 8 frames of 32x48) - looping
	_create_strip_frames("res://assets/vfx/devkidd_fire_1/fire asset blue/Group 4 - 1/Group 4 - 1.png",
		"res://assets/vfx/devkidd_fire_1/fire_loop_frames.tres", 32, 48, 10.0, true)
	print("DONE")
	quit()

func _create_strip_frames(tex_path: String, out_path: String, frame_w: int, frame_h: int, speed: float, looping: bool) -> void:
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null:
		print("FAIL load: ", tex_path)
		return
	var cols := tex.get_width() / frame_w
	var rows := tex.get_height() / frame_h
	var frames := SpriteFrames.new()
	# Remove a animação padrão que o SpriteFrames cria automaticamente.
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("default")
	frames.set_animation_speed("default", speed)
	frames.set_animation_loop("default", looping)
	for r in range(rows):
		for c in range(cols):
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2(c * frame_w, r * frame_h, frame_w, frame_h)
			frames.add_frame("default", atlas)
	ResourceSaver.save(frames, out_path)
	print("saved ", out_path, " frames=", frames.get_frame_count("default"))