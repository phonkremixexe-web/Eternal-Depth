extends Node

## Inspeciona um pack de sprites 8 direções sem abrir o editor.
## Uso:
##   godot --headless --path . res://tools/inspect_sprite_pack.tscn -- \
##     --pack=res://assets/characters/npcs/meu_pack [--rows=8]

const DEFAULT_ROWS := 8
const IMAGE_EXTENSIONS := [".png", ".webp"]

func _ready() -> void:
	var folder := ""
	var rows := DEFAULT_ROWS
	for raw in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		var arg := str(raw)
		if arg.begins_with("--pack="):
			folder = arg.trim_prefix("--pack=")
		elif arg.begins_with("--rows="):
			rows = maxi(int(arg.trim_prefix("--rows=")), 1)
	if folder.is_empty():
		print("USO: godot --headless --path . res://tools/inspect_sprite_pack.tscn -- --pack=res://assets/characters/<pack> [--rows=8]")
		get_tree().quit(1)
		return
	var dir := DirAccess.open(folder)
	if dir == null:
		print("PACK INVALIDO: %s" % folder)
		get_tree().quit(1)
		return
	var images: Array[String] = []
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var lower := entry.to_lower()
		for extension in IMAGE_EXTENSIONS:
			if lower.ends_with(str(extension)):
				images.append(folder.path_join(entry))
				break
		entry = dir.get_next()
	dir.list_dir_end()
	images.sort()
	if images.is_empty():
		print("PACK VAZIO: %s" % folder)
		get_tree().quit(1)
		return
	print("PACK %s | %d imagens | linhas=%d" % [folder, images.size(), rows])
	var suggestion := Vector2i.ZERO
	for path in images:
		var texture := load(path) as Texture2D
		if texture == null:
			print("  %s | FALHA AO CARREGAR" % path.get_file())
			continue
		var size := texture.get_size()
		var frame_height := int(size.y) / rows
		var frames := 1
		if frame_height > 0 and int(size.x) % frame_height == 0:
			frames = int(size.x) / frame_height
		var divisible := int(size.y) % rows == 0
		print("  %s | %dx%d | frame sugerido %dx%d | %d frames | %s" % [
			path.get_file(),
			int(size.x),
			int(size.y),
			frame_height,
			frame_height,
			frames,
			"ok" if divisible else "ALTURA NAO DIVISIVEL POR %d" % rows,
		])
		if suggestion == Vector2i.ZERO and frame_height > 0:
			suggestion = Vector2i(frame_height, frame_height)
	print("SUGESTAO frame_size=%s row_directions=\"e,se,s,sw,w,nw,n,ne\" (confirme na captura)" % str(suggestion))
	get_tree().quit(0)
