extends Resource
class_name CharacterSpriteSet

## Configuração de um conjunto de spritesheets 8 direções (packs SmallScaleInt).
## Cada arquivo de animação é uma grade: uma linha por direção e uma coluna por frame.
## O tamanho do frame é deduzido da altura da folha (altura / 8 direções).

## Nomes na ordem dos setores usados pelo jogo (0 = sul, girando em sentido horário).
const SECTOR_COUNT := 8

## Ordem real das linhas nas folhas dos packs SmallScaleInt:
## leste, sudeste, sul, sudoeste, oeste, noroeste, norte, nordeste.
@export var row_directions: PackedStringArray = PackedStringArray([
	"e", "se", "s", "sw", "w", "nw", "n", "ne",
])

@export_dir var folder: String = ""
@export var frame_size: Vector2i = Vector2i.ZERO

@export var idle_candidates: PackedStringArray = PackedStringArray(["Idle.png"])
@export var walk_candidates: PackedStringArray = PackedStringArray(["Walk.png", "Run.png"])
@export var attack_candidates: PackedStringArray = PackedStringArray([
	"Attack1.png", "Melee.png", "Attack.png", "Special1.png",
])
@export var die_candidates: PackedStringArray = PackedStringArray([
	"Die.png", "Die_Shadowless.png",
])
@export var hurt_candidates: PackedStringArray = PackedStringArray([
	"TakeDamage.png", "Take damage.png", "Hurt.png",
])
@export var roll_candidates: PackedStringArray = PackedStringArray(["Rolling.png", "Roll.png"])
@export var block_candidates: PackedStringArray = PackedStringArray([
	"ShieldBlockMid.png", "BlockMid.png", "Block.png",
])

@export var idle_fps: float = 8.0
@export var walk_fps: float = 12.0
@export var attack_fps: float = 22.0
@export var roll_fps: float = 18.0
@export var block_fps: float = 8.0
@export var fps: float = 10.0
## Altura final do personagem em pixels do jogo (não do frame). 0 mantém a escala crua.
@export var target_height: float = 46.0
@export var pixel_scale: float = 1.0
@export var offset: Vector2 = Vector2.ZERO
## Filtro nearest preserva a nitidez dos packs de pixel art (frames pequenos).
@export var nearest_filter: bool = false

func candidates_for(state_name: String) -> PackedStringArray:
	match state_name:
		"idle":
			return idle_candidates
		"walk":
			return walk_candidates
		"attack":
			return attack_candidates
		"die":
			return die_candidates
		"hurt":
			return hurt_candidates
		"roll":
			return roll_candidates
		"block":
			return block_candidates
	return PackedStringArray()

func fps_for(state_name: String) -> float:
	match state_name:
		"idle":
			return idle_fps
		"walk":
			return walk_fps
		"attack":
			return attack_fps
		"roll":
			return roll_fps
		"block":
			return block_fps
	return fps

func row_count() -> int:
	return maxi(mini(row_directions.size(), 8), 1)

static func sector_names() -> PackedStringArray:
	return PackedStringArray(["s", "sw", "w", "nw", "n", "ne", "e", "se"])

static func sector_name(index: int) -> String:
	return sector_names()[posmod(index, SECTOR_COUNT)]

static func prefix_for(state_name: String) -> String:
	match state_name:
		"walk":
			return "run"
	return state_name
