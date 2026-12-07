extends Node2D
class_name DungeonNpc

## NPC decorativo da sala inicial. Sem colisão e sem combate: usa o mesmo
## `DirectionalSprite` dos personagens e responde a `interact()` com diálogo curto.

const DEFAULT_HEIGHT := 44.0

const DIALOGUE := {
	"Ferreiro": "Tenho armas e armaduras. Traga essência e forjo o que precisar.",
	"Alquimista": "Poções e venenos. Cada frasco tem um preço justo.",
	"Encantador": "Afixos podem ser refeitos. Traga o item e essência suficiente.",
	"Guarda": "A masmorra é perigosa. Mantenha a guarda alta.",
	"Viajante": "Cuidado com as salas escuras. Nem tudo que brilha é tesouro.",
}

var display_name := "Viajante"
var visual: DirectionalSprite
## Gancho de gameplay já usado (one-shot por instância/NPC).
var hook_used := false

## Configuração da loja do Ferreiro (slot/raridade/moeda). Valores padrão
## mantêm a forja por essência (arma rara, 20 essência) esperada pelos testes.
var shop_slot := "weapon"
var shop_rarity := 2
var shop_use_gold := false

## Monta o visual a partir de uma pasta de folhas 8 direções. Devolve `false` e se
## descarta quando o pack não tem as animações mínimas. `config` permite passar a
## ordem de linhas/altura de outro pack (ex.: Hormelz) sem mutar o resource.
func setup(folder: String, npc_name: String = "Viajante",
		config: CharacterSpriteSet = null) -> bool:
	if folder.is_empty():
		queue_free()
		return false
	display_name = npc_name
	visual = DirectionalSprite.new()
	visual.name = "Visual"
	add_child(visual)
	var sprite_config := config
	if sprite_config == null:
		sprite_config = CharacterSpriteSet.new()
		sprite_config.folder = folder
		sprite_config.target_height = DEFAULT_HEIGHT
		sprite_config.nearest_filter = true
	if not visual.apply(sprite_config):
		queue_free()
		return false
	visual.play_state("idle", Vector2.DOWN)
	add_to_group("npcs")
	return true

## NPC de pose única (Xzany): um `Sprite2D` parado, sem caminhada nem direções.
func setup_static(texture_path: String, npc_name: String = "Viajante") -> bool:
	var texture := DirectionalSprite.load_texture(texture_path)
	if texture == null:
		return false
	display_name = npc_name
	var sprite := Sprite2D.new()
	sprite.name = "Visual"
	sprite.texture = texture
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	add_to_group("npcs")
	return true

## Diálogo curto do NPC: mensagem contextual por nome, sem sistema de árvore.
## Ganchos de gameplay leves (sem árvore de diálogo): Ferreiro forja item por
## essência, Guarda revela as salas no minimapa, Viajante dá uma dica.
func interact() -> void:
	# Ferreiro é uma forja: cobra essência e produz um item; só consome o
	# gancho quando a forja realmente acontece, permitindo voltar com essência.
	if display_name == "Ferreiro":
		if hook_used:
			GameState.loot_message.emit("%s: Já conversamos. Boa sorte na masmorra." % display_name)
			return
		var cost: int
		var currency_name: String
		if shop_use_gold:
			cost = GameState.shop_gold_cost(shop_rarity)
			currency_name = "ouro"
		else:
			cost = GameState.craft_cost(shop_rarity)
			currency_name = "essência"
		var poor := false
		if shop_use_gold:
			if GameState.gold < cost:
				poor = true
		else:
			if GameState.essence < cost:
				poor = true
		if poor:
			var noun := _shop_item_noun()
			var verb := "vendo" if shop_use_gold else "forjo"
			GameState.loot_message.emit("Ferreiro: traga %d %s e %s %s." % [cost, currency_name, verb, noun])
			return
		if GameState.inventory_is_full():
			GameState.loot_message.emit("Ferreiro: inventário cheio (%d)." % GameState.INVENTORY_LIMIT)
			return
		var bought := GameState.shop_buy(shop_slot, shop_rarity, shop_use_gold, true)
		if bought == null:
			return
		hook_used = true
		if shop_use_gold:
			GameState.loot_message.emit("Ferreiro: %s comprado (-%d %s)." % [bought.display_name(), cost, currency_name])
		else:
			GameState.loot_message.emit("Ferreiro: %s forjado (-%d %s)." % [bought.display_name(), cost, currency_name])
		return
	if hook_used:
		GameState.loot_message.emit("%s: Já conversamos. Boa sorte na masmorra." % display_name)
		return
	hook_used = true
	_run_hook()
	var msg := str(DIALOGUE.get(display_name, "%s acena em silêncio." % display_name))
	GameState.loot_message.emit("%s: %s" % [display_name, msg])

## Nome do item negociado pelo Ferreiro, conforme o slot configurado.
func _shop_item_noun() -> String:
	match shop_slot:
		"weapon":
			return "uma arma"
		"armor":
			return "uma armadura"
		"amulet":
			return "um amuleto"
		"ring":
			return "um anel"
		_:
			return "um item"

func _run_hook() -> void:
	match display_name:
		"Guarda":
			var world := get_tree().get_first_node_in_group("dungeon_world")
			if world != null and world.has_method("reveal_all_rooms"):
				world.reveal_all_rooms()
				GameState.loot_message.emit("Guarda: salas reveladas no minimapa.")
		"Viajante":
			GameState.loot_message.emit("Viajante: altares custam vida, mas valem o risco.")
		_:
			pass
