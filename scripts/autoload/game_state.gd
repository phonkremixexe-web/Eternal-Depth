extends Node
class_name GlobalGameState

signal player_stats_changed
signal inventory_changed
signal equipment_changed
signal derived_changed
signal buffs_changed
signal loot_message(message: String)
## Pedido de efeito sonoro; o AudioDirector escuta e toca o stream correspondente.
signal audio_cue(cue: String)
## Telemetria local: o RunStats escuta estes sinais para o resumo/QA de sessão.
signal gold_gained(amount: int)
signal xp_gained(amount: int)
signal damage_taken(amount: int)
## Teclas remapeadas mudaram (o InputBindings e o HUD escutam).
signal keybindings_changed
## Essência (moeda de craft) mudou.
signal essence_changed
## Nível/pontos de Excelência mudaram.
signal excellence_changed
## Dificuldade escolhida mudou.
signal difficulty_changed
## Bestiário atualizado.
signal bestiary_changed
## Progresso das tarefas diárias mudou.
signal daily_changed
## Pontos ou nós da árvore de habilidades mudaram.
signal skills_changed

const EQUIP_SLOTS: Array[String] = ["weapon", "armor", "amulet", "ring"]
## Buffs de altar: valem só no andar atual (o mundo os limpa ao gerar o andar).
const BUFFS := {
	"furia": {"label": "Fúria", "damage_bonus": 0.3, "defense_bonus": 0, "speed_bonus": 0.0},
	"guarda": {"label": "Guarda", "damage_bonus": 0.0, "defense_bonus": 6, "speed_bonus": 0.0},
	"vento": {"label": "Vento", "damage_bonus": 0.0, "defense_bonus": 0, "speed_bonus": 0.25},
}


