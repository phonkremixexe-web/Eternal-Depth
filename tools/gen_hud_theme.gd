extends SceneTree

func _init() -> void:
	var theme := Theme.new()
	# Fonte padrão (fallback do engine).
	theme.default_font_size = 14

	# Paleta.
	var bg := Color("#171a21")
	var bg_dark := Color("#101218")
	var border := Color("#6b5a3e")
	var accent := Color("#e8d9b0")
	var text := Color("#d7c79c")
	var muted := Color("#8fa2ba")
	var info := Color("#9ecbff")

	# PanelContainer.
	var panel_flat := StyleBoxFlat.new()
	panel_flat.bg_color = bg
	panel_flat.border_color = border
	panel_flat.set_border_width_all(2)
	panel_flat.set_corner_radius_all(4)
	panel_flat.set_content_margin_all(12)
	theme.set_stylebox("panel", "PanelContainer", panel_flat)

	var panel_dark := StyleBoxFlat.new()
	panel_dark.bg_color = bg_dark
	panel_dark.border_color = border
	panel_dark.set_border_width_all(2)
	panel_dark.set_corner_radius_all(4)
	panel_dark.set_content_margin_all(12)
	theme.set_stylebox("panel", "PanelContainer", panel_dark)  # override default? keep panel as default
	# Re-set panel (light) as default for PanelContainer.
	theme.set_stylebox("panel", "PanelContainer", panel_flat)

	# Button normal/hover/pressed/focus.
	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = Color("#232733")
	btn_normal.border_color = border
	btn_normal.set_border_width_all(1)
	btn_normal.set_corner_radius_all(3)
	btn_normal.set_content_margin_all(8)
	var btn_hover := StyleBoxFlat.new()
	btn_hover.bg_color = Color("#2e3442")
	btn_hover.border_color = accent
	btn_hover.set_border_width_all(1)
	btn_hover.set_corner_radius_all(3)
	btn_hover.set_content_margin_all(8)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var style := btn_hover if state in ["hover", "pressed", "focus"] else btn_normal
		theme.set_stylebox(state, "Button", style)

	# Cores de fonte padrão.
	theme.set_color("font_color", "Label", text)
	theme.set_color("font_color", "Button", text)
	theme.set_color("font_color", "PanelContainer", text)

	# Tamanhos de fonte base.
	theme.set_font_size("font_size", "Label", 14)
	theme.set_font_size("font_size", "Button", 13)

	# ProgressBar.
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color("#1b1c22")
	bar_bg.set_corner_radius_all(2)
	bar_bg.set_content_margin_all(2)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("#a88a4a")
	bar_fill.set_corner_radius_all(2)
	bar_fill.set_content_margin_all(2)
	theme.set_stylebox("background", "ProgressBar", bar_bg)
	theme.set_stylebox("fill", "ProgressBar", bar_fill)

	# HSlider.
	theme.set_constant("separation", "HBoxContainer", 8)
	theme.set_constant("separation", "VBoxContainer", 6)

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://resources/themes"))
	var out := "res://resources/themes/hud_theme.tres"
	var err := ResourceSaver.save(theme, out)
	print("SAVE THEME -> ", out, " err=", err)
	quit()