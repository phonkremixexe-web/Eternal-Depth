extends RefCounted
class_name AssetScan

## Coleta recursivamente todos os arquivos .png sob `root` em `out`.
static func collect_pngs(root: String, out: Array[String]) -> void:
	var dir := DirAccess.open(root)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir() and not entry.begins_with("."):
			collect_pngs(root.path_join(entry), out)
		elif entry.to_lower().ends_with(".png"):
			out.append(root.path_join(entry))
		entry = dir.get_next()
	dir.list_dir_end()