var player_level: int = 1
var player_xp: int = 0
var attribute_points: int = 0
var attributes: Dictionary = {
	"strength": 5,
	"agility": 5,
	"defense": 5,
	"vitality": 5
}
## Limite de itens carregados (equipamento não conta).
const INVENTORY_LIMIT := 24
## Nível máximo normal; a partir daqui começa a Excelência.
const MAX_LEVEL := 60
## Teto de Excelência (cada nível dá 1 ponto).
const EXCELLENCE_MAX := 10
## Faixas de Excelência: pontos gastos viram bônus em derived().
const EXCELLENCE_TRACKS := {
	"damage": {"label": "Dano", "per_point": 2},
	"health": {"label": "Vida", "per_point": 10},
	"defense": {"label": "Defesa", "per_point": 1},
}
## Eventos do andar (0.5): bônus/malefícios ativos até descer.
const EVENTS := {
	"furia": {"label": "Fúria Abissal", "damage_pct": 0.15},
	"guarda": {"label": "Guarda Antiga", "defense": 3},
	"vigor": {"label": "Vigor Antigo", "health": 15},
	"nevoa": {"label": "Névoa Densa", "speed_pct": -0.12},
}
## Tarefas diárias locais (recompensa em essência ao completar).
const DAILY_TASKS := [
	{"id": "rooms", "label": "Limpe 3 salas", "target": 3, "reward": 8},
	{"id": "kills", "label": "Derrote 15 inimigos", "target": 15, "reward": 10},
	{"id": "loot", "label": "Colete 5 itens", "target": 5, "reward": 6},
]
## Tarefas semanais locais (Marco 0.53): reset por semana do relógio.
const WEEKLY_TASKS := [
	{"id": "floors", "label": "Desça 2 andares", "target": 2, "reward": 25},
	{"id": "bosses", "label": "Derrote 1 chefe", "target": 1, "reward": 30},
	{"id": "elites", "label": "Derrote 3 elites", "target": 3, "reward": 20},
]
## Receitas de forja com materiais (fragmentos) além da essência.
const RECIPES := [
	{"id": "ember_blade", "label": "Lâmina de Brasa", "slot": "weapon", "rarity": 3, "essence": 30, "fragments": 4},
	{"id": "ward_plate", "label": "Placa da Vigília", "slot": "armor", "rarity": 3, "essence": 30, "fragments": 4},
	{"id": "abyss_ring", "label": "Anel do Abismo", "slot": "ring", "rarity": 4, "essence": 60, "fragments": 8},
]
## Filtro de coleta automática: só coleta itens com raridade >= índice.
const LOOT_FILTER_LABELS: Array[String] = ["Tudo", "Mágico+", "Raro+", "Lendário+", "Mítico+"]
## Dificuldades liberadas no nível 60 (valem para os próximos andares).
const DIFFICULTY_LABELS: Array[String] = ["Normal", "Pesadelo", "Tormento", "Infernal"]
const DIFFICULTY_SCALE: Array[float] = [1.0, 1.35, 1.7, 2.1]
## Versão do formato de save; o SaveManager grava e lê este número.
const SAVE_VERSION := 2
## Árvore de habilidades (0.50, escolha real no 0.54): dois nós por nível
## (5/12/20) e um ponto por nível, então o jogador escolhe 1 de 2 em cada
## degrau. Os bônus reutilizam dano/vida/defesa/velocidade.
const SKILL_TREE := {
	"kael": [
		{"id": "kael_bastion", "label": "Bastião", "level": 5, "description": "+4 de defesa", "icon": "escudo", "bonus": {"defense": 4}},
		{"id": "kael_impeto", "label": "Ímpeto", "level": 5, "description": "+8% de velocidade", "icon": "bota", "bonus": {"speed_pct": 0.08}},
		{"id": "kael_bulwark", "label": "Baluarte", "level": 12, "description": "+25 de vida", "icon": "coracao", "bonus": {"health": 25}},
		{"id": "kael_retort", "label": "Represália", "level": 12, "description": "+3 de dano", "icon": "espada", "bonus": {"damage": 3}},
		{"id": "kael_contragolpe", "label": "Contra-Golpe", "level": 20, "description": "+6 de dano", "icon": "espada", "bonus": {"damage": 6}},
		{"id": "kael_muralha", "label": "Muralha", "level": 20, "description": "+6 de defesa", "icon": "escudo", "bonus": {"defense": 6}},
	],
	"lyra": [
		{"id": "lyra_venom", "label": "Peçonha", "level": 5, "description": "+3 de dano", "icon": "veneno", "bonus": {"damage": 3}},
		{"id": "lyra_passo", "label": "Passo Leve", "level": 5, "description": "+8% de velocidade", "icon": "bota", "bonus": {"speed_pct": 0.08}},
		{"id": "lyra_evasion", "label": "Evasão", "level": 12, "description": "+8% de velocidade", "icon": "bota", "bonus": {"speed_pct": 0.08}},
		{"id": "lyra_seiva", "label": "Seiva", "level": 12, "description": "+15 de vida", "icon": "coracao", "bonus": {"health": 15}},
		{"id": "lyra_execution", "label": "Execução", "level": 20, "description": "+6 de dano", "icon": "espada", "bonus": {"damage": 6}},
		{"id": "lyra_presas", "label": "Presas Gêmeas", "level": 20, "description": "+4 de defesa", "icon": "escudo", "bonus": {"defense": 4}},
	],
	"eldrin": [
		{"id": "eldrin_focus", "label": "Foco Arcano", "level": 5, "description": "+4 de dano", "icon": "fogo", "bonus": {"damage": 4}},
		{"id": "eldrin_veu", "label": "Véu", "level": 5, "description": "+3 de defesa", "icon": "escudo", "bonus": {"defense": 3}},
		{"id": "eldrin_ward", "label": "Égide", "level": 12, "description": "+15 de vida", "icon": "coracao", "bonus": {"health": 15}},
		{"id": "eldrin_fluxo", "label": "Fluxo", "level": 12, "description": "+8% de velocidade", "icon": "bota", "bonus": {"speed_pct": 0.08}},
		{"id": "eldrin_frost", "label": "Inverno", "level": 20, "description": "+3 de defesa", "icon": "escudo", "bonus": {"defense": 3}},
		{"id": "eldrin_cataclismo", "label": "Cataclismo", "level": 20, "description": "+6 de dano", "icon": "fogo", "bonus": {"damage": 6}},
	],
	"ragnor": [
		{"id": "ragnor_aim", "label": "Mira Firme", "level": 5, "description": "+3 de dano", "icon": "arco", "bonus": {"damage": 3}},
		{"id": "ragnor_trilha", "label": "Trilha", "level": 5, "description": "+8% de velocidade", "icon": "bota", "bonus": {"speed_pct": 0.08}},
		{"id": "ragnor_endurance", "label": "Fôlego", "level": 12, "description": "+20 de vida", "icon": "coracao", "bonus": {"health": 20}},
		{"id": "ragnor_couraca", "label": "Couraça", "level": 12, "description": "+3 de defesa", "icon": "escudo", "bonus": {"defense": 3}},
		{"id": "ragnor_trap", "label": "Armadilheiro", "level": 20, "description": "+4 de defesa", "icon": "armadilha", "bonus": {"defense": 4}},
		{"id": "ragnor_tiro_duplo", "label": "Tiro Duplo", "level": 20, "description": "+6 de dano", "icon": "arco", "bonus": {"damage": 6}},
	],
}
## Essência rendida ao desmontar, por raridade (Normal → Mítico).
const SALVAGE_ESSENCE: Array[int] = [1, 2, 4, 7, 11]
## Custo de encantamento por raridade (Normal não tem afixos para rerolar).
const ENCHANT_COST: Array[int] = [0, 6, 9, 13, 18]
## Custo de forja por raridade; Normal não é forjável.
const CRAFT_COST: Array[int] = [0, 0, 20, 32, 48]
## Preço em ouro da loja do Ferreiro por raridade (Normal/Mágico não vendáveis por ouro).
const SHOP_GOLD_COST: Array[int] = [0, 0, 40, 64, 96]
var inventory: Array[ItemData] = []
## Moeda de craft, persistida no save.
var essence: int = 0
var excellence_level: int = 0
var excellence_points: int = 0
## track (damage/health/defense) -> pontos investidos.
var excellence: Dictionary = {"damage": 0, "health": 0, "defense": 0}
## Pontos de habilidade: um por nó da árvore, rendido no nível do próprio nó.
var skill_points: int = 0
## class_id -> Array[String] de nós aprendidos.
var skill_nodes: Dictionary = {}
## Índice em DIFFICULTY_LABELS.
var difficulty: int = 0
## Raridade mínima para coleta automática (0 = tudo).
var loot_filter: int = 0
## Id em EVENTS do evento do andar atual (vazio = nenhum).
var floor_event: String = ""
## Data (AAAA-MM-DD) das tarefas atuais e progresso por id.
var daily_date: String = ""
var daily_progress: Dictionary = {}
## Semana das tarefas semanais e progresso por id (Marco 0.53).
var weekly_key: String = ""
var weekly_progress: Dictionary = {}
## Testes podem fixar a semana; 0 usa a semana do relógio do sistema.
var week_override: int = 0
## Fragmentos ganhos ao desmontar itens; consumidos pelas receitas.
var fragments: int = 0
## Testes/capturas podem fixar a data; vazio usa a data do sistema.
var date_override: String = ""
## RNG dos encantamentos; testes fixam a seed.
var item_rng := RandomNumberGenerator.new()
## slot -> ItemData (weapon, armor, amulet, ring)
var equipment: Dictionary = {}
var gold: int = 0
var keys: int = 0
## buff_id -> {"time_left": float}
var active_buffs: Dictionary = {}
var selected_character_id: String = "kael"
var dungeon_seed: int = 0
## Desafio diário: usa a seed determinística do dia.
var daily_challenge: bool = false
## Andar atual da descida (1 = primeiro andar).
var floor_number: int = 1
## Mortes acumuladas na descida atual.
var floor_deaths: int = 0
## Preferências do jogador (persistidas no save).
var sfx_volume: float = 0.8
var music_volume: float = 0.6
## Acessibilidade: reduz tremor de câmera e VFX intensos.
var reduce_motion: bool = false
## Bestiário: id -> {name, kills, max_health, damage, xp, ranged, elite, boss}.
var bestiary: Dictionary = {}
## Acessibilidade: aumenta a escala da UI.
var large_font: bool = false
## Resource único de números de combate (recursos/balance/default_balance.tres).
var balance: BalanceData
## action -> physical_keycode de teclado (0 = ação sem tecla). Persistido no save.
var keybindings: Dictionary = {}
## set_id -> ItemSetData (carregados de resources/items/sets).
var item_sets: Dictionary = {}

