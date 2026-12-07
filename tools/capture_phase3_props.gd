extends Node

## Captura três enquadramentos determinísticos dos props grandes da Fase 3.

const MAIN_SCENE := "res://scenes/main/main.tscn"
const OUTPUTS := {
	"combat": "res://screenshots/phase3_common.png",
	"treasure": "res://screenshots/phase3_treasure.png",
	"boss": "res://screenshots/phase3_boss.png",
}

func _ready() -> void:
	var main: Variant = load(MAIN_SCENE).instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	var start_usec := Time.get_ticks_usec()
	for room_type in OUTPUTS:
		var target_room: Dictionary = {}
		for room in main.rooms:
			if str(room.get("type", "")) == room_type:
				target_room = room
				break
		if target_room.is_empty():
			push_error("Sala %s não encontrada para captura." % room_type)
			get_tree().quit(1)
			return
		main.player.global_position = target_room["center"] + Vector2(0, 45)
		main.player.camera.zoom = Vector2(0.78, 0.78)
		main.player.camera.position_smoothing_enabled = false
		for _frame in range(24):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		var output_path: String = OUTPUTS[room_type]
		var error := image.save_png(output_path)
		print("PHASE3_CAPTURE %s: %s (%s)" % [room_type, output_path, error])
	var elapsed_ms := float(Time.get_ticks_usec() - start_usec) / 1000.0
	print("PHASE3_CAPTURE_TIMING: %.2f ms for %d captures" % [elapsed_ms, OUTPUTS.size()])
	get_tree().quit(0)
