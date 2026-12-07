## godot --headless --path . --script res://Northleaf-VFX-Godot4-FREE/test_headless.gd
extends SceneTree
func _initialize() -> void:
	var sf: SpriteFrames = load("res://Northleaf-VFX-Godot4-FREE/vfx_free_frames.tres")
	var frames := 0; var missing := 0
	for a in sf.get_animation_names():
		for i in sf.get_frame_count(a):
			frames += 1
			if sf.get_frame_texture(a, i) == null: missing += 1
	var s := AnimatedSprite2D.new(); s.sprite_frames = sf; root.add_child(s); s.play("explosion")
	var done := [false]; s.animation_finished.connect(func(): done[0] = true)
	for i in 120: await process_frame
	print("RESULT anims=%s frames=%d missing=%d explosion_finished_once=%s" % [sf.get_animation_names(), frames, missing, done[0]])
	quit()