# Bases da classe escolhida (usadas para derivar os atributos finais).
var class_base_health: int = 120
var class_base_damage: int = 24
var class_base_speed: float = 185.0

func _ready() -> void:
	balance = BalanceData.load_default()
	item_sets = ItemSetData.load_all()
	item_rng.randomize()
	ensure_daily_tasks()
	ensure_weekly_tasks()

func play_cue(cue: String) -> void:
	audio_cue.emit(cue)

## Escala de vida dos inimigos por andar (1.0 no primeiro andar), vinda do Resource de balanceamento.
func difficulty_scale() -> float:
	if balance == null:
		balance = BalanceData.load_default()
	return balance.floor_health_multiplier(floor_number) * difficulty_multiplier()

func report_damage(amount: int) -> void:
	if amount > 0:
		damage_taken.emit(amount)

func set_volumes(sfx: float, music: float) -> void:
	sfx_volume = clampf(sfx, 0.0, 1.0)
	music_volume = clampf(music, 0.0, 1.0)

func configure_from_class(data: CharacterClassData) -> void:
	if data == null:
		return
	selected_character_id = data.class_id
	class_base_health = data.base_health
	class_base_damage = data.base_damage
	class_base_speed = data.move_speed
	attributes = data.starting_attributes.duplicate(true)
	player_stats_changed.emit()
	derived_changed.emit()

func equip_slots() -> Array[String]:
	return EQUIP_SLOTS.duplicate()

func xp_required_for_level(level: int) -> int:
	return 100 + (level - 1) * 35

## XP para o próximo nível de Excelência (1-based).
func excellence_required(level: int) -> int:
	return 600 + maxi(level - 1, 0) * 150

func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	player_xp += amount
	xp_gained.emit(amount)
	while player_level < MAX_LEVEL and player_xp >= xp_required_for_level(player_level):
		player_xp -= xp_required_for_level(player_level)
		player_level += 1
		attribute_points += 1
		if skill_point_levels().has(player_level):
			skill_points += 1
			skills_changed.emit()
		play_cue("level")
		loot_message.emit("Nível %d alcançado! +1 ponto de atributo." % player_level)
	while player_level >= MAX_LEVEL and excellence_level < EXCELLENCE_MAX and player_xp >= excellence_required(excellence_level + 1):
		player_xp -= excellence_required(excellence_level + 1)
		excellence_level += 1
		excellence_points += 1
		play_cue("level")
		loot_message.emit("Excelência %d alcançada! +1 ponto de Excelência." % excellence_level)
		excellence_changed.emit()
	if excellence_level >= EXCELLENCE_MAX:
		player_xp = mini(player_xp, excellence_required(EXCELLENCE_MAX))
	player_stats_changed.emit()

## Excelência e dificuldade só existem depois do nível 60.
func can_choose_difficulty() -> bool:
	return player_level >= MAX_LEVEL

func difficulty_multiplier() -> float:
	return DIFFICULTY_SCALE[clampi(difficulty, 0, DIFFICULTY_SCALE.size() - 1)]

## Troca a dificuldade (aplicada ao gerar o próximo andar).
func set_difficulty(index: int) -> bool:
	if not can_choose_difficulty() or index < 0 or index >= DIFFICULTY_LABELS.size():
		return false
	if index == difficulty:
		return true
	difficulty = index
	difficulty_changed.emit()
	loot_message.emit("Dificuldade: %s (próximo andar)." % DIFFICULTY_LABELS[difficulty])
	return true

## Aplica a dificuldade escolhida aos números de inimigos e chefes.
func apply_difficulty(stats: Dictionary) -> Dictionary:
	var result := stats.duplicate(true)
	var multiplier := difficulty_multiplier()
	if is_equal_approx(multiplier, 1.0):
		return result
	result["health"] = maxi(roundi(float(result.get("health", 1)) * multiplier), 1)
	result["damage"] = maxi(roundi(float(result.get("damage", 1)) * multiplier), 1)
	return result

## Gasta 1 ponto de Excelência em dano, vida ou defesa.
func spend_excellence(track: String) -> bool:
	if excellence_points <= 0 or not EXCELLENCE_TRACKS.has(track):
		return false
	excellence_points -= 1
	excellence[track] = int(excellence.get(track, 0)) + 1
	excellence_changed.emit()
	derived_changed.emit()
	player_stats_changed.emit()
	loot_message.emit("Excelência: +1 %s." % str(EXCELLENCE_TRACKS[track]["label"]))
	return true

## Bestiário: registra a descoberta de um inimigo (sem incrementar abates).
func register_bestiary_entry(enemy) -> void:
	if enemy == null:
		return
	var key := str(enemy.bestiary_id)
	if key.is_empty():
		key = str(enemy.display_name)
	if key.is_empty() or bestiary.has(key):
		return
	bestiary[key] = {
		"id": key,
		"name": str(enemy.display_name),
		"kills": 0,
		"max_health": int(enemy.max_health),
		"damage": int(enemy.contact_damage),
		"xp": int(enemy.xp_reward),
		"ranged": bool(enemy.is_ranged),
		"elite": bool(enemy.is_elite),
		"boss": bool(enemy.is_boss),
	}
	bestiary_changed.emit()

## Bestiário: registra um abate (incrementa contador).
func register_bestiary_kill(enemy) -> void:
	if enemy == null:
		return
	var key := str(enemy.bestiary_id)
	if key.is_empty():
		key = str(enemy.display_name)
	if key.is_empty():
		return
	if not bestiary.has(key):
		bestiary[key] = {
			"id": key,
			"name": str(enemy.display_name),
			"kills": 0,
			"max_health": int(enemy.max_health),
			"damage": int(enemy.contact_damage),
			"xp": int(enemy.xp_reward),
			"ranged": bool(enemy.is_ranged),
			"elite": bool(enemy.is_elite),
			"boss": bool(enemy.is_boss),
		}
	bestiary[key]["kills"] = int(bestiary[key].get("kills", 0)) + 1
	bestiary_changed.emit()

