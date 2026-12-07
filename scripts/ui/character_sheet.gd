extends CanvasLayer

## Ficha do personagem (Tab): distribui pontos, equipa e desequipa itens.
## Pausa o jogo enquanto está aberta.

const ATTRIBUTE_LABELS := {
	"strength": "Força",
	"agility": "Agilidade",
	"defense": "Defesa",
	"vitality": "Vitalidade",
}
const SLOT_LABELS := {
	"weapon": "Arma",
	"armor": "Armadura",
	"amulet": "Amuleto",
	"ring": "Anel",
}

const THEME_PATH := "res://resources/themes/hud_theme.tres"
@onready var content: VBoxContainer = $Center/Panel/Margin/Scroll/Content
## Filtro de slot do inventário ("" = todos).
var slot_filter := ""
## Item aguardando confirmação de descarte (segundo clique descarta).
var discard_armed: ItemData = null
## Item aguardando confirmação de desmontagem.
var salvage_armed: ItemData = null
## Seleções da forja, preservadas entre refreshes.
var craft_slot_index := 0
var craft_rarity_index := 1
var craft_currency_index := 0
var enchant_stat_index := 0
## Raridades forjáveis (Mágico → Mítico) e stats de encantamento dirigido ("" = aleatório).
const CRAFT_RARITIES: Array[int] = [1, 2, 3, 4]
const ENCHANT_STATS: Array[String] = ["", "damage", "health", "defense"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	UiSkin.apply_panel($Center/Panel)
	if GameState.large_font:
		$Center/Panel.scale = Vector2(1.25, 1.25)
	GameState.player_stats_changed.connect(refresh)
	GameState.inventory_changed.connect(refresh)
	GameState.equipment_changed.connect(refresh)
	GameState.essence_changed.connect(refresh)
	GameState.excellence_changed.connect(refresh)
	GameState.skills_changed.connect(refresh)
	GameState.difficulty_changed.connect(refresh)
	refresh()
	close()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("character_sheet"):
		toggle()
		get_viewport().set_input_as_handled()

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func open() -> void:
	refresh()
	visible = true
	get_tree().paused = true
	GameState.play_cue("ui_click")

func close() -> void:
	visible = false
	discard_armed = null
	salvage_armed = null
	get_tree().paused = false

func _exit_tree() -> void:
	get_tree().paused = false

func refresh() -> void:
	if content == null:
		return
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	_add_label("FICHA DO PERSONAGEM", 18, Color("#e8d9b0"))
	var values := GameState.derived()
	_add_character_stats(values)
	_add_label("Pontos disponíveis: %d" % GameState.attribute_points, 14)
	# Atributos em duas colunas para caber conjunto + inventário sem rolar.
	var attribute_grid := GridContainer.new()
	attribute_grid.columns = 2
	attribute_grid.add_theme_constant_override("h_separation", 10)
	attribute_grid.add_theme_constant_override("v_separation", 2)
	for key in ATTRIBUTE_LABELS:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = "%s   %d" % [ATTRIBUTE_LABELS[key], int(GameState.attributes.get(key, 0))]
		label.custom_minimum_size = Vector2(170, 0)
		row.add_child(label)
		var button := Button.new()
		button.text = "+"
		button.custom_minimum_size = Vector2(36, 0)
		button.disabled = GameState.attribute_points <= 0
		var attribute: String = key
		button.pressed.connect(func() -> void: GameState.spend_point(attribute))
		row.add_child(button)
		attribute_grid.add_child(row)
	content.add_child(attribute_grid)
	if GameState.player_level >= GameState.MAX_LEVEL:
		_add_excellence_section()
	_add_skill_section()
	_add_label("EQUIPAMENTO", 15, Color("#e8d9b0"))
	for slot in GameState.equip_slots():
		var row := HBoxContainer.new()
		var item := GameState.equipment.get(slot, null) as ItemData
		var label := Label.new()
		if item == null:
			label.text = "%s: —" % SLOT_LABELS.get(slot, slot)
		else:
			label.text = "%s: %s" % [SLOT_LABELS.get(slot, slot), item.summary()]
			label.add_theme_color_override("font_color", item.rarity_color())
		label.custom_minimum_size = Vector2(360, 0)
		label.add_theme_font_size_override("font_size", 12)
		row.add_child(label)
		var button := Button.new()
		button.text = "Desequipar"
		button.disabled = item == null
		button.custom_minimum_size = Vector2(110, 0)
		var slot_name: String = slot
		button.pressed.connect(func() -> void: GameState.unequip(slot_name))
		row.add_child(button)
		content.add_child(row)
	_add_set_section()
	_add_forge_section()
	var inventory_header := HBoxContainer.new()
	var inventory_title := _add_label("INVENTÁRIO (%d/%d)" % [GameState.inventory.size(), GameState.INVENTORY_LIMIT], 15, Color("#e8d9b0"))
	inventory_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.remove_child(inventory_title)
	inventory_header.add_child(inventory_title)
	var sort_button := Button.new()
	sort_button.text = "Ordenar"
	sort_button.tooltip_text = "Agrupa por slot, raridade e poder"
	sort_button.custom_minimum_size = Vector2(92, 24)
	sort_button.add_theme_font_size_override("font_size", 11)
	sort_button.pressed.connect(func() -> void: GameState.sort_inventory())
	inventory_header.add_child(sort_button)
	content.add_child(inventory_header)
	_add_filter_row()
	var visible_items: Array[ItemData] = []
	for entry in GameState.inventory:
		var item := entry as ItemData
		if item == null:
			continue
		if slot_filter != "" and item.slot != slot_filter:
			continue
		visible_items.append(item)
	if visible_items.is_empty():
		_add_label("Nenhum item." if slot_filter == "" else "Nenhum item deste slot.", 13)
	var shown := 0
	for item in visible_items:
		if shown >= 6:
			_add_label("... e mais %d." % (visible_items.size() - shown), 12)
			break
		shown += 1
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var item_texture := IconLibrary.item_icon(item)
		if item_texture != null:
			var icon := TextureRect.new()
			icon.texture = item_texture
			icon.custom_minimum_size = Vector2(24, 24)
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(icon)
		var button := Button.new()
		var set_suffix := ""
		if not item.set_id.is_empty():
			set_suffix = "  • %s" % GameState.set_name_for(item.set_id)
		button.text = item.summary() + set_suffix
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 12)
		button.add_theme_color_override("font_color", item.rarity_color())
		button.pressed.connect(func() -> void:
			GameState.play_cue("equip")
			GameState.equip(item)
		)
		row.add_child(button)
		var compare := Label.new()
		compare.text = _comparison_text(GameState.compare_with_equipped(item), item)
		compare.add_theme_font_size_override("font_size", 11)
		compare.add_theme_color_override("font_color", Color("#9ecbff"))
		compare.custom_minimum_size = Vector2(110, 0)
		row.add_child(compare)
		var enchant := Button.new()
		enchant.text = "✦"
		enchant.tooltip_text = "Encantar por %d essência (rerola afixos)" % GameState.enchant_cost(item)
		enchant.custom_minimum_size = Vector2(30, 24)
		enchant.add_theme_font_size_override("font_size", 11)
		enchant.disabled = GameState.enchant_cost(item) <= 0 or GameState.essence < GameState.enchant_cost(item)
		enchant.pressed.connect(func() -> void: GameState.enchant_item(item, _preferred_enchant_stat()))
		row.add_child(enchant)
		var salvage := Button.new()
		salvage.text = "?" if salvage_armed == item else "♻"
		salvage.tooltip_text = "Desmontar em %d essência (clique duas vezes)" % GameState.salvage_value(item)
		salvage.custom_minimum_size = Vector2(30, 24)
		salvage.add_theme_font_size_override("font_size", 11)
		salvage.pressed.connect(_on_salvage_pressed.bind(item))
		row.add_child(salvage)
		var discard := Button.new()
		discard.text = "?" if discard_armed == item else "X"
		discard.tooltip_text = "Descartar (clique duas vezes)"
		discard.custom_minimum_size = Vector2(30, 24)
		discard.add_theme_font_size_override("font_size", 11)
		discard.pressed.connect(_on_discard_pressed.bind(item))
		row.add_child(discard)
		content.add_child(row)
	_add_label("Tab fecha | ✦ encanta | ♻ desmonta | X descarta (2 cliques)", 12, Color("#8fa2ba"))
	UiSkin.apply_buttons(content)

