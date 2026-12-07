extends Node

## Telemetria local da descida (não persistida): tempo do andar, tempo por sala,
## mortes, dano tomado, ouro e XP ganhos. Alimenta o resumo de fim de andar e o QA de sessão.

var deaths: int = 0
var damage_taken: int = 0
var damage_dealt: int = 0
var kills: int = 0
var gold_earned: int = 0
var xp_earned: int = 0
var floor_time: float = 0.0
## room_id -> segundos acumulados no andar.
var room_times: Dictionary = {}
var current_room: int = -1

func _ready() -> void:
	GameState.gold_gained.connect(_on_gold_gained)
	GameState.xp_gained.connect(_on_xp_gained)
	GameState.damage_taken.connect(_on_damage_taken)

## Zera os contadores ao gerar um andar novo.
func begin_floor() -> void:
	deaths = 0
	damage_taken = 0
	damage_dealt = 0
	kills = 0
	gold_earned = 0
	xp_earned = 0
	floor_time = 0.0
	room_times.clear()
	current_room = -1

## Chamado pelo mundo a cada quadro de física (não conta tempo com o jogo pausado).
func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	floor_time += delta
	if current_room >= 0:
		room_times[current_room] = float(room_times.get(current_room, 0.0)) + delta

func enter_room(room_id: int) -> void:
	current_room = room_id

func register_death() -> void:
	deaths += 1

func register_kill() -> void:
	kills += 1

## Dano causado pelo jogador (ataque básico e habilidades).
func register_damage_dealt(amount: int) -> void:
	damage_dealt += maxi(amount, 0)

func average_room_seconds() -> float:
	if room_times.is_empty():
		return 0.0
	var total := 0.0
	for value in room_times.values():
		total += float(value)
	return total / float(room_times.size())

func floor_totals() -> Dictionary:
	return {
		"time": floor_time,
		"deaths": deaths,
		"damage_taken": damage_taken,
		"damage_dealt": damage_dealt,
		"kills": kills,
		"gold": gold_earned,
		"xp": xp_earned,
		"rooms": room_times.size(),
		"average_room_time": average_room_seconds(),
		"room_times": room_times.duplicate(true),
	}

func _on_gold_gained(amount: int) -> void:
	gold_earned += maxi(amount, 0)

func _on_xp_gained(amount: int) -> void:
	xp_earned += maxi(amount, 0)

func _on_damage_taken(amount: int) -> void:
	damage_taken += maxi(amount, 0)
