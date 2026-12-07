extends Node

## Gera `docs/CREDITS.md` a partir de `data/assets_manifest.json`.
## Uso: godot --headless --path . res://tools/build_credits.tscn [--write] [--check]

const MANIFEST_PATH := "res://data/assets_manifest.json"
const OUTPUT_PATH := "res://docs/CREDITS.md"

const CMD_WRITE := "--write"
const CMD_CHECK := "--check"

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := "write"
	if args.has(CMD_CHECK):
		mode = "check"
	elif args.has(CMD_WRITE):
		mode = "write"
	var ok := _build(mode)
	print("CREDITS %s: %s" % ["OK" if ok else "FAIL", OUTPUT_PATH])
	get_tree().quit(0 if ok else 1)

func _build(mode: String) -> bool:
	if not FileAccess.file_exists(MANIFEST_PATH):
		push_error("Manifest ausente: %s" % MANIFEST_PATH)
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Manifest inválido: %s" % MANIFEST_PATH)
		return false
	var manifest := parsed as Dictionary
	var imported: Array = []
	var planned: Array = []
	for raw in manifest.get("packs", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var entry := raw as Dictionary
		if str(entry.get("status", "")) == "imported":
			imported.append(entry)
		else:
			planned.append(entry)
	imported.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("name", "")) < str(b.get("name", ""))
	)
	planned.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("name", "")) < str(b.get("name", ""))
	)

	var lines: Array[String] = []
	lines.append("# Créditos de assets")
	lines.append("")
	lines.append("> Gerado por `tools/build_credits.gd` a partir de `data/assets_manifest.json`.")
	lines.append("> Não edite à mão: registre o pack no manifest e rode o gerador.")
	lines.append("")
	lines.append("## Em uso no jogo")
	lines.append("")
	if imported.is_empty():
		lines.append("Nenhum pack de terceiros registrado como importado.")
		lines.append("")
	for raw in imported:
		var entry := raw as Dictionary
		lines.append("### %s" % str(entry.get("name", "Sem nome")))
		lines.append("")
		lines.append("- Autor: %s" % str(entry.get("author", "desconhecido")))
		lines.append("- Licença: %s" % _license_label(str(entry.get("license", ""))))
		lines.append("- Origem: %s" % str(entry.get("url", "")))
		lines.append("- Alterações: %s" % ("sim" if bool(entry.get("modified", false)) else "não"))
		var credit := "sim" if bool(entry.get("requires_credit", false)) else "não"
		lines.append("- Crédito obrigatório: %s" % credit)
		var notes := str(entry.get("notes", "")).strip_edges()
		if not notes.is_empty():
			lines.append("- Observações: %s" % notes)
		lines.append("")
	lines.append("## Creditados por obrigação de licença")
	lines.append("")
	var mandatory: Array[String] = []
	for raw in imported:
		var entry := raw as Dictionary
		if bool(entry.get("requires_credit", false)):
			mandatory.append("%s (%s)" % [str(entry.get("author", "")), _license_label(str(entry.get("license", "")))])
	if mandatory.is_empty():
		lines.append("Nenhum pack importado exige atribuição no momento.")
	else:
		for line in mandatory:
			lines.append("- %s" % line)
	lines.append("")
	lines.append("## Planejados (ainda não integrados)")
	lines.append("")
	if planned.is_empty():
		lines.append("Nenhum.")
	else:
		lines.append("| Pack | Autor | Licença |")
		lines.append("| --- | --- | --- |")
		for raw in planned:
			var entry := raw as Dictionary
			lines.append("| %s | %s | %s |" % [
				str(entry.get("name", "")),
				str(entry.get("author", "")),
				_license_label(str(entry.get("license", ""))),
			])
	lines.append("")

	var content := "\n".join(lines) + "\n"

	if mode == "check":
		if FileAccess.file_exists(OUTPUT_PATH):
			var existing := FileAccess.get_file_as_string(OUTPUT_PATH)
			if existing == content:
				print("CREDITS CHECK OK: %s" % OUTPUT_PATH)
				return true
		push_error("docs/CREDITS.md desatualizado: rode res://tools/build_credits.tscn --write")
		return false

	var file := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível escrever %s" % OUTPUT_PATH)
		return false
	file.store_string(content)
	file.close()
	return not imported.is_empty()

func _license_label(license: String) -> String:
	match license:
		"cc0":
			return "CC0 1.0 (domínio público)"
		"cc-by":
			return "CC BY 4.0 (atribuição obrigatória)"
		"custom-commercial":
			return "Licença comercial do autor"
		"engine":
			return "Asset do motor"
		_:
			return "DESCONHECIDA — não publicar"