## Excelência (pós-60): pontos em dano/vida/defesa e escolha de dificuldade.
func _add_excellence_section() -> void:
	_add_label("EXCELÊNCIA %d   Pontos: %d" % [GameState.excellence_level, GameState.excellence_points], 14, Color("#e8d9b0"))
	for track in GameState.EXCELLENCE_TRACKS:
		var info: Dictionary = GameState.EXCELLENCE_TRACKS[track]
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = "%s +%d" % [str(info["label"]), int(GameState.excellence.get(track, 0)) * int(info["per_point"])]
		label.custom_minimum_size = Vector2(200, 0)
		label.add_theme_font_size_override("font_size", 12)
		row.add_child(label)
		var button := Button.new()
		button.text = "+"
		button.custom_minimum_size = Vector2(36, 0)
		button.disabled = GameState.excellence_points <= 0
		var track_key := str(track)
		button.pressed.connect(func() -> void: GameState.spend_excellence(track_key))
		row.add_child(button)
		content.add_child(row)
	var difficulty_row := HBoxContainer.new()
	difficulty_row.add_theme_constant_override("separation", 4)
	for i in range(GameState.DIFFICULTY_LABELS.size()):
		var button := Button.new()
		button.text = GameState.DIFFICULTY_LABELS[i]
		button.custom_minimum_size = Vector2(120, 24)
		button.add_theme_font_size_override("font_size", 11)
		button.disabled = i == GameState.difficulty
		var index := i
		button.pressed.connect(func() -> void: GameState.set_difficulty(index))
		difficulty_row.add_child(button)
	content.add_child(difficulty_row)
	_add_label("Dificuldade vale para o próximo andar.", 11, Color("#8fa2ba"))

