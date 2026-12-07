Northleaf Studio - FREE Pixel VFX: Godot 4 SpriteFrames

vfx_free_frames.tres  SpriteFrames with "explosion" (8 frames) and "hit_spark" (5 frames) at 14 fps, played once.
SETUP: unzip Northleaf-Pixel-VFX-FREE.zip into your project ROOT, copy this folder there too, then
   var fx := AnimatedSprite2D.new(); fx.sprite_frames = load("res://Northleaf-VFX-Godot4-FREE/vfx_free_frames.tres")
   fx.position = hit_pos; add_child(fx); fx.play("explosion"); fx.animation_finished.connect(fx.queue_free)
Default Texture Filter = Nearest. Tested in Godot 4.7 (test_headless.gd).

The full Pixel VFX pack has 62 effects (slashes, fire, ice, lightning, magic, smoke, portals...) with SpriteFrames for
all of them: https://northleafstudio.itch.io/pixel-vfx-10-animated-effects
License: free for personal and commercial games; no redistribution as an asset pack. Made with AI assistance.
