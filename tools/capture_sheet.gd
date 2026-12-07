extends Node

## Vitrine da ficha: atributos, equipamento, conjunto ativo, filtros e inventário.
##   godot --path . res://tools/capture_sheet.tscn
## Gera screenshots/sheet.png.
##
## Opções (depois de `--`):
##   --level=N --points=N --learn=N   nível, pontos de habilidade e nós já aprendidos
##   --skills                         rola até a seção HABILIDADES
##   --out=res://screenshots/x.png    caminho da imagem

func _make_item(name: String, slot: String, rarity: int, power: int, affixes: Array, set_id: String = "") -> ItemData:
	var item := ItemData.new()
	item.id = name
	item.item_name = name
	item.slot = slot
	item.rarity = rarity
	item.base_power = power
	item.set_id = set_id
	for affix in affixes:
		item.affixes.append({"stat": str(affix[0]), "value": int(affix[1])})
	return item

func _parse_options() -> Dictionary:
	var options := {"level": 1, "points": 0, "learn": 0, "skills": false, "out": "res://screenshots/sheet.png"}
	for raw in OS.get_cmdline_user_args():
		var arg := str(raw)
		if arg.begins_with("--level="):
			options["level"] = int(arg.trim_prefix("--level="))
		elif arg.begins_with("--points="):
			options["points"] = int(arg.trim_prefix("--points="))
		elif arg.begins_with("--learn="):
			options["learn"] = int(arg.trim_prefix("--learn="))
		elif arg == "--skills":
			options["skills"] = true
		elif arg.begins_with("--out="):
			options["out"] = arg.trim_prefix("--out=")
	return options

## Aprende o próximo nó disponível (para mostrar o estado "Aprendida").
func _learn_next_node() -> void:
	for node in GameState.skill_tree_for():
		var node_id := str(node["id"])
		if GameState.skill_node_unlocked(node_id):
			continue
		if GameState.unlock_skill_node(node_id):
			return

## Busca recursiva por nome dentro de um node.
func _find_by_name(node: Node, target: String) -> Array[Node]:
	var result: Array[Node] = []
	for c in node.get_children():
		if str(c.name) == target:
			result.append(c)
		result.append_array(_find_by_name(c, target))
	return result

## Busca recursiva por Button dentro de um node.
func _find_buttons(node: Node) -> Array[Button]:
	var result: Array[Button] = []
	for c in node.get_children():
		if c is Button:
			result.append(c as Button)
		result.append_array(_find_buttons(c))
	return result

## Resumo objetivo dos degraus e dos botões da seção HABILIDADES.
func _print_skill_rows(sheet: CanvasLayer) -> void:
	var parts: Array[String] = []
	for child in sheet.content.get_children():
		if child is Label:
			var text := (child as Label).text
			if text.begins_with("HABILIDADES") or text.begins_with("DEGRAU"):
				parts.append(text)
		elif child is HBoxContainer and str(child.name).begins_with("Tier"):
			var states: Array[String] = []
			for card in child.get_children():
				var button: Button = null
				for descendant in _find_buttons(card):
					button = descendant
					break
				if button != null:
					states.append("APRENDIDA" if button.text == "Aprendida" else ("ON" if not button.disabled else "OFF"))
			parts.append("opções=%d [%s]" % [child.get_child_count(), ", ".join(states)])
	print("SKILLS_ROWS: ", " | ".join(parts))

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Save isolado: a vitrine não pode ler nem escrever o save do jogador.
	SaveManager.save_path = "user://capture_save.json"
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	var options := _parse_options()
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	# Nível e pontos opcionais (padrão preserva a vitrine antiga).
	GameState.player_level = clampi(int(options["level"]), 1, GameState.MAX_LEVEL)
	GameState.skill_points = maxi(int(options["points"]), 0)
	for i in range(maxi(int(options["learn"]), 0)):
		_learn_next_node()
	GameState.attribute_points = 3
	GameState.add_gold(120)
	GameState.essence = 30
	GameState.add_item(_make_item("Lâmina Esquecida", "weapon", ItemData.Rarity.RARE, 12, [["damage", 4]], "abyss_guard"))
	GameState.add_item(_make_item("Couraça Antiga", "armor", ItemData.Rarity.MAGIC, 8, [["defense", 2], ["health", 12]], "abyss_guard"))
	GameState.add_item(_make_item("Amuleto das Cinzas", "amulet", ItemData.Rarity.LEGENDARY, 9, [["health", 20], ["defense", 2], ["damage", 3]]))
	GameState.add_item(_make_item("Anel do Vigia", "ring", ItemData.Rarity.NORMAL, 5, []))
	GameState.add_item(_make_item("Adaga das Cinzas", "weapon", ItemData.Rarity.MYTHIC, 16, [["damage", 6], ["health", 10], ["defense", 3], ["damage", 2]]))
	GameState.add_item(_make_item("Talismã do Guardião", "amulet", ItemData.Rarity.RARE, 7, [["health", 6]], "abyss_guard"))
	GameState.equip(GameState.inventory[0])
	GameState.equip(GameState.inventory[0])
	var sheet: CanvasLayer = main.get_node("CharacterSheet")
	sheet.open()
	for i in range(6):
		await get_tree().process_frame
	var scroll: ScrollContainer = null
	for desc in _find_by_name(sheet, "SheetScroll"):
		if desc is ScrollContainer:
			scroll = desc as ScrollContainer
			break
	if bool(options["skills"]) and scroll != null:
		var offset := 0.0
		for child in sheet.content.get_children():
			if child is Label and (child as Label).text.begins_with("HABILIDADES"):
				offset = (child as Control).position.y
				break
		scroll.scroll_vertical = maxi(int(offset) - 8, 0)
		for i in range(3):
			await get_tree().process_frame
	_print_skill_rows(sheet)
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if not DirAccess.dir_exists_absolute("res://screenshots"):
		DirAccess.make_dir_absolute("res://screenshots")
	var out_path := str(options["out"])
	var error := image.save_png(out_path)
	print("SHEET_SAVED: ", error, " path=", out_path, " size=", image.get_size(), " aberta=", sheet.visible, " vida=", int(GameState.derived()["max_health"]), " dano=", int(GameState.derived()["damage"]))
	get_tree().paused = false
	get_tree().quit(0 if error == OK else 1)