## Árvore de habilidades: um ponto por nó, rendido no nível do próprio nó.
func _add_skill_section() -> void:
	var nodes := GameState.skill_tree_for()
	if nodes.is_empty():
		return
	_add_label("HABILIDADES   Pontos: %d" % GameState.skill_points, 15, Color("#e8d9b0"))
	_add_label("Dois nós por degrau: escolha 1 de 2 ao gastar o ponto.", 11, Color("#8fa2ba"))
	# Deixa claro que o ponto nasce no nível do nó: quando vem o próximo e quanto falta.
	var next_level := GameState.next_skill_point_level()
	if next_level > 0:
		_add_label("Próximo ponto no nível %d (faltam %d níveis) — 1 ponto compra 1 nó." % [next_level, next_level - GameState.player_level], 11, Color("#9ecbff"))
	else:
		_add_label("Sem novos pontos: a árvore fecha no nível %d." % int(GameState.skill_point_levels().back()), 11, Color("#9ecbff"))
	_add_label("Nós restantes: %d de %d." % [GameState.remaining_skill_nodes(), nodes.size()], 11, Color("#8fa2ba"))
	# Agrupa por degrau: as duas opções ficam lado a lado, com botão próprio.
	var tiers: Array[int] = []
	for node in nodes:
		var tier_level := int(node["level"])
		if not tiers.has(tier_level):
			tiers.append(tier_level)
	tiers.sort()
	for tier_level in tiers:
		var options: Array = []
		for node in nodes:
			if int(node["level"]) == tier_level:
				options.append(node)
		_add_label("DEGRAU NÍVEL %d — escolha 1 de %d" % [tier_level, options.size()], 13, Color("#e8d9b0"))
		var tier_row := HBoxContainer.new()
		tier_row.name = "Tier%d" % tier_level
		tier_row.add_theme_constant_override("separation", 8)
		for node in options:
			tier_row.add_child(_make_skill_option(node))
		content.add_child(tier_row)

