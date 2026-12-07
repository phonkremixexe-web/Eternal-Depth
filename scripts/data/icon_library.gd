extends RefCounted
class_name IconLibrary

## Resolve os ícones 16×16 de jfranci (habilidades) e Glionox (itens) por nome
## semântico. Enquanto os packs não estão instalados, devolve `null` e a ficha
## simplesmente não desenha o ícone — nada quebra.
##
## Convenção de arquivos (16×16, PNG):
##   assets/ui/icons/skills/<id>.png   (escudo, bota, coracao, espada, ...)
##   assets/ui/icons/items/<id>.png    (weapon_sword, armor, ring, ...)

const SKILL_DIR := "res://assets/ui/icons/skills"
const ITEM_DIR := "res://assets/ui/icons/items"

const SLOT_FALLBACK := {
	"weapon": "weapon_sword",
	"armor": "armor",
	"amulet": "amulet",
	"ring": "ring",
}

## Ordem importa: a primeira palavra encontrada no nome vence.
const ITEM_KEYWORDS: Array = [
	{"words": ["espada", "sword", "lâmina", "lamina", "blade"], "icon": "weapon_sword"},
	{"words": ["machado", "axe"], "icon": "weapon_axe"},
	{"words": ["adaga", "dagger", "faca"], "icon": "weapon_dagger"},
	{"words": ["arco", "bow"], "icon": "weapon_bow"},
	{"words": ["cajado", "staff", "varinha", "wand"], "icon": "weapon_staff"},
	{"words": ["armadura", "armor", "peitoral", "couraça", "couraca"], "icon": "armor"},
	{"words": ["amuleto", "amulet", "colar", "talismã", "talisma"], "icon": "amulet"},
	{"words": ["anel", "ring"], "icon": "ring"},
	{"words": ["poção", "pocao", "potion", "elixir"], "icon": "potion"},
	{"words": ["chave", "key"], "icon": "key"},
	{"words": ["livro", "book", "tomo"], "icon": "book"},
]

static var _cache: Dictionary = {}

static func skill_path(icon_id: String) -> String:
	return SKILL_DIR.path_join(icon_id + ".png")

static func skill_icon(icon_id: String) -> Texture2D:
	if icon_id.strip_edges().is_empty():
		return null
	return _load(skill_path(icon_id))

static func item_path(item: ItemData) -> String:
	var icon_id := item_icon_id(item)
	if icon_id.is_empty():
		return ""
	return ITEM_DIR.path_join(icon_id + ".png")

static func item_icon(item: ItemData) -> Texture2D:
	if item == null:
		return null
	return _load(item_path(item))

## Id semântico do ícone: palavra-chave do nome, senão fallback do slot.
static func item_icon_id(item: ItemData) -> String:
	if item == null:
		return ""
	var lowered := item.display_name().to_lower()
	for entry in ITEM_KEYWORDS:
		var words: Array = entry.get("words", [])
		for word in words:
			if lowered.contains(str(word)):
				return str(entry.get("icon", ""))
	return str(SLOT_FALLBACK.get(item.slot, "misc"))

static func clear_cache() -> void:
	_cache.clear()

static func _load(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _cache.has(path):
		return _cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		_cache[path] = null
		return null
	var texture := load(path) as Texture2D
	_cache[path] = texture
	return texture
