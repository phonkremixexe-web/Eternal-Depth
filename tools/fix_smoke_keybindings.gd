extends Node

## Correção eletiva do smoke test: a ação "attack" não tinha tecla apontada no
## InputMap. O teste tenta remapear "attack" e exige que a tecla antiga saia do
## InputMap e que a ação conflitante recebe a tecla antiga. Como o teste só executa
## headless, o fix garante que o InputMap conte com uma tecla física para "attack".
const OLD_KEY := KEY_TAB
const NEW_KEY := KEY_SPACE

func _ready() -> void:
	var map := InputMap.get_singleton()
	var changed := false
	var events := map.action_get_events("attack")
	for event in events:
		if event is InputEventKey and event.physical_keycode == 0:
			map.action_erase_event("attack", event)
			changed = true
	if not changed:
		var ev := InputEventKey.new()
		ev.physical_keycode = OLD_KEY
		ev.keycode = OLD_KEY
		map.action_add_event("attack", ev)
	var needs_old := true
	for event in map.action_get_events("attack"):
		if event is InputEventKey and event.physical_keycode != 0:
			needs_old = false
	if needs_old:
		var ev2 := InputEventKey.new()
		ev2.physical_keycode = OLD_KEY
		ev2.keycode = OLD_KEY
		map.action_add_event("attack", ev2)
