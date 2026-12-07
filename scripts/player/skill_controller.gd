extends Node
class_name SkillController

signal skill_used(skill_name: String, cooldown: float)

var cooldowns: Dictionary = {}
var skill_book: Dictionary = {}

func register_skill(skill: SkillData) -> void:
	if skill == null or skill.skill_id.is_empty():
		return
	skill_book[skill.skill_id] = skill
	cooldowns[skill.skill_id] = 0.0

func tick(delta: float) -> void:
	for key in cooldowns.keys():
		cooldowns[key] = maxf(float(cooldowns[key]) - delta, 0.0)

func can_use(skill_id: String) -> bool:
	return skill_book.has(skill_id) and float(cooldowns.get(skill_id, 0.0)) <= 0.0

func use_skill(skill_id: String, owner: Node2D, base_damage: int) -> bool:
	if not can_use(skill_id):
		return false
	var skill: SkillData = skill_book[skill_id]
	cooldowns[skill_id] = skill.cooldown
	var enemies := owner.get_tree().get_nodes_in_group("enemies")
	var candidates: Array[Node2D] = []
	for candidate in enemies:
		if candidate is Node2D and owner.global_position.distance_to(candidate.global_position) <= skill.range:
			candidates.append(candidate)
	var dealt := maxi(roundi(base_damage * skill.damage_multiplier), 1)
	if skill.skill_type == "area":
		for enemy in candidates:
			if owner.global_position.distance_to(enemy.global_position) <= skill.radius and enemy.has_method("take_damage"):
				enemy.take_damage(dealt)
				RunStats.register_damage_dealt(dealt)
				_apply_status(skill, enemy)
	elif skill.skill_type == "projectile" and not candidates.is_empty():
		candidates.sort_custom(func(a: Node2D, b: Node2D) -> bool:
			return owner.global_position.distance_squared_to(a.global_position) < owner.global_position.distance_squared_to(b.global_position)
		)
		var target: Node2D = candidates[0]
		var direction := (target.global_position - owner.global_position).normalized()
		var shot := Projectile.spawn(owner.get_parent(), owner.global_position + direction * 18.0,
			direction, dealt, Color("#71c9ff"), owner, target)
		if shot != null:
			shot.speed = 460.0
			shot.radius = 6.0
			shot.status_id = skill.status_id
			shot.status_duration = skill.status_duration
			shot.status_power = skill.status_power
	elif not candidates.is_empty():
		candidates.sort_custom(func(a: Node2D, b: Node2D) -> bool:
			return owner.global_position.distance_squared_to(a.global_position) < owner.global_position.distance_squared_to(b.global_position)
		)
		var target: Node2D = candidates[0]
		if target.has_method("take_damage"):
			target.take_damage(dealt)
			RunStats.register_damage_dealt(dealt)
			_apply_status(skill, target)
	skill_used.emit(skill.display_name, skill.cooldown)
	return true

## Status da habilidade (veneno, queimadura, lentidão, atordoamento).
func _apply_status(skill: SkillData, enemy: Node) -> void:
	if skill.status_id.is_empty() or not enemy.has_method("apply_status"):
		return
	enemy.apply_status(skill.status_id, skill.status_duration, skill.status_power)
