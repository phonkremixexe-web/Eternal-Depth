extends Node

## Remapeamento de teclas: mantém as ações de teclado do InputMap sincronizadas com
## `GameState.keybindings` (persistido no save) e oferece rótulos para a UI/HUD.

## Ações remapeáveis e o rótulo mostrado no menu de controles.
const BINDABLE: Dictionary = {
	"move_up": "Mover para cima",
	"move_down": "Mover para baixo",
	"move_left": "Mover para a esquerda",
	"move_right": "Mover para a direita",
	"attack": "Atacar",
	"dodge": "Esquivar",
	"block": "Bloquear",
	"interact": "Interagir",
	"skill_1": "Habilidade 1",
	"skill_2": "Habilidade 2",
	"rotate_left": "Girar câmera à esquerda",
	"rotate_right": "Girar câmera à direita",
	"character_sheet": "Ficha do personagem",
	"pause_menu": "Pausa",
	"save_game": "Salvar",
}

var defaults: Dictionary = {}

func _ready() -> void:
	_capture_defaults()
	if GameState.keybindings.is_empty():
		GameState.keybindings = defaults.duplicate(true)
	GameState.keybindings_changed.connect(apply_all)
	apply_all()

## Guarda as teclas que vieram do project.godot antes de qualquer alteração.
func _capture_defaults() -> void:
	defaults.clear()
	for action in BINDABLE:
		for event in InputMap.action_get_events(action):
			if event is InputEventKey and event.physical_keycode != 0:
				defaults[action] = int(event.physical_keycode)
				break

func key_for(action: String) -> int:
	return int(GameState.keybindings.get(action, 0))

func key_label(action: String) -> String:
	return key_text(key_for(action))

func default_label(action: String) -> String:
	return key_text(int(defaults.get(action, 0)))

## Tecla legível para a UI (0 vira "—").
static func key_text(keycode: int) -> String:
	if keycode <= 0:
		return "—"
	match keycode:
		KEY_ESCAPE:
			return "Esc"
		KEY_SPACE:
			return "Espaço"
		KEY_TAB:
			return "Tab"
		KEY_SHIFT:
			return "Shift"
		KEY_ENTER:
			return "Enter"
	return OS.get_keycode_string(keycode)

## Troca a tecla de uma ação. Se a tecla já pertencia a outra ação, as duas trocam
## de tecla (mouse e gamepad continuam intactos).
func set_keybinding(action: String, keycode: int) -> bool:
	if not BINDABLE.has(action) or keycode <= 0:
		return false
	var previous := key_for(action)
	for other in BINDABLE:
		if other != action and key_for(other) == keycode:
			GameState.keybindings[other] = previous
	GameState.keybindings[action] = keycode
	apply_all()
	GameState.keybindings_changed.emit()
	return true

func reset_action(action: String) -> void:
	if not BINDABLE.has(action):
		return
	GameState.keybindings[action] = int(defaults.get(action, 0))
	apply_all()
	GameState.keybindings_changed.emit()

func reset_to_defaults() -> void:
	GameState.keybindings = defaults.duplicate(true)
	apply_all()
	GameState.keybindings_changed.emit()

## Reaplica todos os vínculos de teclado (mantém mouse e gamepad intactos).
func apply_all() -> void:
	for action in BINDABLE:
		var keycode := key_for(action)
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				InputMap.action_erase_event(action, event)
		if keycode > 0:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = keycode
			InputMap.action_add_event(action, key_event)

## Linha de ajuda do HUD já com as teclas atuais.
func help_line() -> String:
	var move := ""
	for action in ["move_up", "move_left", "move_down", "move_right"]:
		var label := key_label(action)
		if label != "—":
			move += label
	if move.is_empty():
		move = "sem teclas"
	var block := key_label("block")
	if block == "—":
		block = "Botão direito"
	return "%s mover | Mouse mira | %s atacar | %s esquivar | %s bloquear | 1/2 habilidades | %s interagir | %s/%s girar | %s ficha | %s pausa | %s salvar" % [
		move, key_label("attack"), key_label("dodge"), block,
		key_label("interact"), key_label("rotate_left"), key_label("rotate_right"),
		key_label("character_sheet"), key_label("pause_menu"), key_label("save_game"),
	]
