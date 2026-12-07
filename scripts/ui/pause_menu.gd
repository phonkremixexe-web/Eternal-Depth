extends CanvasLayer

## Menu de pausa (Esc): continuar, opções de áudio, remapeamento de teclas e sair.
## Roda com PROCESS_MODE_ALWAYS para continuar respondendo com a árvore pausada.

const MENU_LAYER := 25

const THEME_PATH := "res://resources/themes/hud_theme.tres"
@onready var root: Control = $Root
@onready var options_panel: VBoxContainer = $Root/Center/Panel/Margin/Box/OptionsPanel
@onready var controls_panel: VBoxContainer = $Root/Center/Panel/Margin/Box/ControlsPanel
@onready var controls_rows: VBoxContainer = $Root/Center/Panel/Margin/Box/ControlsPanel/Scroll/ControlsRows
@onready var tasks_panel: VBoxContainer = $Root/Center/Panel/Margin/Box/TasksPanel
@onready var tasks_label: Label = $Root/Center/Panel/Margin/Box/TasksPanel/TasksLabel
@onready var credits_panel: VBoxContainer = $Root/Center/Panel/Margin/Box/CreditsPanel
@onready var credits_label: Label = $Root/Center/Panel/Margin/Box/CreditsPanel/CreditsLabel
@onready var bestiary_panel: VBoxContainer = $Root/Center/Panel/Margin/Box/BestiaryPanel
@onready var bestiary_label: Label = $Root/Center/Panel/Margin/Box/BestiaryPanel/BestiaryLabel
@onready var capture_label: Label = $Root/Center/Panel/Margin/Box/ControlsPanel/CaptureLabel
@onready var continue_button: Button = $Root/Center/Panel/Margin/Box/ContinueButton
@onready var sfx_slider: HSlider = $Root/Center/Panel/Margin/Box/OptionsPanel/SfxSlider
@onready var music_slider: HSlider = $Root/Center/Panel/Margin/Box/OptionsPanel/MusicSlider
@onready var reduce_motion_check: CheckButton = $Root/Center/Panel/Margin/Box/OptionsPanel/ReduceMotionCheck
@onready var large_font_check: CheckButton = $Root/Center/Panel/Margin/Box/OptionsPanel/LargeFontCheck
## Ação aguardando a próxima tecla pressionada ("" = captura desligada).
var awaiting_action := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = MENU_LAYER
	visible = false
	UiSkin.apply_panel($Root/Center/Panel)
	UiSkin.apply_buttons($Root/Center/Panel/Margin/Box)
	continue_button.pressed.connect(func() -> void: GameState.play_cue("ui_click"); close())
	$Root/Center/Panel/Margin/Box/OptionsButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _toggle_options())
	$Root/Center/Panel/Margin/Box/ControlsButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _toggle_controls())
	$Root/Center/Panel/Margin/Box/TasksButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _toggle_tasks())
	$Root/Center/Panel/Margin/Box/CreditsButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _toggle_credits())
	$Root/Center/Panel/Margin/Box/BestiaryButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _toggle_bestiary())
	$Root/Center/Panel/Margin/Box/BackSelectButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _back_to_select())
	$Root/Center/Panel/Margin/Box/QuitButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _quit_game())
	sfx_slider.value_changed.connect(_on_slider_changed)
	music_slider.value_changed.connect(_on_slider_changed)
	reduce_motion_check.toggled.connect(_on_reduce_motion_toggled)
	large_font_check.toggled.connect(_on_large_font_toggled)
	$Root/Center/Panel/Margin/Box/ControlsPanel/ResetControlsButton.pressed.connect(func() -> void: GameState.play_cue("ui_click"); _reset_controls())
	_apply_large_font()
	GameState.daily_changed.connect(_refresh_tasks)
	GameState.bestiary_changed.connect(func() -> void: if bestiary_panel.visible: _refresh_bestiary())

