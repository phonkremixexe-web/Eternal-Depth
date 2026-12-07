extends RefCounted
class_name LootGenerator

## Gera ItemData de forma determinística a partir de um RandomNumberGenerator.
## Raridade define número de afixos; chefe garante pelo menos Lendário.

const NAMES := {
	"weapon": ["Lâmina Esquecida", "Cutelo do Abismo", "Espada Rachada", "Adaga das Cinzas"],
	"armor": ["Couraça Antiga", "Peitoral do Vigia", "Manto Rasgado", "Cota do Abismo"],
	"amulet": ["Amuleto das Cinzas", "Talismã do Guardião", "Colar Afogado"],
	"ring": ["Anel do Vigia", "Anel de Osso", "Sinete Abissal"],
}
const RARITY_AFFIXES: Array[int] = [0, 1, 2, 3, 4]
const AFFIX_STATS: Array[String] = ["damage", "health", "defense"]
## Chance de um item Raro+ virar peça de conjunto (quando o jogo informa os conjuntos).
const SET_CHANCE := 0.25

static func roll(rng: RandomNumberGenerator, level: int, slot_hint: String = "", boss_drop: bool = false, sets: Dictionary = {}) -> ItemData:
	return _build(rng, level, slot_hint, _roll_rarity(rng, boss_drop), sets)

## Item de raridade fixa (crafting).
static func create(rng: RandomNumberGenerator, level: int, slot: String, rarity: int, sets: Dictionary = {}) -> ItemData:
	return _build(rng, level, slot, clampi(rarity, 0, ItemData.RARITY_LABELS.size() - 1), sets)

static func _build(rng: RandomNumberGenerator, level: int, slot_hint: String, rarity: int, sets: Dictionary) -> ItemData:
	var item := ItemData.new()
	item.id = str(rng.randi())
	item.rarity = rarity
	item.slot = slot_hint if ItemData.SLOTS.has(slot_hint) else ItemData.SLOTS[rng.randi_range(0, ItemData.SLOTS.size() - 1)]
	item.item_level = maxi(level, 1)
	item.base_power = rng.randi_range(4, 14) + maxi(level, 1) + item.rarity * 2
	var names: Array = NAMES.get(item.slot, ["Relíquia"])
	item.item_name = str(names[rng.randi_range(0, names.size() - 1)])
	item.affixes = _affixes_for(rng, item.item_level, item.rarity)
	if item.rarity >= ItemData.Rarity.RARE and not sets.is_empty() and rng.randf() < SET_CHANCE:
		var ids: Array = sets.keys()
		ids.sort()
		item.set_id = str(ids[rng.randi_range(0, ids.size() - 1)])
	return item

## Encantamento: mantém raridade/poder e rerola todos os afixos.
static func reroll_affixes(rng: RandomNumberGenerator, item: ItemData) -> void:
	if item == null:
		return
	item.affixes = _affixes_for(rng, item.item_level, item.rarity)

## Afixo de um stat específico (encantamento dirigido).
static func roll_affix_for(rng: RandomNumberGenerator, level: int, rarity: int, stat: String) -> Dictionary:
	return {"stat": stat, "value": _affix_value(rng, level, rarity, stat)}

static func _affixes_for(rng: RandomNumberGenerator, level: int, rarity: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var count: int = RARITY_AFFIXES[clampi(rarity, 0, RARITY_AFFIXES.size() - 1)]
	for i in range(count):
		result.append(_roll_affix(rng, level, rarity))
	return result

static func _roll_rarity(rng: RandomNumberGenerator, boss_drop: bool) -> int:
	if boss_drop:
		return ItemData.Rarity.LEGENDARY if rng.randf() < 0.7 else ItemData.Rarity.MYTHIC
	var roll := rng.randi_range(1, 100)
	if roll <= 45:
		return ItemData.Rarity.NORMAL
	if roll <= 75:
		return ItemData.Rarity.MAGIC
	if roll <= 91:
		return ItemData.Rarity.RARE
	if roll <= 98:
		return ItemData.Rarity.LEGENDARY
	return ItemData.Rarity.MYTHIC

static func _roll_affix(rng: RandomNumberGenerator, level: int, rarity: int) -> Dictionary:
	var stat: String = AFFIX_STATS[rng.randi_range(0, AFFIX_STATS.size() - 1)]
	return {"stat": stat, "value": _affix_value(rng, level, rarity, stat)}

static func _affix_value(rng: RandomNumberGenerator, level: int, rarity: int, stat: String) -> int:
	var value := 0
	match stat:
		"damage":
			value = rng.randi_range(1, 3) + rarity + maxi(level / 8, 0)
		"health":
			value = rng.randi_range(4, 10) + rarity * 3 + maxi(level / 4, 0)
		_:
			value = rng.randi_range(1, 3) + rarity + maxi(level / 10, 0)
	return value
