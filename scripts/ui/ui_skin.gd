extends RefCounted
class_name UiSkin

## Skin de UI dos painéis. Usa os 9-slice do Crusenho TravelBook quando os PNGs
## existem em `assets/ui/crusenho/travelbook/`; senão monta um `StyleBoxFlat`
## escuro com a paleta do jogo. Nenhuma cena é trocada: só o `panel` do
## `PanelContainer` e os estados dos botões.

const TEXTURE_ROOT := "res://assets/ui/crusenho/travelbook"
const TEXTURES := {
	"panel": "panel.png",
	"panel_dark": "panel_dark.png",
	"button": "button.png",
	"button_hover": "button_hover.png",
}
const SLICE_MARGIN := 8
const FALLBACK_BG := Color("#171a21")
const FALLBACK_BG_DARK := Color("#101218")
const FALLBACK_BORDER := Color("#6b5a3e")
const FALLBACK_ACCENT := Color("#e8d9b0")

static var _styles: Dictionary = {}

static func panel_style(kind: String = "panel") -> StyleBox:
	var key := "panel:" + kind
	if _styles.has(key):
		return _styles[key] as StyleBox
	var file := str(TEXTURES.get(kind, TEXTURES["panel"]))
	var style: StyleBox = _texture_style(TEXTURE_ROOT.path_join(file))
	if style == null:
		var flat := StyleBoxFlat.new()
		flat.bg_color = FALLBACK_BG_DARK if kind == "panel_dark" else FALLBACK_BG
		flat.border_color = FALLBACK_BORDER
		flat.set_border_width_all(2)
		flat.set_corner_radius_all(4)
		flat.set_content_margin_all(12)
		style = flat
	_styles[key] = style
	return style

static func button_style(state: String = "normal") -> StyleBox:
	var key := "button:" + state
	if _styles.has(key):
		return _styles[key] as StyleBox
	var file := str(TEXTURES["button_hover"]) if state == "hover" else str(TEXTURES["button"])
	var style: StyleBox = _texture_style(TEXTURE_ROOT.path_join(file))
	if style == null:
		var flat := StyleBoxFlat.new()
		flat.bg_color = Color("#2e3442") if state == "hover" else Color("#232733")
		flat.border_color = FALLBACK_ACCENT if state == "hover" else FALLBACK_BORDER
		flat.set_border_width_all(1)
		flat.set_corner_radius_all(3)
		flat.set_content_margin_all(8)
		style = flat
	_styles[key] = style
	return style

static func texture_available(path: String) -> bool:
	return ResourceLoader.exists(path)

static func is_using_texture() -> bool:
	return texture_available(TEXTURE_ROOT.path_join(str(TEXTURES["panel"])))

## Aplica o fundo do painel. Também fixa nearest para o 9-slice não borrar.
static func apply_panel(panel: PanelContainer) -> void:
	if panel == null:
		return
	panel.add_theme_stylebox_override("panel", panel_style("panel"))
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Aplica os estados de botão recursivamente (menus construídos por código).
static func apply_buttons(root: Node) -> void:
	if root == null:
		return
	for child in root.get_children():
		if child is Button:
			var button := child as Button
			button.add_theme_stylebox_override("normal", button_style("normal"))
			button.add_theme_stylebox_override("hover", button_style("hover"))
			button.add_theme_stylebox_override("pressed", button_style("hover"))
			button.add_theme_stylebox_override("focus", button_style("hover"))
		else:
			apply_buttons(child)

static func clear_cache() -> void:
	_styles.clear()

static func _texture_style(path: String) -> StyleBoxTexture:
	if not ResourceLoader.exists(path):
		return null
	var texture := load(path) as Texture2D
	if texture == null:
		return null
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = SLICE_MARGIN
	style.texture_margin_top = SLICE_MARGIN
	style.texture_margin_right = SLICE_MARGIN
	style.texture_margin_bottom = SLICE_MARGIN
	style.set_content_margin_all(10)
	return style
