extends CanvasLayer

@onready var panel: PanelContainer = $Panel
@onready var info_label: RichTextLabel = $Panel/VBox/InfoLabel
@onready var class_label: Label = $Panel/VBox/ClassLabel
@onready var skill_label: RichTextLabel = $Panel/VBox/SkillLabel
@onready var inventory_label: Label = $Panel/VBox/InventoryLabel
@onready var stamina_label: Label = $Panel/VBox/StaminaLabel
@onready var stamina_bar: ProgressBar = $Panel/VBox/StaminaBar
@onready var buffs_label: Label = $Panel/VBox/BuffsLabel
@onready var help_label: Label = $HelpLabel
@onready var help_bar: Panel = $HelpBar
@onready var help_bar_overlay: ColorRect = $HelpBarOverlay
@onready var minimap: DungeonMinimap = $Minimap
@onready var minimap_frame: Panel = $MinimapFrame
@onready var toast_label: Label = $ToastLabel

var player_ref: PlayerCharacter
var toast_time: float = 0.0

func _ready() -> void:
	UiSkin.apply_panel(panel)
	var help_bar_texture := load(UiSkin.GOTHIC_ROOT.path_join("barra_inferior.png")) as Texture2D
	var help_bar_style := StyleBoxTexture.new()
	help_bar_style.texture = help_bar_texture
	help_bar_style.texture_margin_left = 320.0
	help_bar_style.texture_margin_right = 320.0
	help_bar_style.texture_margin_top = 20.0
	help_bar_style.texture_margin_bottom = 20.0
	help_bar_style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	help_bar.add_theme_stylebox_override("panel", help_bar_style)
	help_bar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	help_bar_overlay.color = Color(0.0, 0.0, 0.0, 0.35)
	var minimap_texture := load(UiSkin.GOTHIC_ROOT.path_join("moldura_minimapa.png")) as Texture2D
	var minimap_style := StyleBoxTexture.new()
	minimap_style.texture = minimap_texture
	minimap_style.texture_margin_left = 84.0
	minimap_style.texture_margin_right = 84.0
	minimap_style.texture_margin_top = 84.0
	minimap_style.texture_margin_bottom = 84.0
	minimap_style.draw_center = true
	minimap_frame.add_theme_stylebox_override("panel", minimap_style)
	minimap_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(300.0, minf(panel.get_combined_minimum_size().y, 384.0))
	if GameState.large_font:
		panel.scale = Vector2.ONE
	var viewport_width := get_viewport().get_visible_rect().size.x
	minimap_frame.position = Vector2(viewport_width - 256.0, 0.0)
	minimap_frame.size = Vector2(240.0, 240.0)
	minimap.position = Vector2(viewport_width - 236.0, 20.0)
	minimap.size = Vector2(208.0, 208.0)
	help_label.text = InputBindings.help_line()
	GameState.player_stats_changed.connect(_refresh)
	GameState.inventory_changed.connect(_refresh)
	GameState.keybindings_changed.connect(_refresh_help)
	GameState.loot_message.connect(_show_toast)
	call_deferred("_find_player")
	_refresh()

