extends Resource
class_name ItemSetData

## Conjunto de itens: bônus liberados por quantidade de peças equipadas.
## Cada entrada de `bonuses`: {"pieces": N, "damage": int, "health": int, "defense": int}.

const ROOT := "res://resources/items/sets"

@export var set_id: String = ""
@export var set_name: String = ""
@export var piece_total: int = 4
@export var bonuses: Array[Dictionary] = []

## Lê todos os conjuntos da pasta (usado pelo GameState e pelos testes).
static func load_all() -> Dictionary:
	var result := {}
	var dir := DirAccess.open(ROOT)
	if dir == null:
		return result
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if not dir.current_is_dir() and entry.ends_with(".tres"):
			var data := load(ROOT.path_join(entry)) as ItemSetData
			if data != null and not data.set_id.is_empty():
				result[data.set_id] = data
		entry = dir.get_next()
	dir.list_dir_end()
	return result

## Bônus ativos com `pieces` peças equipadas (soma todos os degraus alcançados).
func bonus_for(pieces: int) -> Dictionary:
	var total := {"damage": 0, "health": 0, "defense": 0}
	for entry in bonuses:
		if pieces < int(entry.get("pieces", piece_total + 1)):
			continue
		for stat in total:
			total[stat] += int(entry.get(stat, 0))
	return total

## Próximo degrau ainda não alcançado (0 = conjunto completo).
func next_threshold(pieces: int) -> int:
	var next := 0
	for entry in bonuses:
		var required := int(entry.get("pieces", piece_total))
		if pieces < required and (next == 0 or required < next):
			next = required
	return next
