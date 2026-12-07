extends Node

## Save versionado com backup: grava `version` (GameState.SAVE_VERSION), guarda a
## versão anterior em `.bak` antes de sobrescrever e cai no backup quando o JSON
## principal está corrompido. Saves de versão mais nova carregam com aviso.

const SAVE_PATH := "user://eternal_depths_save.json"
const BACKUP_SUFFIX := ".bak"

## Caminho efetivo do save. Testes e capturas apontam para um arquivo separado
## para não contaminar o save do jogador.
var save_path: String = SAVE_PATH
## Diagnóstico do último load: versão lida e se o backup foi usado.
var last_load_version: int = 0
var last_load_used_backup := false

func backup_path() -> String:
	return save_path + BACKUP_SUFFIX

func save_game() -> bool:
	if FileAccess.file_exists(save_path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(save_path), ProjectSettings.globalize_path(backup_path()))
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível abrir o arquivo de save.")
		return false
	file.store_string(JSON.stringify(GameState.to_save_data(), "\t"))
	file.close()
	return true

func load_game() -> bool:
	last_load_version = 0
	last_load_used_backup = false
	if _load_from(save_path):
		return true
	if FileAccess.file_exists(backup_path()) and _load_from(backup_path()):
		last_load_used_backup = true
		push_warning("Save principal inválido; carregado o backup.")
		return true
	return false

func _load_from(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()
	# JSON.new().parse evita o erro impresso por JSON.parse_string em arquivo corrompido.
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		push_warning("Save inválido em %s." % path)
		return false
	var data := json.data as Dictionary
	last_load_version = int(data.get("version", 1))
	if last_load_version > GameState.SAVE_VERSION:
		push_warning("Save da versão %d é mais novo que o jogo (%d); carregando mesmo assim." % [last_load_version, GameState.SAVE_VERSION])
	GameState.reset_from_save(data)
	return true