## Aceita ItemData ou o dicionário antigo (convertido); retorna false com inventário cheio.
func add_item(item: Variant) -> bool:
	var data := _as_item(item)
	if data == null:
		return false
	if inventory.size() >= INVENTORY_LIMIT:
		loot_message.emit("Inventário cheio (%d). Equipe, descarte ou volte depois." % INVENTORY_LIMIT)
		return false
	inventory.append(data)
	inventory_changed.emit()
	loot_message.emit("Coletado: %s" % data.summary())
	return true

## Converte o valor recebido em ItemData (mantém compatibilidade com saves antigos).
func _as_item(value: Variant) -> ItemData:
	if value is ItemData:
		return value
	if value is Dictionary:
		return ItemData.from_legacy(value)
	return null

## Bônus do item comparados ao equipado no mesmo slot (vazio = sem diferença).
func compare_with_equipped(item: Variant) -> Dictionary:
	var data := _as_item(item)
	if data == null:
		return {}
	var equipped := equipment.get(data.slot, null) as ItemData
	return data.comparison(equipped)

func inventory_is_full() -> bool:
	return inventory.size() >= INVENTORY_LIMIT

## Remove um item do inventário (não mexe no equipamento).
func discard_item(item: Variant) -> bool:
	var data := _as_item(item)
	if data == null:
		return false
	var index := inventory.find(data)
	if index < 0:
		return false
	inventory.remove_at(index)
	inventory_changed.emit()
	loot_message.emit("Descartado: %s" % data.display_name())
	return true

## Essência que o item rende ao ser desmontado.
func salvage_value(item: Variant) -> int:
	var data := _as_item(item)
	if data == null:
		return 0
	return SALVAGE_ESSENCE[clampi(data.rarity, 0, SALVAGE_ESSENCE.size() - 1)]

## Desmonta um item do inventário em essência; equipado é recusado.
func salvage_item(item: Variant) -> int:
	var data := _as_item(item)
	if data == null or not inventory.has(data):
		loot_message.emit("Só itens do inventário podem ser desmontados.")
		return 0
	var gained := salvage_value(data)
	inventory.erase(data)
	essence += gained
	fragments += 1
	inventory_changed.emit()
	essence_changed.emit()
	loot_message.emit("Desmontado: %s (+%d essência, +1 fragmento)." % [data.display_name(), gained])
	return gained

func enchant_cost(item: Variant) -> int:
	var data := _as_item(item)
	if data == null:
		return 0
	return ENCHANT_COST[clampi(data.rarity, 0, ENCHANT_COST.size() - 1)]

## Custo de forjar um item na raridade pedida (0 = não forjável).
func craft_cost(rarity: int) -> int:
	return CRAFT_COST[clampi(rarity, 0, CRAFT_COST.size() - 1)]

## Forja um item do slot/raridade pedidos; devolve o item ou null se faltar espaço/essência.
## `silent` suprime as mensagens de loot (útil quando o chamador emite a sua própria).
func craft_item(slot: String, rarity: int, silent: bool = false) -> ItemData:
	if not ItemData.SLOTS.has(slot):
		if not silent:
			loot_message.emit("Slot inválido para forja.")
		return null
	var cost := craft_cost(rarity)
	if cost <= 0:
		if not silent:
			loot_message.emit("Só é possível forjar itens Mágicos ou melhores.")
		return null
	if inventory_is_full():
		if not silent:
			loot_message.emit("Inventário cheio (%d)." % INVENTORY_LIMIT)
		return null
	if essence < cost:
		if not silent:
			loot_message.emit("Essência insuficiente (%d/%d)." % [essence, cost])
		return null
	essence -= cost
	var item := LootGenerator.create(item_rng, player_level, slot, rarity, item_sets)
	inventory.append(item)
	inventory_changed.emit()
	essence_changed.emit()
	if not silent:
		loot_message.emit("Forjado: %s." % item.summary())
	return item

## Loja do Ferreiro: compra item por slot/raridade pagando ouro ou essência.
## Mantém `craft_item` (forja por essência) intacto; use `use_gold=true` para pagar em ouro.
func shop_gold_cost(rarity: int) -> int:
	return SHOP_GOLD_COST[clampi(rarity, 0, SHOP_GOLD_COST.size() - 1)]

func shop_buy(slot: String, rarity: int, use_gold: bool = false, silent: bool = false) -> ItemData:
	if not ItemData.SLOTS.has(slot):
		if not silent:
			loot_message.emit("Slot inválido para compra.")
		return null
	var cost := 0
	var currency_name := "essência"
	if use_gold:
		cost = shop_gold_cost(rarity)
		currency_name = "ouro"
	else:
		cost = craft_cost(rarity)
	if cost <= 0:
		if not silent:
			loot_message.emit("Só é possível comprar itens Mágicos ou melhores.")
		return null
	if inventory_is_full():
		if not silent:
			loot_message.emit("Inventário cheio (%d)." % INVENTORY_LIMIT)
		return null
	if use_gold:
		if gold < cost:
			if not silent:
				loot_message.emit("Ouro insuficiente (%d/%d)." % [gold, cost])
			return null
		gold -= cost
		player_stats_changed.emit()
	else:
		if essence < cost:
			if not silent:
				loot_message.emit("Essência insuficiente (%d/%d)." % [essence, cost])
			return null
		essence -= cost
		essence_changed.emit()
	var item := LootGenerator.create(item_rng, player_level, slot, rarity, item_sets)
	inventory.append(item)
	inventory_changed.emit()
	if not silent:
		loot_message.emit("Comprado: %s (-%d %s)." % [item.summary(), cost, currency_name])
	return item

## Gasta essência para rerolar os afixos mantendo raridade e poder base.
## `preferred_stat` (damage/health/defense) garante o primeiro afixo no stat pedido.
func enchant_item(item: Variant, preferred_stat: String = "") -> bool:
	var data := _as_item(item)
	if data == null or not inventory.has(data):
		loot_message.emit("Só itens do inventário podem ser encantados.")
		return false
	if data.rarity <= ItemData.Rarity.NORMAL:
		loot_message.emit("Itens normais não têm afixos para encantar.")
		return false
	var cost := enchant_cost(data)
	if essence < cost:
		loot_message.emit("Essência insuficiente (%d/%d)." % [essence, cost])
		return false
	essence -= cost
	LootGenerator.reroll_affixes(item_rng, data)
	if ItemData.AFFIX_LABELS.has(preferred_stat) and not data.affixes.is_empty():
		data.affixes[0] = LootGenerator.roll_affix_for(item_rng, data.item_level, data.rarity, preferred_stat)
	inventory_changed.emit()
	essence_changed.emit()
	loot_message.emit("Encantado: %s (%s)." % [data.display_name(), data.affix_text()])
	return true