func _input(event: InputEvent) -> void:
	if awaiting_action != "":
		if event is InputEventKey and event.pressed and not event.echo:
			var key_event := event as InputEventKey
			if key_event.physical_keycode == KEY_ESCAPE:
				_cancel_capture()
			else:
				InputBindings.set_keybinding(awaiting_action, key_event.physical_keycode)
				SaveManager.save_game()
				_finish_capture()
			get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("pause_menu"):
		return
	# A ficha do personagem também pausa; ela é dona do Esc enquanto estiver aberta.
	if get_tree().paused and not visible:
		return
	toggle()
	get_viewport().set_input_as_handled()

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func open() -> void:
	visible = true
	get_tree().paused = true
	options_panel.visible = false
	controls_panel.visible = false
	tasks_panel.visible = false
	bestiary_panel.visible = false
	_cancel_capture()
	_refresh_sliders()
	_refresh_tasks()
	continue_button.grab_focus()
	GameState.play_cue("hit")

func close() -> void:
	_cancel_capture()
	visible = false
	get_tree().paused = false
	GameState.set_volumes(sfx_slider.value, music_slider.value)
	AudioDirector.apply_volumes(GameState.sfx_volume, GameState.music_volume)
	SaveManager.save_game()

func _on_slider_changed(_value: float) -> void:
	GameState.set_volumes(sfx_slider.value, music_slider.value)
	AudioDirector.apply_volumes(GameState.sfx_volume, GameState.music_volume)

func _on_reduce_motion_toggled(pressed: bool) -> void:
	GameState.reduce_motion = pressed
	SaveManager.save_game()

func _on_large_font_toggled(pressed: bool) -> void:
	GameState.large_font = pressed
	SaveManager.save_game()
	_apply_large_font()

func _apply_large_font() -> void:
	var scale := 1.25 if GameState.large_font else 1.0
	root.scale = Vector2(scale, scale)
	large_font_check.set_pressed_no_signal(GameState.large_font)

func _refresh_sliders() -> void:
	sfx_slider.set_value_no_signal(GameState.sfx_volume)
	music_slider.set_value_no_signal(GameState.music_volume)
	reduce_motion_check.set_pressed_no_signal(GameState.reduce_motion)
	large_font_check.set_pressed_no_signal(GameState.large_font)

func _toggle_tasks() -> void:
	options_panel.visible = false
	controls_panel.visible = false
	credits_panel.visible = false
	bestiary_panel.visible = false
	_cancel_capture()
	tasks_panel.visible = not tasks_panel.visible
	_refresh_tasks()

func _toggle_credits() -> void:
	options_panel.visible = false
	controls_panel.visible = false
	tasks_panel.visible = false
	bestiary_panel.visible = false
	_cancel_capture()
	credits_panel.visible = not credits_panel.visible
	_refresh_credits()

func _toggle_bestiary() -> void:
	options_panel.visible = false
	controls_panel.visible = false
	tasks_panel.visible = false
	credits_panel.visible = false
	_cancel_capture()
	bestiary_panel.visible = not bestiary_panel.visible
	_refresh_bestiary()

func _refresh_credits() -> void:
	if not is_instance_valid(credits_label):
		return
	var lines := AssetCredits.lines()
	if lines.is_empty():
		credits_label.text = "CRÉDITOS DE ASSETS\nNenhum pack de terceiros registrado."
	else:
		credits_label.text = "CRÉDITOS DE ASSETS\n%s" % "\n".join(lines)

