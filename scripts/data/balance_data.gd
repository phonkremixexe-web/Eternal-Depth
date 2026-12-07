extends Resource
class_name BalanceData

## Fonte única dos números de combate: arquétipos, chefe, elites e escala por andar.
## Edite `resources/balance/default_balance.tres` no inspetor para balancear sem tocar em código.

const DEFAULT_PATH := "res://resources/balance/default_balance.tres"

## Cada entrada: id, name, health, speed, damage, xp, ranged, tint e opcionalmente
## `sprite_id` (pasta em `assets/characters/enemies/`). Sem `sprite_id` a pasta é
## escolhida pelo índice, como antes.
@export var archetypes: Array[Dictionary] = []
## Dados-base do chefe (mesmas chaves dos arquétipos, sem `id`).
@export var boss: Dictionary = {}
## Segundo chefe (variante "reaver"): mesmas chaves de `boss`.
@export var boss_alt: Dictionary = {}
@export var elite_chance: float = 0.16
@export var elite_health_multiplier: float = 2.0
@export var elite_damage_multiplier: float = 1.4
@export var elite_xp_multiplier: float = 1.5
@export var floor_health_growth: float = 0.18
@export var floor_damage_growth: float = 0.18
@export var floor_xp_growth: float = 0.10

static func load_default() -> BalanceData:
	var data := load(DEFAULT_PATH) as BalanceData
	if data == null or data.archetypes.is_empty():
		push_warning("Balanceamento padrão ausente; usando valores embutidos.")
		data = BalanceData.new()
		data.install_defaults()
	return data

## Usado quando o .tres não existe (testes isolados, projeto recém-clonado).
func install_defaults() -> void:
	archetypes = [
		{"id": "rastejante", "sprite_id": "1_thug", "name": "Rastejante", "health": 42, "speed": 68.0, "damage": 7, "xp": 24, "ranged": false, "tint": Color("#9c5949")},
		{"id": "saqueador", "sprite_id": "2_survivor", "name": "Saqueador", "health": 58, "speed": 92.0, "damage": 10, "xp": 34, "ranged": false, "tint": Color("#b77b42")},
		{"id": "cultista", "sprite_id": "1_thug", "name": "Cultista", "health": 48, "speed": 58.0, "damage": 13, "xp": 38, "ranged": false, "tint": Color("#7960aa")},
		{"id": "atirador", "sprite_id": "2_survivor", "name": "Atirador", "health": 40, "speed": 62.0, "damage": 9, "xp": 40, "ranged": true, "tint": Color("#a8763f")},
	]
	boss = {"name": "O Guardião Abissal", "health": 520, "speed": 48.0, "damage": 20, "xp": 260, "ranged": false, "tint": Color("#a52d58")}
	boss_alt = {"name": "A Ceifadora do Abismo", "health": 460, "speed": 62.0, "damage": 22, "xp": 280, "ranged": false, "tint": Color("#7b4bd6")}

func archetype(index: int) -> Dictionary:
	if archetypes.is_empty():
		return {}
	var wrapped := ((index % archetypes.size()) + archetypes.size()) % archetypes.size()
	return archetypes[wrapped]

func floor_health_multiplier(floor_number: int) -> float:
	return 1.0 + floor_health_growth * float(maxi(floor_number - 1, 0))

func floor_damage_multiplier(floor_number: int) -> float:
	return 1.0 + floor_damage_growth * float(maxi(floor_number - 1, 0))

func floor_xp_multiplier(floor_number: int) -> float:
	return 1.0 + floor_xp_growth * float(maxi(floor_number - 1, 0))

## Estatísticas do arquétipo já escaladas pelo andar.
func enemy_stats(index: int, floor_number: int) -> Dictionary:
	var base := archetype(index)
	if base.is_empty():
		return {}
	return _scale(base, floor_number)

## `variant` "guardian" (padrão) ou "reaver" (segundo chefe).
func boss_stats(floor_number: int, variant: String = "guardian") -> Dictionary:
	var base := boss
	if variant == "reaver" and not boss_alt.is_empty():
		base = boss_alt
	if base.is_empty():
		return {}
	return _scale(base, floor_number)

## Pasta do chefe em `assets/characters/bosses/`. Vazio mantém a escolha antiga
## (última pasta em ordem alfabética), preservando saves e telas existentes.
func boss_sprite_id(variant: String = "guardian") -> String:
	var base := boss_alt if variant == "reaver" and not boss_alt.is_empty() else boss
	return str(base.get("sprite_id", ""))

func elite_stats(stats: Dictionary) -> Dictionary:
	var result := stats.duplicate(true)
	result["health"] = maxi(roundi(float(result.get("health", 1)) * elite_health_multiplier), 1)
	result["damage"] = maxi(roundi(float(result.get("damage", 1)) * elite_damage_multiplier), 1)
	result["xp"] = maxi(roundi(float(result.get("xp", 1)) * elite_xp_multiplier), 1)
	return result

func _scale(base: Dictionary, floor_number: int) -> Dictionary:
	var result := base.duplicate(true)
	result["health"] = maxi(roundi(float(base.get("health", 1)) * floor_health_multiplier(floor_number)), 1)
	result["damage"] = maxi(roundi(float(base.get("damage", 1)) * floor_damage_multiplier(floor_number)), 1)
	result["xp"] = maxi(roundi(float(base.get("xp", 1)) * floor_xp_multiplier(floor_number)), 1)
	return result
