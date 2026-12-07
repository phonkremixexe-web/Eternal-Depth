extends Resource
class_name SkillData

@export var skill_id: String = ""
@export var display_name: String = "Habilidade"
@export_multiline var description: String = ""
@export_enum("melee", "projectile", "area", "mobility", "defense") var skill_type: String = "melee"
@export var damage_multiplier: float = 1.0
@export var cooldown: float = 2.0
@export var range: float = 100.0
@export var radius: float = 48.0
@export var unlock_level: int = 1
## Id semântico do ícone em `assets/ui/icons/skills/` (vazio = sem ícone).
@export var icon: String = ""
## Efeito de status aplicado aos alvos (vazio, poison, burn, slow ou stun).
@export var status_id: String = ""
@export var status_duration: float = 3.0
## Intensidade extra somada ao dano por tick do status.
@export var status_power: int = 0