func _process(delta: float) -> void:
	toast_time = maxf(toast_time - delta, 0.0)
	if toast_time <= 0.0:
		toast_label.text = ""
	if is_instance_valid(player_ref):
		var level_line := "Nível %d  |  XP %d/%d" % [
			GameState.player_level, GameState.player_xp,
			GameState.xp_required_for_level(GameState.player_level),
		]
		if GameState.player_level >= GameState.MAX_LEVEL:
			level_line = "Excelência %d  |  XP %d/%d" % [
				GameState.excellence_level, GameState.player_xp,
				GameState.excellence_required(GameState.excellence_level + 1),
			]
		var difficulty_line := ""
		if GameState.difficulty > 0:
			difficulty_line = "  |  " + GameState.DIFFICULTY_LABELS[GameState.difficulty]
		info_label.clear()
		info_label.push_color(Color("#e8d9b0"))
		info_label.push_bold()
		info_label.append_text("ETERNAL DEPTHS")
		info_label.pop()
		info_label.pop()
		info_label.append_text("\n")
		info_label.push_color(Color("#9ecbff"))
		info_label.append_text(level_line)
		info_label.pop()
		info_label.append_text("\n")
		info_label.push_color(Color("#e8d9b0"))
		info_label.append_text("OURO ")
		info_label.push_bold()
		info_label.append_text(str(GameState.gold))
		info_label.pop()
		info_label.append_text("   ")
		info_label.pop()
		info_label.push_color(Color("#e8d9b0"))
		info_label.append_text("PONTOS ")
		info_label.push_bold()
		info_label.append_text(str(GameState.attribute_points))
		info_label.pop()
		info_label.append_text(difficulty_line + "\n")
		info_label.pop()
		info_label.push_color(Color("#e8d9b0"))
		info_label.append_text("CHAVES ")
		info_label.push_bold()
		info_label.append_text(str(GameState.keys))
		info_label.pop()
		info_label.append_text("   ")
		info_label.push_color(Color("#e8d9b0"))
		info_label.append_text("VIDA ")
		info_label.push_bold()
		info_label.append_text("%d/%d" % [player_ref.current_health, player_ref.max_health])
		info_label.pop()
		info_label.pop()
		info_label.pop()
		if player_ref.selected_class != null:
			class_label.text = player_ref.selected_class.display_name
			class_label.add_theme_color_override("font_color", player_ref.selected_class.primary_color.lightened(0.4))
			var data := player_ref.selected_class
			var attack_label := "projétil" if data.basic_attack_type == "projectile" else "corpo a corpo"
			var skill_ids := player_ref._class_skill_ids()
			var skill_names: Array[String] = []
			for skill_id in skill_ids:
				var skill := player_ref.skill_controller.skill_book.get(skill_id) as SkillData
				skill_names.append(skill.display_name if skill != null else skill_id)
			skill_label.clear()
			skill_label.push_color(data.basic_attack_color)
			skill_label.push_bold()
			skill_label.append_text("%s · Dano %d" % [attack_label, player_ref.attack_damage])
			skill_label.pop()
			skill_label.pop()
			skill_label.append_text("\n")
			skill_label.push_color(Color("#e8d9b0"))
			skill_label.append_text("1 ")
			skill_label.pop()
			skill_label.append_text(skill_names[0] if skill_names.size() > 0 else "—")
			skill_label.append_text("   ")
			skill_label.push_color(Color("#e8d9b0"))
			skill_label.append_text("2 ")
			skill_label.pop()
			skill_label.append_text(skill_names[1] if skill_names.size() > 1 else "—")
		var event_label := GameState.floor_event_label()
		var event_text := "Evento: " + event_label if not event_label.is_empty() else ""
		var buffs_text := _buff_text()
		if not event_text.is_empty() and not buffs_text.is_empty():
			buffs_label.text = event_text + "  |  " + buffs_text
		else:
			buffs_label.text = event_text + buffs_text
		var stamina_ratio := 0.0
		if player_ref.max_stamina > 0.0:
			stamina_ratio = clampf(player_ref.stamina / player_ref.max_stamina, 0.0, 1.0)
		stamina_bar.value = stamina_ratio * 100.0
		stamina_label.text = "Stamina %d/%d%s" % [
			roundi(player_ref.stamina), roundi(player_ref.max_stamina),
			"  (bloqueando)" if player_ref.is_blocking else "",
		]
		stamina_bar.modulate = Color(1.0, 0.75, 0.55) if stamina_ratio < 0.3 else Color.WHITE

func _buff_text() -> String:
	if GameState.active_buffs.is_empty():
		return ""
	var parts: Array[String] = []
	for buff_id in GameState.active_buffs:
		var entry: Dictionary = GameState.active_buffs[buff_id]
		var label := str(GameState.BUFFS.get(buff_id, {}).get("label", buff_id))
		parts.append("%s %.0fs" % [label, maxf(float(entry.get("time_left", 0.0)), 0.0)])
	return "Altar: " + ", ".join(parts)

func _refresh_help() -> void:
	if is_instance_valid(help_label):
		help_label.text = InputBindings.help_line()

func _find_player() -> void:
	player_ref = get_tree().get_first_node_in_group("player") as PlayerCharacter

func _refresh() -> void:
	if is_instance_valid(inventory_label):
		inventory_label.text = "Inventário: %d/%d" % [GameState.inventory.size(), GameState.INVENTORY_LIMIT]

func _show_toast(message: String) -> void:
	toast_label.text = message
	toast_time = 2.5
