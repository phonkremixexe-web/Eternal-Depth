extends Resource
class_name CharacterClassData

@export var class_id: String = "guardian"
@export var display_name: String = "Kael — O Guardião"
@export_multiline var backstory: String = ""
@export var role: String = "Melee"
@export var base_health: int = 120
@export var base_damage: int = 24
@export var move_speed: float = 185.0
@export_enum("melee", "projectile") var basic_attack_type: String = "melee"
@export var basic_attack_range: float = 78.0
@export var basic_attack_cooldown: float = 0.42
@export var basic_attack_color: Color = Color("#f2d58a")
@export var starting_attributes: Dictionary = {
	"strength": 7,
	"agility": 4,
	"defense": 7,
	"vitality": 7
}
@export var primary_color: Color = Color("#667b9b")
@export var secondary_color: Color = Color("#c8b98e")
@export var starting_skill_ids: PackedStringArray = PackedStringArray(["basic_strike", "shield_bash"])
@export_dir var sprite_folder: String = ""
## Configuração completa do pack (ordem de linhas, fps, escala). Quando presente, tem
## prioridade sobre `sprite_folder`.
@export var sprite_set: CharacterSpriteSet
