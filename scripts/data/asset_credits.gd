extends RefCounted
class_name AssetCredits

## Créditos de assets para a UI, lidos do mesmo manifest que gera `docs/CREDITS.md`.
## Para o export, `data/assets_manifest.json` precisa entrar nos filtros de arquivos
## não-recurso do preset (Exportar > Recursos > Filtros).

const MANIFEST_PATH := "res://data/assets_manifest.json"

static func manifest() -> Dictionary:
	if not FileAccess.file_exists(MANIFEST_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary

## Linhas prontas para a tela de créditos (apenas packs importados).
static func lines() -> Array[String]:
	var result: Array[String] = []
	var data := manifest()
	for raw in data.get("packs", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var entry := raw as Dictionary
		if str(entry.get("status", "")) != "imported":
			continue
		var line := "%s — %s (%s)" % [
			str(entry.get("name", "")),
			str(entry.get("author", "")),
			_license_label(str(entry.get("license", ""))),
		]
		if bool(entry.get("requires_credit", false)):
			line += " [atribuição obrigatória]"
		result.append(line)
	result.sort()
	return result

static func _license_label(license: String) -> String:
	match license:
		"cc0":
			return "CC0"
		"cc-by":
			return "CC BY"
		"custom-commercial":
			return "licença comercial"
		"engine":
			return "asset do motor"
		_:
			return "licença desconhecida"
