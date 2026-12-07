extends Resource
class_name ItemData

## Item de loot com raridade, poder base e afixos. Substitui os dicionários soltos:
## `bonuses()` concentra os bônus derivados e `to_dict()`/`from_dict()` cuidam do save.

enum Rarity { NORMAL, MAGIC, RARE, LEGENDARY, MYTHIC }

const RARITY_LABELS: Array[String] = ["Normal", "Mágico", "Raro", "Lendário", "Mítico"]
const RARITY_COLORS: Array[Color] = [
	Color("#dddddd"), Color("#55aaff"), Color("#f2d34e"), Color("#e99a48"), Color("#dc65df"),
]
const SLOT_LABELS := {
	"weapon": "Arma",
	"armor": "Armadura",
	"amulet": "Amuleto",
	"ring": "Anel",
}
const AFFIX_LABELS := {
	"damage": "Dano",
	"health": "Vida",
	"defense": "Defesa",
}
const SLOTS: Array[String] = ["weapon", "armor", "amulet", "ring"]

@export var id: String = ""
@export var item_name: String = "Item"
@export var slot: String = "weapon"
@export var rarity: int = Rarity.NORMAL
## Poder base do slot (arma = dano, armadura = defesa, amuleto = vida, anel = dano/3).
@export var base_power: int = 1
@export var item_level: int = 1
## Id do conjunto (ItemSetData); vazio = item solto.
@export var set_id: String = ""
## [{"stat": "damage"|"health"|"defense", "value": int}]
@export var affixes: Array[Dictionary] = []

func rarity_label() -> String:
	return RARITY_LABELS[clampi(rarity, 0, RARITY_LABELS.size() - 1)]

func rarity_color() -> Color:
	return RARITY_COLORS[clampi(rarity, 0, RARITY_COLORS.size() - 1)]

func slot_label() -> String:
	return str(SLOT_LABELS.get(slot, slot))

func display_name() -> String:
	return item_name

## Bônus efetivos: base do slot + afixos.
func bonuses() -> Dictionary:
	var result := {"damage": 0, "health": 0, "defense": 0}
	var power := maxi(base_power, 0)
	match slot:
		"weapon":
			result["damage"] += power
		"armor":
			result["defense"] += maxi(power / 2, 1)
		"amulet":
			result["health"] += power * 2
		"ring":
			result["damage"] += maxi(power / 3, 1)
	for affix in affixes:
		var stat := str(affix.get("stat", ""))
		if result.has(stat):
			result[stat] += int(affix.get("value", 0))
	return result

func affix_total(stat: String) -> int:
	var total := 0
	for affix in affixes:
		if str(affix.get("stat", "")) == stat:
			total += int(affix.get("value", 0))
	return total

func affix_text() -> String:
	if affixes.is_empty():
		return ""
	var parts: Array[String] = []
	for affix in affixes:
		var stat := str(affix.get("stat", ""))
		parts.append("+%d %s" % [int(affix.get("value", 0)), str(AFFIX_LABELS.get(stat, stat))])
	return ", ".join(parts)

func summary() -> String:
	var bonus_parts: Array[String] = []
	for stat in ["damage", "health", "defense"]:
		var value := affix_total(stat)
		if value != 0:
			bonus_parts.append("+%d %s" % [value, AFFIX_LABELS[stat]])
	if bonus_parts.is_empty():
		return "%s [%s]" % [display_name(), rarity_label()]
	return "%s [%s] %s" % [display_name(), rarity_label(), ", ".join(bonus_parts)]

## Diferença de bônus em relação a outro item do mesmo slot (positivo = melhor).
func comparison(other: ItemData) -> Dictionary:
	var mine := bonuses()
	if other == null:
		return mine
	var theirs := other.bonuses()
	return {
		"damage": int(mine["damage"]) - int(theirs["damage"]),
		"health": int(mine["health"]) - int(theirs["health"]),
		"defense": int(mine["defense"]) - int(theirs["defense"]),
	}

func to_dict() -> Dictionary:
	return {
		"id": id,
		"name": item_name,
		"slot": slot,
		"rarity": rarity,
		"base_power": base_power,
		"item_level": item_level,
		"set_id": set_id,
		"affixes": affixes.duplicate(true),
	}

static func from_dict(data: Dictionary) -> ItemData:
	if data.is_empty():
		return null
	var item := ItemData.new()
	item.id = str(data.get("id", ""))
	item.item_name = str(data.get("name", data.get("item_name", "Item")))
	item.slot = str(data.get("slot", data.get("type", "weapon")))
	item.rarity = clampi(int(data.get("rarity", 0)), 0, RARITY_LABELS.size() - 1)
	item.base_power = maxi(int(data.get("base_power", data.get("power", 1))), 0)
	item.item_level = maxi(int(data.get("item_level", 1)), 1)
	item.set_id = str(data.get("set_id", ""))
	for affix in data.get("affixes", []):
		if affix is Dictionary and AFFIX_LABELS.has(str(affix.get("stat", ""))):
			item.affixes.append({"stat": str(affix["stat"]), "value": int(affix.get("value", 0))})
	return item

## Converte o formato antigo (dicionário com "type"/"power"/raridade em texto).
static func from_legacy(value: Variant) -> ItemData:
	if value is ItemData:
		return value
	if not value is Dictionary:
		return null
	var data: Dictionary = (value as Dictionary).duplicate(true)
	if data.has("rarity") and data["rarity"] is String:
		data["rarity"] = RARITY_LABELS.find(str(data["rarity"]))
	if not data.has("name") and data.has("item_name"):
		data["name"] = data["item_name"]
	return from_dict(data)
