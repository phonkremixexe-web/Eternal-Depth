extends Control

signal character_chosen(character_data: CharacterClassData)

const CHARACTER_PATHS := [
	"res://resources/characters/kael.tres",
	"res://resources/characters/lyra.tres",
	"res://resources/characters/eldrin.tres",
	"res://resources/characters/ragnor.tres"
]
const KAEL_PORTRAIT_PATH := "res://assets/characters/caju_hd/kael_retrato.png"

var selected_index: int = 0
var title_label: Label
var story_label: RichTextLabel
var role_label: Label
var portrait_image: TextureRect
var choose_button: Button
var character_data: Array[CharacterClassData] = []

func _ready() -> void:
	for path in CHARACTER_PATHS:
		var data := load(path) as CharacterClassData
		if data != null:
			character_data.append(data)
	_build_ui()
	_show_selected()

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#11141a")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 470)
	UiSkin.apply_panel(panel)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	column.add_child(title_label)
	role_label = Label.new()
	role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(role_label)
	var character_info := HBoxContainer.new()
	character_info.add_theme_constant_override("separation", 12)
	column.add_child(character_info)
	portrait_image = TextureRect.new()
	portrait_image.name = "KaelPortrait"
	portrait_image.custom_minimum_size = Vector2(112, 224)
	portrait_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	portrait_image.texture = load(KAEL_PORTRAIT_PATH) as Texture2D
	character_info.add_child(portrait_image)
	story_label = RichTextLabel.new()
	story_label.custom_minimum_size = Vector2(500, 224)
	story_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story_label.fit_content = true
	story_label.scroll_active = false
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	character_info.add_child(story_label)
	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(nav)
	var previous := Button.new()
	previous.text = "◀ Anterior"
	previous.pressed.connect(func() -> void:
		selected_index = posmod(selected_index - 1, character_data.size())
		_show_selected()
	)
	nav.add_child(previous)
	var next := Button.new()
	next.text = "Próximo ▶"
	next.pressed.connect(func() -> void:
		selected_index = posmod(selected_index + 1, character_data.size())
		_show_selected()
	)
	nav.add_child(next)
	var daily_check := CheckButton.new()
	daily_check.text = "Desafio diário (seed do dia)"
	daily_check.button_pressed = GameState.daily_challenge
	daily_check.toggled.connect(func(pressed: bool) -> void:
		GameState.daily_challenge = pressed
		SaveManager.save_game()
	)
	column.add_child(daily_check)
	choose_button = Button.new()
	choose_button.text = "Entrar na masmorra"
	choose_button.pressed.connect(_choose)
	column.add_child(choose_button)

func _show_selected() -> void:
	if character_data.is_empty():
		title_label.text = "Nenhum personagem carregado"
		return
	var data := character_data[selected_index]
	portrait_image.visible = data.class_id == "kael" and portrait_image.texture != null
	title_label.text = data.display_name
	role_label.text = data.role
	story_label.clear()
	story_label.push_color(Color("#d8dce5"))
	story_label.append_text(data.backstory + "\n\n")
	story_label.pop()
	story_label.push_color(Color("#9ecbff"))
	story_label.push_bold()
	story_label.append_text("VIDA %d   DANO %d   VELOCIDADE %d" % [
		data.base_health, data.base_damage, roundi(data.move_speed)
	])
	story_label.pop()
	story_label.pop()
	var skill_names: Array[String] = []
	for skill_id in data.starting_skill_ids:
		var skill := load("res://resources/skills/%s.tres" % skill_id) as SkillData
		skill_names.append(skill.display_name if skill != null else str(skill_id))
	var attack_label := "Projétil" if data.basic_attack_type == "projectile" else "Corpo a corpo"
	story_label.append_text("\n")
	story_label.push_color(data.basic_attack_color)
	story_label.push_bold()
	story_label.append_text("ATAQUE BÁSICO · %s" % attack_label)
	story_label.pop()
	story_label.pop()
	story_label.append_text("\n")
	story_label.push_color(Color("#e8d9b0"))
	story_label.append_text("Habilidades ")
	story_label.pop()
	story_label.push_color(Color("#ffffff"))
	story_label.push_bold()
	story_label.append_text("1")
	story_label.pop()
	story_label.append_text(" / ")
	story_label.push_color(Color("#ffffff"))
	story_label.push_bold()
	story_label.append_text("2")
	story_label.pop()
	story_label.append_text(": " + " / ".join(skill_names))

func _choose() -> void:
	if not character_data.is_empty():
		var chosen := character_data[selected_index]
		GameState.selected_character_id = chosen.class_id
		SaveManager.save_game()
		character_chosen.emit(chosen)
		get_tree().change_scene_to_file("res://scenes/main/main.tscn")
