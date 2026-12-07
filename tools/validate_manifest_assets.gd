extends Node

## Valida `data/assets_manifest.json` de verdade (JSON, não Resource):
## status conhecido, licença aceita, URL presente e paths existentes para `imported`.
## Uso: godot --headless --path . res://tools/validate_manifest_assets.tscn [--write <arquivo>]

const MANIFEST_PATH := "res://data/assets_manifest.json"
const ACCEPTED_LICENSES: Array[String] = ["cc0", "cc-by", "custom-commercial", "engine"]

func _ready() -> void:
	var lines: Array[String] = []
	var errors := _validate(lines)
	var output_path := _output_path()
	if not output_path.is_empty():
		var file := FileAccess.open(output_path, FileAccess.WRITE)
		if file != null:
			file.store_string("\n".join(lines) + "\n")
			file.close()
	for line in lines:
		print(line)
	get_tree().quit(0 if errors == 0 else 1)

func _output_path() -> String:
	var args := OS.get_cmdline_user_args()
	var index := args.find("--write")
	if index >= 0 and index + 1 < args.size():
		return str(args[index + 1])
	return ""

func _validate(lines: Array[String]) -> int:
	var manifest := _load_manifest()
	if manifest.is_empty():
		lines.append("VALIDATION FAILED: manifest ausente ou inválido")
		return 1
	var packs: Array = manifest.get("packs", [])
	if packs.is_empty():
		lines.append("VALIDATION FAILED: manifest sem packs")
		return 1
	var errors := 0
	for entry in packs:
		if not entry is Dictionary:
			errors += 1
			lines.append("VALIDATE: entrada inválida no manifest")
			continue
		var pack: Dictionary = entry
		var pack_id := str(pack.get("id", "?"))
		var status := str(pack.get("status", ""))
		if status == "imported":
			var license := str(pack.get("license", ""))
			if not ACCEPTED_LICENSES.has(license):
				errors += 1
				lines.append("VALIDATE: %s - licença não aceita: %s" % [pack_id, license])
			for path in pack.get("paths", []):
				if not _path_exists(str(path)):
					errors += 1
					lines.append("VALIDATE: %s - caminho ausente: %s" % [pack_id, str(path)])
		elif status == "planned":
			if str(pack.get("url", "")).is_empty():
				errors += 1
				lines.append("VALIDATE: %s - pack planejado sem URL" % pack_id)
		else:
			errors += 1
			lines.append("VALIDATE: %s - status desconhecido: %s" % [pack_id, status])
	if errors == 0:
		lines.append("ALL VALIDATIONS PASSED")
	else:
		lines.append("VALIDATION FAILED: %d" % errors)
	return errors

func _load_manifest() -> Dictionary:
	if not FileAccess.file_exists(MANIFEST_PATH):
		return {}
	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed if parsed is Dictionary else {}

func _path_exists(path: String) -> bool:
	if path.begins_with("res://"):
		return DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)) \
			or FileAccess.file_exists(path)
	return DirAccess.dir_exists_absolute(path) or FileAccess.file_exists(path)