## Define o evento do andar (id inválido limpa); recálculo passa por derived().
func set_floor_event(event_id: String) -> void:
	var normalized := event_id if EVENTS.has(event_id) else ""
	if normalized == floor_event:
		return
	floor_event = normalized
	derived_changed.emit()
	player_stats_changed.emit()

func floor_event_label() -> String:
	return str(EVENTS.get(floor_event, {}).get("label", ""))

## Bônus do evento do andar (percentuais em fração: 0.15 = +15%).
func floor_event_bonuses() -> Dictionary:
	var data: Dictionary = EVENTS.get(floor_event, {})
	return {
		"damage_pct": float(data.get("damage_pct", 0.0)),
		"speed_pct": float(data.get("speed_pct", 0.0)),
		"health": int(data.get("health", 0)),
		"defense": int(data.get("defense", 0)),
	}

func current_date_key() -> String:
	return date_override if not date_override.is_empty() else Time.get_date_string_from_system()

## Seed determinística do dia (desafio diário), derivada da data.
func daily_seed_value() -> int:
	var key := current_date_key()
	var hash := 0
	for i in range(key.length()):
		hash = (hash * 31 + key.unicode_at(i)) & 0x7fffffff
	return (hash % 1000000 + 1000000) % 1000000

## Reinicia as tarefas quando o dia muda (mantém progresso do mesmo dia).
func ensure_daily_tasks() -> void:
	var today := current_date_key()
	if daily_date == today and not daily_progress.is_empty():
		return
	daily_date = today
	daily_progress.clear()
	for task in DAILY_TASKS:
		daily_progress[str(task["id"])] = {"progress": 0, "claimed": false}
	daily_changed.emit()

func daily_task_state(task_id: String) -> Dictionary:
	ensure_daily_tasks()
	return daily_progress.get(task_id, {"progress": 0, "claimed": false})

