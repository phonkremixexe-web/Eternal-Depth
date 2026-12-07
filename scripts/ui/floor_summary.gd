extends CanvasLayer

## Resumo de fim de andar: aparece quando o chefe cai e lista tempo, mortes e ganhos.

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/Margin/Box/TitleLabel
@onready var stats_label: Label = $Panel/Margin/Box/StatsLabel
@onready var hint_label: Label = $Panel/Margin/Box/HintLabel

var _shown := false

func _ready() -> void:
	add_to_group("floor_summary")
	layer = 15
	visible = false
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.position = Vector2(0, 96)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiSkin.apply_panel(panel)
	panel.custom_minimum_size = Vector2(440.0, 0.0)
	if GameState.large_font:
		panel.scale = Vector2(1.25, 1.25)
	title_label.add_theme_color_override("font_color", Color("#e8d9b0"))
	hint_label.add_theme_color_override("font_color", Color("#9ecbff"))

func show_summary(data: Dictionary) -> void:
	_shown = true
	var floor_number := int(data.get("floor", 1))
	title_label.text = "ANDAR %d CONCLUÍDO" % floor_number
	var seconds := maxf(float(data.get("time", 0.0)), 0.0)
	var text := "Tempo %02d:%02d   Mortes %d   Abates %d\nOuro %d   XP %d   Nível %d" % [
		int(seconds) / 60, int(seconds) % 60,
		int(data.get("deaths", 0)),
		int(data.get("kills", 0)),
		int(data.get("gold", 0)),
		int(data.get("xp", 0)),
		int(data.get("level", 1)),
	]
	if data.has("damage_taken"):
		text += "\nDano tomado %d   Dano causado %d\nSalas %d   Média %.1fs" % [
			int(data["damage_taken"]), int(data.get("damage_dealt", 0)),
			int(data.get("rooms", 0)), float(data.get("average_room_time", 0.0)),
		]
	stats_label.text = text
	hint_label.text = "Pegue o butim e desça pelas escadas (F)"
	panel.size = Vector2(440.0, minf(panel.get_combined_minimum_size().y, 300.0))
	visible = true

func hide_summary() -> void:
	_shown = false
	visible = false

func is_showing() -> bool:
	return _shown