func _refresh_bestiary() -> void:
	if not is_instance_valid(bestiary_label):
		return
	var entries: Array = []
	for key in GameState.bestiary:
		entries.append(GameState.bestiary[key])
	entries.sort_custom(func(a, b): return str(a.get("name", "")) < str(b.get("name", "")))
	if entries.is_empty():
		bestiary_label.text = "BESTIÁRIO\nNenhum inimigo encontrado ainda."
		return
	var lines: Array[String] = ["BESTIÁRIO (%d)" % entries.size()]
	for entry in entries:
		var tag := ""
		if bool(entry.get("boss", false)):
			tag = " [CHEFE]"
		elif bool(entry.get("elite", false)):
			tag = " [ELITE]"
		elif bool(entry.get("ranged", false)):
			tag = " [DISTÂNCIA]"
		lines.append("%s%s — %d abates  (HP %d, Dano %d, XP %d)" % [
			str(entry.get("name", "?")), tag,
			int(entry.get("kills", 0)),
			int(entry.get("max_health", 0)),
			int(entry.get("damage", 0)),
			int(entry.get("xp", 0)),
		])
	bestiary_label.text = "\n".join(lines)

func _refresh_tasks() -> void:
	if not is_instance_valid(tasks_label):
		return
	tasks_label.text = "TAREFAS DIÁRIAS (%s)\n%s\n\nTAREFAS SEMANAIS (%s)\n%s\nRecompensa automática em essência." % [
		GameState.daily_date, "\n".join(GameState.daily_task_lines()),
		GameState.weekly_key, "\n".join(GameState.weekly_task_lines()),
	]

func _toggle_options() -> void:
	controls_panel.visible = false
	tasks_panel.visible = false
	credits_panel.visible = false
	bestiary_panel.visible = false
	_cancel_capture()
	options_panel.visible = not options_panel.visible
	if options_panel.visible:
		sfx_slider.grab_focus()

func _toggle_controls() -> void:
	options_panel.visible = false
	tasks_panel.visible = false
	credits_panel.visible = false
	bestiary_panel.visible = false
	_cancel_capture()
	controls_panel.visible = not controls_panel.visible
	if controls_panel.visible:
		_rebuild_control_rows()
		_focus_first_set_button()

func _rebuild_control_rows() -> void:
	for child in controls_rows.get_children():
		controls_rows.remove_child(child)
		child.queue_free()
	for action in InputBindings.BINDABLE:
		_add_control_row(str(action), str(InputBindings.BINDABLE[action]))
	capture_label.visible = false

func _add_control_row(action: String, label_text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	controls_rows.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(240, 0)
	label.add_theme_font_size_override("font_size", 13)
	row.add_child(label)
	var key_button := Button.new()
	key_button.text = InputBindings.key_label(action)
	key_button.custom_minimum_size = Vector2(96, 24)
	key_button.disabled = true
	key_button.tooltip_text = "Tecla atual"
	row.add_child(key_button)
	var set_button := Button.new()
	set_button.text = "Definir"
	set_button.custom_minimum_size = Vector2(90, 24)
	set_button.pressed.connect(_start_capture.bind(action))
	row.add_child(set_button)

func _start_capture(action: String) -> void:
	awaiting_action = action
	var action_label := str(InputBindings.BINDABLE.get(action, action))
	capture_label.text = "Pressione uma tecla para \"%s\" (Esc cancela)" % action_label
	capture_label.visible = true

func _cancel_capture() -> void:
	awaiting_action = ""
	if is_instance_valid(capture_label):
		capture_label.visible = false

func _focus_first_set_button() -> void:
	for row in controls_rows.get_children():
		if row.get_child_count() >= 3:
			(row.get_child(2) as Button).grab_focus()
			return

func _finish_capture() -> void:
	awaiting_action = ""
	capture_label.visible = false
	_rebuild_control_rows()
	_focus_first_set_button()

func _reset_controls() -> void:
	InputBindings.reset_to_defaults()
	SaveManager.save_game()
	_rebuild_control_rows()

func _back_to_select() -> void:
	get_tree().paused = false
	SaveManager.save_game()
	GameState.play_cue("door")
	get_tree().change_scene_to_file("res://scenes/ui/character_select.tscn")

func _quit_game() -> void:
	SaveManager.save_game()
	get_tree().quit()