## Registra progresso; ao completar, concede a essência uma única vez.
func register_daily(task_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	ensure_daily_tasks()
	var task := {}
	for entry in DAILY_TASKS:
		if str(entry["id"]) == task_id:
			task = entry
			break
	if task.is_empty():
		return
	var state: Dictionary = daily_progress.get(task_id, {"progress": 0, "claimed": false})
	if bool(state["claimed"]):
		return
	state["progress"] = mini(int(state["progress"]) + amount, int(task["target"]))
	daily_progress[task_id] = state
	if int(state["progress"]) >= int(task["target"]):
		state["claimed"] = true
		daily_progress[task_id] = state
		essence += int(task["reward"])
		essence_changed.emit()
		loot_message.emit("Tarefa diária concluída: %s (+%d essência)." % [str(task["label"]), int(task["reward"])])
	daily_changed.emit()

## Linhas prontas para o menu de pausa.
func daily_task_lines() -> Array[String]:
	ensure_daily_tasks()
	var lines: Array[String] = []
	for task in DAILY_TASKS:
		var state := daily_task_state(str(task["id"]))
		var mark := "✔" if bool(state["claimed"]) else "•"
		lines.append("%s %s  %d/%d  (+%d essência)" % [
			mark, str(task["label"]), int(state["progress"]), int(task["target"]), int(task["reward"]),
		])
	return lines

## --- Tarefas semanais (Marco 0.53) ---

func current_week_key() -> String:
	if week_override > 0:
		return "W%d" % week_override
	return "W%d" % int(Time.get_unix_time_from_system() / 604800.0)

## Reinicia as tarefas quando a semana muda.
func ensure_weekly_tasks() -> void:
	var week := current_week_key()
	if weekly_key == week and not weekly_progress.is_empty():
		return
	weekly_key = week
	weekly_progress.clear()
	for task in WEEKLY_TASKS:
		weekly_progress[str(task["id"])] = {"progress": 0, "claimed": false}
	daily_changed.emit()

func weekly_task_state(task_id: String) -> Dictionary:
	ensure_weekly_tasks()
	return weekly_progress.get(task_id, {"progress": 0, "claimed": false})

## Registra progresso semanal; ao completar, paga a essência uma única vez.
func register_weekly(task_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	ensure_weekly_tasks()
	var task := {}
	for entry in WEEKLY_TASKS:
		if str(entry["id"]) == task_id:
			task = entry
			break
	if task.is_empty():
		return
	var state: Dictionary = weekly_progress.get(task_id, {"progress": 0, "claimed": false})
	if bool(state["claimed"]):
		return
	state["progress"] = mini(int(state["progress"]) + amount, int(task["target"]))
	weekly_progress[task_id] = state
	if int(state["progress"]) >= int(task["target"]):
		state["claimed"] = true
		weekly_progress[task_id] = state
		essence += int(task["reward"])
		essence_changed.emit()
		loot_message.emit("Tarefa semanal concluída: %s (+%d essência)." % [str(task["label"]), int(task["reward"])])
	daily_changed.emit()

## Linhas prontas para o menu de pausa.
func weekly_task_lines() -> Array[String]:
	ensure_weekly_tasks()
	var lines: Array[String] = []
	for task in WEEKLY_TASKS:
		var state := weekly_task_state(str(task["id"]))
		var mark := "✔" if bool(state["claimed"]) else "•"
		lines.append("%s %s  %d/%d  (+%d essência)" % [
			mark, str(task["label"]), int(state["progress"]), int(task["target"]), int(task["reward"]),
		])
	return lines

## --- Receitas e materiais (Marco 0.53) ---

func recipe(recipe_id: String) -> Dictionary:
	for entry in RECIPES:
		if str(entry["id"]) == recipe_id:
			return entry as Dictionary
	return {}

## Forja uma receita consumindo essência e fragmentos.
func craft_recipe(recipe_id: String) -> ItemData:
	var data := recipe(recipe_id)
	if data.is_empty():
		return null
	if inventory_is_full():
		loot_message.emit("Inventário cheio (%d)." % INVENTORY_LIMIT)
		return null
	var essence_cost := int(data["essence"])
	var fragment_cost := int(data["fragments"])
	if essence < essence_cost or fragments < fragment_cost:
		loot_message.emit("Faltam materiais (%d/%d essência, %d/%d fragmentos)." % [essence, essence_cost, fragments, fragment_cost])
		return null
	var slot := str(data["slot"])
	if not ItemData.SLOTS.has(slot):
		return null
	essence -= essence_cost
	fragments -= fragment_cost
	var item := LootGenerator.create(item_rng, player_level, slot, int(data["rarity"]), item_sets)
	inventory.append(item)
	inventory_changed.emit()
	essence_changed.emit()
	loot_message.emit("Forjado: %s (receita %s)." % [item.summary(), str(data["label"])])
	return item

## Ordena o inventário por slot, raridade (maior primeiro) e poder.
func sort_inventory() -> void:
	if inventory.size() < 2:
		return
	inventory.sort_custom(func(a: ItemData, b: ItemData) -> bool:
		if a.slot != b.slot:
			return ItemData.SLOTS.find(a.slot) < ItemData.SLOTS.find(b.slot)
		if a.rarity != b.rarity:
			return a.rarity > b.rarity
		return a.base_power > b.base_power
	)
	inventory_changed.emit()

## O item passa pelo filtro de coleta automática?
func loot_allowed(item: Variant) -> bool:
	var data := _as_item(item)
	return data != null and data.rarity >= clampi(loot_filter, 0, LOOT_FILTER_LABELS.size() - 1)

func set_name_for(set_id: String) -> String:
	var data := item_sets.get(set_id, null) as ItemSetData
	return data.set_name if data != null else set_id

## set_id -> peças equipadas.
func equipped_set_counts() -> Dictionary:
	var counts := {}
	for slot in equipment:
		var item := equipment[slot] as ItemData
		if item != null and not item.set_id.is_empty():
			counts[item.set_id] = int(counts.get(item.set_id, 0)) + 1
	return counts

## Bônus somados de todos os conjuntos ativos.
func set_bonuses() -> Dictionary:
	var totals := {"damage": 0, "health": 0, "defense": 0}
	var counts := equipped_set_counts()
	for set_id in counts:
		var data := item_sets.get(set_id, null) as ItemSetData
		if data == null:
			continue
		var bonus := data.bonus_for(int(counts[set_id]))
		for stat in totals:
			totals[stat] += int(bonus[stat])
	return totals

func set_progress(set_id: String) -> Dictionary:
	var data := item_sets.get(set_id, null) as ItemSetData
	if data == null:
		return {}
	var count := int(equipped_set_counts().get(set_id, 0))
	return {
		"id": set_id,
		"name": data.set_name,
		"count": count,
		"total": data.piece_total,
		"next": data.next_threshold(count),
		"bonus": data.bonus_for(count),
	}

## Nós da árvore da classe escolhida (ou da classe informada).
func skill_tree_for(class_id: String = "") -> Array:
	var id := class_id if not class_id.is_empty() else selected_character_id
	return SKILL_TREE.get(id, []) as Array

## Níveis que liberam um nó da classe atual: cada um rende 1 ponto (1 ponto por nó).
func skill_point_levels() -> Array[int]:
	var levels: Array[int] = []
	for node in skill_tree_for():
		var level := int(node["level"])
		if not levels.has(level):
			levels.append(level)
	levels.sort()
	return levels

## Próximo nível que rende ponto acima do nível atual (0 = nenhum).
func next_skill_point_level() -> int:
	for level in skill_point_levels():
		if level > player_level:
			return level
	return 0

## Nós da árvore da classe atual ainda não aprendidos.
func remaining_skill_nodes() -> int:
	var unlocked: Array = skill_nodes.get(selected_character_id, [])
	return maxi(skill_tree_for().size() - unlocked.size(), 0)

## Um ponto por nó: sobras de saves antigos (1 a cada 5 níveis) são descartadas.
func _clamp_skill_points() -> void:
	var unlocked: Array = skill_nodes.get(selected_character_id, [])
	var unspendable := skill_tree_for().size() - unlocked.size()
	skill_points = clampi(skill_points, 0, maxi(unspendable, 0))

func skill_node(node_id: String) -> Dictionary:
	for class_id in SKILL_TREE:
		for node in SKILL_TREE[class_id]:
			if str(node["id"]) == node_id:
				return node as Dictionary
	return {}

func skill_node_unlocked(node_id: String) -> bool:
	var unlocked: Array = skill_nodes.get(selected_character_id, [])
	return unlocked.has(node_id)

## Gasta 1 ponto para aprender um nó do nível exigido.
func unlock_skill_node(node_id: String) -> bool:
	var node := skill_node(node_id)
	if node.is_empty() or skill_points <= 0 or skill_node_unlocked(node_id):
		return false
	if player_level < int(node["level"]):
		loot_message.emit("Nó disponível no nível %d." % int(node["level"]))
		return false
	var unlocked: Array = skill_nodes.get(selected_character_id, [])
	unlocked.append(node_id)
	skill_nodes[selected_character_id] = unlocked
	skill_points -= 1
	skills_changed.emit()
	derived_changed.emit()
	player_stats_changed.emit()
	loot_message.emit("Habilidade aprendida: %s." % str(node["label"]))
	return true

## Bônus somados dos nós aprendidos da classe atual.
func skill_bonuses() -> Dictionary:
	var totals := {"damage": 0, "health": 0, "defense": 0, "speed_pct": 0.0}
	for node in skill_tree_for():
		if not skill_node_unlocked(str(node["id"])):
			continue
		var bonus: Dictionary = node.get("bonus", {})
		totals["damage"] = int(totals["damage"]) + int(bonus.get("damage", 0))
		totals["health"] = int(totals["health"]) + int(bonus.get("health", 0))
		totals["defense"] = int(totals["defense"]) + int(bonus.get("defense", 0))
		totals["speed_pct"] = float(totals["speed_pct"]) + float(bonus.get("speed_pct", 0.0))
	return totals

func add_gold(amount: int) -> void:
	var granted := maxi(amount, 0)
	gold += granted
	if granted > 0:
		gold_gained.emit(granted)
	player_stats_changed.emit()

func add_key(amount: int = 1) -> void:
	keys += maxi(amount, 0)
	player_stats_changed.emit()
	loot_message.emit("Chave encontrada (%d)." % keys)

## Chama o buff de altar; retorna false se o id não existe.
func apply_buff(buff_id: String, duration: float) -> bool:
	if not BUFFS.has(buff_id) or duration <= 0.0:
		return false
	active_buffs[buff_id] = {"time_left": duration}
	buffs_changed.emit()
	derived_changed.emit()
	player_stats_changed.emit()
	return true

func clear_buffs() -> void:
	if active_buffs.is_empty():
		return
	active_buffs.clear()
	buffs_changed.emit()
	derived_changed.emit()
	player_stats_changed.emit()

## Avança os timers dos buffs e remove os expirados.
func tick_buffs(delta: float) -> void:
	if active_buffs.is_empty():
		return
	var expired: Array[String] = []
	for buff_id in active_buffs.keys():
		var entry: Dictionary = active_buffs[buff_id]
		entry["time_left"] = float(entry.get("time_left", 0.0)) - delta
		if float(entry["time_left"]) <= 0.0:
			expired.append(str(buff_id))
	if expired.is_empty():
		buffs_changed.emit()
		return
	for buff_id in expired:
		active_buffs.erase(buff_id)
		loot_message.emit("O efeito do altar (%s) terminou." % str(BUFFS.get(buff_id, {}).get("label", buff_id)))
	buffs_changed.emit()
	derived_changed.emit()
	player_stats_changed.emit()

func buff_bonuses() -> Dictionary:
	var damage := 0.0
	var defense := 0
	var speed := 0.0
	for buff_id in active_buffs.keys():
		if not BUFFS.has(buff_id):
			continue
		var data: Dictionary = BUFFS[buff_id]
		damage += float(data.get("damage_bonus", 0.0))
		defense += int(data.get("defense_bonus", 0))
		speed += float(data.get("speed_bonus", 0.0))
	return {"damage": damage, "defense": defense, "speed": speed}

## Gasta um ponto acumulado em um atributo (força, agilidade, defesa ou vitalidade).
func spend_point(attribute: String) -> bool:
	if attribute_points <= 0 or not attributes.has(attribute):
		return false
	attribute_points -= 1
	attributes[attribute] = int(attributes[attribute]) + 1
	player_stats_changed.emit()
	derived_changed.emit()
	return true

## Valores finais do personagem: classe + atributos + equipamento.
func derived() -> Dictionary:
	var strength := int(attributes.get("strength", 5))
	var agility := int(attributes.get("agility", 5))
	var defense := int(attributes.get("defense", 5))
	var vitality := int(attributes.get("vitality", 5))
	var bonus_health := 0
	var bonus_damage := 0
	var bonus_defense := 0
	for slot in equipment:
		var item := equipment[slot] as ItemData
		if item == null:
			continue
		var bonuses := item.bonuses()
		bonus_damage += int(bonuses["damage"])
		bonus_health += int(bonuses["health"])
		bonus_defense += int(bonuses["defense"])
	var set_bonus := set_bonuses()
	bonus_damage += int(set_bonus["damage"])
	bonus_health += int(set_bonus["health"])
	bonus_defense += int(set_bonus["defense"])
	var event := floor_event_bonuses()
	bonus_health += int(event["health"])
	bonus_defense += int(event["defense"])
	for track in EXCELLENCE_TRACKS:
		var invested := int(excellence.get(track, 0))
		var per_point := int(EXCELLENCE_TRACKS[track]["per_point"])
		match track:
			"damage":
				bonus_damage += invested * per_point
			"health":
				bonus_health += invested * per_point
			"defense":
				bonus_defense += invested * per_point
	var skills := skill_bonuses()
	bonus_damage += int(skills["damage"])
	bonus_health += int(skills["health"])
	bonus_defense += int(skills["defense"])
	var buffs := buff_bonuses()
	var base_damage := class_base_damage + strength * 2 + bonus_damage
	return {
		"max_health": class_base_health + vitality * 5 + bonus_health,
		"damage": maxi(roundi(base_damage * (1.0 + float(buffs["damage"])) * (1.0 + float(event["damage_pct"]))), 1),
		"defense": defense + bonus_defense + int(buffs["defense"]),
		"move_speed": (class_base_speed + agility * 1.5) * (1.0 + float(skills["speed_pct"])) * (1.0 + float(buffs["speed"])) * (1.0 + float(event["speed_pct"])),
	}

## Equipa um item do inventário; o item anterior do slot volta para o inventário.
func equip(item: Variant) -> bool:
	var data := _as_item(item)
	if data == null or not EQUIP_SLOTS.has(data.slot):
		return false
	var index := inventory.find(data)
	if index < 0:
		return false
	inventory.remove_at(index)
	var previous := equipment.get(data.slot, null) as ItemData
	if previous != null:
		inventory.append(previous)
	equipment[data.slot] = data
	inventory_changed.emit()
	equipment_changed.emit()
	derived_changed.emit()
	loot_message.emit("Equipado: %s" % data.summary())
	return true

func unequip(slot: String) -> bool:
	var item := equipment.get(slot, null) as ItemData
	if item == null:
		return false
	if inventory_is_full():
		loot_message.emit("Inventário cheio: impossível desequipar.")
		return false
	equipment.erase(slot)
	inventory.append(item)
	inventory_changed.emit()
	equipment_changed.emit()
	derived_changed.emit()
	return true

func reset_from_save(data: Dictionary) -> void:
	player_level = clampi(int(data.get("level", 1)), 1, 60)
	player_xp = maxi(int(data.get("xp", 0)), 0)
	attribute_points = maxi(int(data.get("attribute_points", 0)), 0)
	gold = maxi(int(data.get("gold", 0)), 0)
	keys = maxi(int(data.get("keys", 0)), 0)
	essence = maxi(int(data.get("essence", 0)), 0)
	excellence_level = clampi(int(data.get("excellence_level", 0)), 0, EXCELLENCE_MAX)
	excellence_points = maxi(int(data.get("excellence_points", 0)), 0)
	excellence.clear()
	var saved_excellence: Dictionary = data.get("excellence", {})
	for track in EXCELLENCE_TRACKS:
		excellence[track] = maxi(int(saved_excellence.get(track, 0)), 0)
	difficulty = clampi(int(data.get("difficulty", 0)), 0, DIFFICULTY_LABELS.size() - 1)
	skill_points = maxi(int(data.get("skill_points", 0)), 0)
	skill_nodes.clear()
	var saved_skill_nodes: Dictionary = data.get("skill_nodes", {})
	for class_id in saved_skill_nodes:
		var unlocked: Array[String] = []
		for entry in saved_skill_nodes[class_id]:
			unlocked.append(str(entry))
		skill_nodes[str(class_id)] = unlocked
	loot_filter = clampi(int(data.get("loot_filter", 0)), 0, LOOT_FILTER_LABELS.size() - 1)
	var saved_event := str(data.get("floor_event", ""))
	floor_event = saved_event if EVENTS.has(saved_event) else ""
	daily_date = str(data.get("daily_date", ""))
	weekly_key = str(data.get("weekly_key", ""))
	weekly_progress.clear()
	var saved_weekly: Dictionary = data.get("weekly_progress", {})
	for task_id in saved_weekly:
		var raw_weekly: Variant = saved_weekly[task_id]
		if raw_weekly is Dictionary:
			weekly_progress[str(task_id)] = {
				"progress": maxi(int((raw_weekly as Dictionary).get("progress", 0)), 0),
				"claimed": bool((raw_weekly as Dictionary).get("claimed", false)),
			}
	fragments = maxi(int(data.get("fragments", 0)), 0)
	daily_progress.clear()
	var saved_daily: Dictionary = data.get("daily_progress", {})
	for task_id in saved_daily:
		var raw: Variant = saved_daily[task_id]
		if raw is Dictionary:
			daily_progress[str(task_id)] = {
				"progress": maxi(int((raw as Dictionary).get("progress", 0)), 0),
				"claimed": bool((raw as Dictionary).get("claimed", false)),
			}
	ensure_daily_tasks()
	active_buffs.clear()
	selected_character_id = str(data.get("selected_character_id", "kael"))
	_clamp_skill_points()
	dungeon_seed = maxi(int(data.get("dungeon_seed", 0)), 0)
	daily_challenge = bool(data.get("daily_challenge", daily_challenge))
	floor_number = maxi(int(data.get("floor_number", 1)), 1)
	floor_deaths = maxi(int(data.get("floor_deaths", 0)), 0)
	sfx_volume = clampf(float(data.get("sfx_volume", sfx_volume)), 0.0, 1.0)
	music_volume = clampf(float(data.get("music_volume", music_volume)), 0.0, 1.0)
	reduce_motion = bool(data.get("reduce_motion", reduce_motion))
	large_font = bool(data.get("large_font", large_font))
	var saved_bestiary: Dictionary = data.get("bestiary", {})
	if not saved_bestiary.is_empty():
		bestiary = saved_bestiary.duplicate(true)
	var saved_bindings: Dictionary = data.get("keybindings", {})
	if not saved_bindings.is_empty():
		keybindings.clear()
		for action in saved_bindings:
			keybindings[str(action)] = int(saved_bindings[action])
	keybindings_changed.emit()
	class_base_health = int(data.get("class_base_health", class_base_health))
	class_base_damage = int(data.get("class_base_damage", class_base_damage))
	class_base_speed = float(data.get("class_base_speed", class_base_speed))
	var saved_attributes: Dictionary = data.get("attributes", {})
	for key in attributes.keys():
		attributes[key] = int(saved_attributes.get(key, attributes[key]))
	inventory.clear()
	for item in data.get("inventory", []):
		var converted := _as_item(item)
		if converted != null:
			inventory.append(converted)
	equipment.clear()
	var saved_equipment: Dictionary = data.get("equipment", {})
	for slot in EQUIP_SLOTS:
		var converted := _as_item(saved_equipment.get(slot, null))
		if converted != null:
			converted.slot = slot
			equipment[slot] = converted
	player_stats_changed.emit()
	inventory_changed.emit()
	equipment_changed.emit()
	essence_changed.emit()
	excellence_changed.emit()
	difficulty_changed.emit()
	derived_changed.emit()

func _items_to_dicts(items: Array[ItemData]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in items:
		if item != null:
			result.append(item.to_dict())
	return result

func _equipment_to_dicts() -> Dictionary:
	var result := {}
	for slot in EQUIP_SLOTS:
		var item := equipment.get(slot, null) as ItemData
		if item != null:
			result[slot] = item.to_dict()
	return result

func to_save_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"level": player_level,
		"xp": player_xp,
		"attribute_points": attribute_points,
		"attributes": attributes.duplicate(true),
		"gold": gold,
		"keys": keys,
		"essence": essence,
		"excellence_level": excellence_level,
		"excellence_points": excellence_points,
		"excellence": excellence.duplicate(true),
		"difficulty": difficulty,
		"skill_points": skill_points,
		"skill_nodes": skill_nodes.duplicate(true),
		"loot_filter": loot_filter,
		"floor_event": floor_event,
		"daily_date": daily_date,
		"daily_progress": daily_progress.duplicate(true),
		"weekly_key": weekly_key,
		"weekly_progress": weekly_progress.duplicate(true),
		"fragments": fragments,
		"selected_character_id": selected_character_id,
		"dungeon_seed": dungeon_seed,
		"daily_challenge": daily_challenge,
		"floor_number": floor_number,
		"floor_deaths": floor_deaths,
		"sfx_volume": sfx_volume,
		"music_volume": music_volume,
		"reduce_motion": reduce_motion,
		"large_font": large_font,
		"bestiary": bestiary.duplicate(true),
		"keybindings": keybindings.duplicate(true),
		"inventory": _items_to_dicts(inventory),
		"equipment": _equipment_to_dicts(),
		"class_base_health": class_base_health,
		"class_base_damage": class_base_damage,
		"class_base_speed": class_base_speed,
	}