## Um cartão de habilidade: ícone, nome, descrição e o botão de compra.
func _make_skill_option(node: Dictionary) -> PanelContainer:
	var node_id := str(node["id"])
	var unlocked := GameState.skill_node_unlocked(node_id)
	var level := int(node["level"])
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(286, 0)
	card.add_theme_stylebox_override("panel", UiSkin.panel_style("panel_dark"))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	card.add_child(column)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	var icon_texture := IconLibrary.skill_icon(str(node.get("icon", "")))
	if icon_texture != null:
		var icon := TextureRect.new()
		icon.texture = icon_texture
		icon.custom_minimum_size = Vector2(32, 32)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.modulate = Color.WHITE if unlocked else Color(0.55, 0.55, 0.62)
		header.add_child(icon)
	var title := Label.new()
	title.text = str(node["label"])
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color("#9ecbff") if unlocked else Color("#e8d9b0"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	column.add_child(header)
	var description := RichTextLabel.new()
	description.fit_content = true
	description.scroll_active = false
	description.text = str(node["description"])
	description.add_theme_font_size_override("font_size", 11)
	description.add_theme_color_override("font_color", Color("#cfe3ff"))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size = Vector2(266, 30)
	column.add_child(description)
	var button := Button.new()
	if unlocked:
		button.text = "Aprendida"
	elif GameState.player_level < level:
		button.text = "Requer nível %d" % level
	elif GameState.skill_points <= 0:
		button.text = "Sem pontos"
	else:
		button.text = "Aprender — 1 ponto"
	button.custom_minimum_size = Vector2(0, 26)
	button.add_theme_font_size_override("font_size", 11)
	button.disabled = unlocked or GameState.skill_points <= 0 or GameState.player_level < level
	button.pressed.connect(func() -> void: GameState.unlock_skill_node(node_id))
	column.add_child(button)
	return card

## Forja: criar item por slot/raridade e escolher o afixo buscado no encantamento.
func _add_forge_section() -> void:
	_add_label("FORJA   Essência: %d   Ouro: %d   Fragmentos: %d" % [GameState.essence, GameState.gold, GameState.fragments], 15, Color("#e8d9b0"))
	var craft_row := HBoxContainer.new()
	craft_row.add_theme_constant_override("separation", 6)
	var slot_option := OptionButton.new()
	slot_option.custom_minimum_size = Vector2(130, 26)
	slot_option.add_theme_font_size_override("font_size", 11)
	for slot in ItemData.SLOTS:
		slot_option.add_item(str(ItemData.SLOT_LABELS[slot]))
	slot_option.selected = craft_slot_index
	slot_option.item_selected.connect(func(index: int) -> void:
		craft_slot_index = index
		refresh())
	craft_row.add_child(slot_option)
	var currency_option := OptionButton.new()
	currency_option.custom_minimum_size = Vector2(100, 26)
	currency_option.add_theme_font_size_override("font_size", 11)
	for currency_label in ["Essência", "Ouro"]:
		currency_option.add_item(currency_label)
	currency_option.selected = craft_currency_index
	currency_option.item_selected.connect(func(index: int) -> void:
		craft_currency_index = index
		refresh())
	craft_row.add_child(currency_option)
	var rarity_option := OptionButton.new()
	rarity_option.custom_minimum_size = Vector2(120, 26)
	rarity_option.add_theme_font_size_override("font_size", 11)
	for rarity in CRAFT_RARITIES:
		rarity_option.add_item(ItemData.RARITY_LABELS[rarity])
	rarity_option.selected = craft_rarity_index
	rarity_option.item_selected.connect(func(index: int) -> void:
		craft_rarity_index = index
		refresh())
	craft_row.add_child(rarity_option)
	var rarity_value: int = CRAFT_RARITIES[clampi(craft_rarity_index, 0, CRAFT_RARITIES.size() - 1)]
	var slot_value: String = ItemData.SLOTS[clampi(craft_slot_index, 0, ItemData.SLOTS.size() - 1)]
	var use_gold := craft_currency_index == 1
	var cost := GameState.shop_gold_cost(rarity_value) if use_gold else GameState.craft_cost(rarity_value)
	var craft_button := Button.new()
	if use_gold:
		craft_button.text = "Comprar (%d ouro)" % cost
	else:
		craft_button.text = "Forjar (%d)" % cost
	craft_button.custom_minimum_size = Vector2(140, 26)
	craft_button.add_theme_font_size_override("font_size", 11)
	craft_button.disabled = cost <= 0 or (GameState.gold < cost if use_gold else GameState.essence < cost)
	craft_button.pressed.connect(func() -> void:
		if use_gold:
			GameState.shop_buy(slot_value, rarity_value, true)
		else:
			GameState.craft_item(slot_value, rarity_value))
	craft_row.add_child(craft_button)
	content.add_child(craft_row)
	var recipe_row := HBoxContainer.new()
	recipe_row.add_theme_constant_override("separation", 4)
	for entry in GameState.RECIPES:
		var recipe_id := str(entry["id"])
		var recipe_button := Button.new()
		recipe_button.text = "%s (%d✦/%d⛏)" % [str(entry["label"]), int(entry["essence"]), int(entry["fragments"])]
		recipe_button.tooltip_text = "Receita: %d essência e %d fragmentos" % [int(entry["essence"]), int(entry["fragments"])]
		recipe_button.custom_minimum_size = Vector2(196, 24)
		recipe_button.add_theme_font_size_override("font_size", 10)
		recipe_button.disabled = GameState.essence < int(entry["essence"]) or GameState.fragments < int(entry["fragments"])
		recipe_button.pressed.connect(func() -> void: GameState.craft_recipe(recipe_id))
		recipe_row.add_child(recipe_button)
	content.add_child(recipe_row)
	var enchant_row := HBoxContainer.new()
	enchant_row.add_theme_constant_override("separation", 6)
	var enchant_label := Label.new()
	enchant_label.text = "Encantar buscando:"
	enchant_label.custom_minimum_size = Vector2(170, 0)
	enchant_label.add_theme_font_size_override("font_size", 11)
	enchant_row.add_child(enchant_label)
	var stat_option := OptionButton.new()
	stat_option.custom_minimum_size = Vector2(150, 26)
	stat_option.add_theme_font_size_override("font_size", 11)
	stat_option.add_item("Aleatório")
	for stat in ["damage", "health", "defense"]:
		stat_option.add_item(str(ItemData.AFFIX_LABELS[stat]))
	stat_option.selected = enchant_stat_index
	stat_option.item_selected.connect(func(index: int) -> void:
		enchant_stat_index = index
		refresh())
	enchant_row.add_child(stat_option)
	var filter_label := Label.new()
	filter_label.text = "Coletar:"
	filter_label.custom_minimum_size = Vector2(70, 0)
	filter_label.add_theme_font_size_override("font_size", 11)
	enchant_row.add_child(filter_label)
	var filter_option := OptionButton.new()
	filter_option.custom_minimum_size = Vector2(130, 26)
	filter_option.add_theme_font_size_override("font_size", 11)
	for label in GameState.LOOT_FILTER_LABELS:
		filter_option.add_item(str(label))
	filter_option.selected = GameState.loot_filter
	filter_option.item_selected.connect(func(index: int) -> void: GameState.loot_filter = index)
	enchant_row.add_child(filter_option)
	content.add_child(enchant_row)

func _preferred_enchant_stat() -> String:
	return ENCHANT_STATS[clampi(enchant_stat_index, 0, ENCHANT_STATS.size() - 1)]

## Conjuntos com pelo menos uma peça equipada e o bônus ativo.
func _add_set_section() -> void:
	var counts := GameState.equipped_set_counts()
	if counts.is_empty():
		return
	_add_label("CONJUNTOS", 15, Color("#e8d9b0"))
	for set_id in counts:
		var progress := GameState.set_progress(str(set_id))
		if progress.is_empty():
			continue
		var line := "%s — %d/%d peças" % [progress["name"], int(progress["count"]), int(progress["total"])]
		if int(progress["next"]) > 0:
			line += "  (mais %d)" % int(progress["next"])
		else:
			line += "  (completo)"
		_add_label(line, 12, Color("#d8c6ff"))
		var bonus: Dictionary = progress["bonus"]
		var parts: Array[String] = []
		for stat in ["damage", "health", "defense"]:
			var value := int(bonus.get(stat, 0))
			if value > 0:
				parts.append("+%d %s" % [value, str(ItemData.AFFIX_LABELS[stat])])
		if not parts.is_empty():
			_add_label("   " + ", ".join(parts), 11, Color("#9ecbff"))

func _add_filter_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var options := [["", "Todos"], ["weapon", "Armas"], ["armor", "Armaduras"], ["amulet", "Amuletos"], ["ring", "Anéis"]]
	for option in options:
		var key := str(option[0])
		var button := Button.new()
		button.text = str(option[1])
		button.custom_minimum_size = Vector2(88, 24)
		button.add_theme_font_size_override("font_size", 11)
		button.disabled = slot_filter == key
		button.pressed.connect(_set_filter.bind(key))
		row.add_child(button)
	content.add_child(row)

func _set_filter(slot: String) -> void:
	slot_filter = slot
	refresh()

func _on_discard_pressed(item: ItemData) -> void:
	salvage_armed = null
	if discard_armed == item:
		discard_armed = null
		GameState.discard_item(item)
	else:
		discard_armed = item
		refresh()

func _on_salvage_pressed(item: ItemData) -> void:
	discard_armed = null
	if salvage_armed == item:
		salvage_armed = null
		GameState.salvage_item(item)
	else:
		salvage_armed = item
		refresh()

## "+3 Dano  -2 Defesa" comparado ao item equipado no mesmo slot.
func _comparison_text(deltas: Dictionary, item: ItemData) -> String:
	if item == null or deltas.is_empty():
		return ""
	var equipped := GameState.equipment.get(item.slot, null) as ItemData
	if equipped == null:
		return "slot vazio"
	var parts: Array[String] = []
	for stat in ["damage", "health", "defense"]:
		var value := int(deltas.get(stat, 0))
		if value == 0:
			continue
		parts.append("%s%d %s" % ["+" if value > 0 else "", value, str(ItemData.AFFIX_LABELS[stat])])
	if parts.is_empty():
		return "igual"
	return "  ".join(parts)

func _add_label(text: String, size: int, color: Color = Color.WHITE) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", size)
	label.push_color(color)
	if size >= 14 and text == text.to_upper():
		label.push_bold()
	label.append_text(text)
	if size >= 14 and text == text.to_upper():
		label.pop()
	label.pop()
	content.add_child(label)
	return label

## Mostra cada stat como campo/valor com contraste sem gerar BBCode a partir de dados.
func _add_character_stats(values: Dictionary) -> void:
	var label := RichTextLabel.new()
	label.fit_content = true
	label.scroll_active = false
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 13)
	var stats := [
		["Vida", "max_health"],
		["Dano", "damage"],
		["Defesa", "defense"],
		["Velocidade", "move_speed"],
	]
	for index in range(stats.size()):
		if index > 0:
			label.append_text("    ")
		label.push_color(Color("#9ecbff"))
		label.append_text(str(stats[index][0]) + " ")
		label.pop()
		label.push_color(Color("#f4e5bd"))
		label.push_bold()
		label.append_text(str(int(values[stats[index][1]])))
		label.pop()
		label.pop()
	content.add_child(label)
