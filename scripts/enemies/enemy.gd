extends CharacterBody2D
class_name DungeonEnemy

## Inimigo comum com raio de agressão e chefe com ataques telegrafados por fase.

signal defeated(world_position: Vector2, xp_reward: int)

const AGGRO_RADIUS := 540.0
const WALL_MASK := 4
const CHASER_WINDUP := 0.34
const CHASER_REACH := 40.0
const SHOT_RANGE := 340.0
const SHOT_WINDUP := 0.55
const SHOT_COOLDOWN := 2.2
const KEEP_DISTANCE := 130.0
const Statuses := preload("res://scripts/effects/status_effect.gd")

@export var max_health: int = 55
@export var move_speed: float = 75.0
@export var contact_damage: int = 8
@export var xp_reward: int = 35
@export var enemy_color: Color = Color(0.55, 0.22, 0.25)

var current_health: int
var attack_cooldown: float = 0.0
var target: Node2D
var display_name := "Criatura"
var is_boss := false
var is_ranged := false
var is_elite := false
## Identificador estável para o bestiário (arquétipo + variante).
var shot_windup := 0.0
var shot_cooldown := 0.0
var aim_direction := Vector2.RIGHT
var boss_phase := 1
var home_position := Vector2.ZERO
var flash_timer := 0.0
var attack_visual := 0.0
var chaser_windup := 0.0
var dying := false
var visual: DirectionalSprite
var visual_height := 44.0
var aggro_radius := AGGRO_RADIUS
## status_id -> {"time_left": float, "power": int, "tick": float}. Marco 0.50.
var statuses: Dictionary = {}

# Estado de ataque do chefe.
var boss_action := ""
var boss_action_timer := 0.0
var boss_action_duration := 0.0
var boss_action_radius := 0.0
var boss_action_center := Vector2.ZERO
var boss_recover := 0.0
var boss_attack_cooldown := 1.5
## Variante do chefe: "guardian" (investida/nova) ou "reaver" (arremetida/salva).
var boss_kind := "guardian"
var bestiary_id := ""

func _ready() -> void:
	current_health = max_health
	add_to_group("enemies")
	target = get_tree().get_first_node_in_group("player") as Node2D
	home_position = global_position
	visual = DirectionalSprite.new()
	visual.name = "Visual"
	visual.visible = false
	add_child(visual)

func setup_visual(folder: String, target_height: float) -> void:
	if visual == null or folder.is_empty():
		return
	var config := CharacterSpriteSet.new()
	config.folder = folder
	config.target_height = target_height
	config.attack_fps = 20.0
	visual_height = target_height
	visual.apply(config)
	queue_redraw()

func configure_archetype(title: String, health: int, speed: float, damage: int, xp: int, tint: Color) -> void:
	display_name = title
	max_health = health
	current_health = health
	move_speed = speed
	contact_damage = damage
	xp_reward = xp
	enemy_color = tint
	queue_redraw()

## Arquétipo à distância: mantém distância e atira com telegraph de mira.
func configure_ranged(title: String, health: int, speed: float, damage: int, xp: int, tint: Color) -> void:
	configure_archetype(title, health, speed, damage, xp, tint)
	is_ranged = true

## Elite: mais vida, dano e XP, com aura para o jogador reconhecer de longe.
## Define a variante visual/mecânica do chefe (segundo chefe do Marco 0.54).
func configure_boss_kind(kind: String) -> void:
	boss_kind = "reaver" if kind == "reaver" else "guardian"
	queue_redraw()

func boss_kind_label() -> String:
	return "CEIFADORA" if boss_kind == "reaver" else "GUARDIÃO"

func make_elite(health_multiplier: float = 2.0, damage_multiplier: float = 1.4, xp_multiplier: float = 1.5) -> void:
	if is_elite:
		return
	is_elite = true
	max_health = maxi(int(round(max_health * health_multiplier)), 1)
	current_health = max_health
	contact_damage = maxi(int(round(contact_damage * damage_multiplier)), 1)
	xp_reward = maxi(int(round(xp_reward * xp_multiplier)), 1)
	display_name = "Elite " + display_name
	queue_redraw()

func _physics_process(delta: float) -> void:
	if dying:
		return
	flash_timer = maxf(flash_timer - delta, 0.0)
	attack_visual = maxf(attack_visual - delta * 2.2, 0.0)
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	boss_attack_cooldown = maxf(boss_attack_cooldown - delta, 0.0)
	_tick_statuses(delta)
	if dying:
		return
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as Node2D
		if not is_instance_valid(target):
			return
	_update_boss_phase()
	if is_stunned():
		velocity = Vector2.ZERO
		move_and_slide()
		_update_visual()
		queue_redraw()
		return
	if is_boss:
		_process_boss(delta)
	elif is_ranged:
		_process_ranged(delta)
	else:
		_process_chaser(delta)
	_update_visual()
	if flash_timer > 0.0 or boss_action != "":
		queue_redraw()

func _update_visual() -> void:
	if visual == null or not visual.active:
		return
	visual.modulate = Color(1.9, 1.6, 1.6) if flash_timer > 0.0 else Color.WHITE
	var screen_direction := Vector2.DOWN
	if is_instance_valid(target):
		screen_direction = (target.global_position - global_position).normalized()
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		screen_direction = screen_direction.rotated(-camera.global_rotation)
	if attack_visual > 0.0:
		visual.play_state("attack", screen_direction)
	elif velocity.length() > 1.0:
		visual.play_state("walk", screen_direction)
	else:
		visual.play_state("idle", screen_direction)

func _update_boss_phase() -> void:
	if not is_boss:
		return
	var health_ratio := float(current_health) / maxf(float(max_health), 1.0)
	boss_phase = 3 if health_ratio <= 0.30 else (2 if health_ratio <= 0.65 else 1)

func _process_chaser(delta: float) -> void:
	if chaser_windup > 0.0:
		chaser_windup = maxf(chaser_windup - delta, 0.0)
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		if chaser_windup <= 0.0:
			_resolve_chaser_strike()
		return
	var distance := global_position.distance_to(target.global_position)
	if distance > aggro_radius:
		if global_position.distance_to(home_position) > 48.0:
			velocity = _avoid_hero_props(global_position.direction_to(home_position)) * effective_speed() * 0.55
		else:
			velocity = Vector2.ZERO
		move_and_slide()
		return
	if distance > CHASER_REACH * 0.7:
		velocity = _avoid_hero_props(global_position.direction_to(target.global_position)) * effective_speed()
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		if attack_cooldown <= 0.0:
			_begin_chaser_strike()

## Atirador: recua de perto, aproxima de longe e dispara com telegraph de mira.
func _process_ranged(delta: float) -> void:
	shot_cooldown = maxf(shot_cooldown - delta, 0.0)
	if shot_windup > 0.0:
		shot_windup = maxf(shot_windup - delta, 0.0)
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		if shot_windup <= 0.0:
			_fire_projectile()
		return
	var distance := global_position.distance_to(target.global_position)
	if distance > aggro_radius:
		if global_position.distance_to(home_position) > 48.0:
			velocity = _avoid_hero_props(global_position.direction_to(home_position)) * effective_speed() * 0.55
		else:
			velocity = Vector2.ZERO
		move_and_slide()
		return
	aim_direction = global_position.direction_to(target.global_position)
	if distance < KEEP_DISTANCE:
		velocity = _avoid_hero_props(-aim_direction) * effective_speed()
		move_and_slide()
	elif distance > SHOT_RANGE:
		velocity = _avoid_hero_props(aim_direction) * effective_speed()
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		if shot_cooldown <= 0.0 and target is Node2D and _has_line_of_sight(target as Node2D):
			shot_windup = SHOT_WINDUP
			shot_cooldown = SHOT_COOLDOWN
			attack_visual = 1.0
			queue_redraw()

func _fire_projectile() -> void:
	if not is_instance_valid(target):
		return
	var dir := global_position.direction_to(target.global_position)
	Projectile.spawn(get_parent(), global_position + dir * 16.0, dir, contact_damage + 4, Color("#ffb066"), self, target)

## Vilão comum arma o golpe (telegraph) antes de ferir.
func _begin_chaser_strike() -> void:
	chaser_windup = CHASER_WINDUP
	attack_visual = 1.0
	queue_redraw()

func _resolve_chaser_strike() -> void:
	attack_cooldown = 1.35
	if not is_instance_valid(target) or not target.has_method("take_damage"):
		return
	if global_position.distance_to(target.global_position) > CHASER_REACH + 12.0:
		return
	if target is Node2D and not _has_line_of_sight(target as Node2D):
		return
	target.take_damage(contact_damage, display_name)
	attack_visual = 1.0
	queue_redraw()

func _process_boss(_delta: float) -> void:
	boss_recover = maxf(boss_recover - _delta, 0.0)
	if boss_action != "":
		boss_action_timer -= _delta
		velocity = Vector2.ZERO
		if boss_action_timer <= 0.0:
			_resolve_boss_action()
		return
	if boss_recover > 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var distance := global_position.distance_to(target.global_position)
	if distance > 300.0:
		velocity = _avoid_hero_props(global_position.direction_to(target.global_position)) * effective_speed() * (1.0 + 0.12 * (boss_phase - 1))
		move_and_slide()
		return
	velocity = Vector2.ZERO
	move_and_slide()
	_try_contact_damage()
	if boss_attack_cooldown <= 0.0:
		_start_boss_attack(distance)

func _try_contact_damage() -> void:
	if attack_cooldown > 0.0 or not target.has_method("take_damage"):
		return
	if target is Node2D and not _has_line_of_sight(target as Node2D):
		return
	target.take_damage(contact_damage + (boss_phase * 3 if is_boss else 0), display_name)
	attack_visual = 1.0
	attack_cooldown = 1.3 if is_boss else 1.1

func _start_boss_attack(distance: float) -> void:
	if boss_kind == "reaver":
		_start_reaver_attack(distance)
		return
	var use_nova := boss_phase >= 2 and distance > 140.0 and (boss_phase >= 3 or randf() < 0.5)
	if use_nova:
		boss_action = "nova"
		boss_action_radius = 230.0 + 45.0 * boss_phase
		boss_action_duration = 1.15
	else:
		boss_action = "slam"
		boss_action_radius = 120.0 + 30.0 * boss_phase
		boss_action_duration = 0.9
	boss_action_timer = boss_action_duration
	boss_action_center = global_position + global_position.direction_to(target.global_position) * 40.0
	queue_redraw()

func _has_line_of_sight(other: Node2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, other.global_position, WALL_MASK)
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

## Desvia suavemente dos props HD sem colis?o r?gida, evitando prender perseguidores.
func _avoid_hero_props(desired: Vector2) -> Vector2:
	if desired.is_zero_approx():
		return desired
	var steering := desired
	for prop in get_tree().get_nodes_in_group("hero_prop_obstacles"):
		if not is_instance_valid(prop):
			continue
		var away := global_position - (prop as Node2D).global_position
		var distance := away.length()
		var radius := float(prop.get_meta("avoidance_radius", 0.0))
		var influence := radius + 38.0
		if distance >= influence:
			continue
		if distance < 0.01:
			away = Vector2.UP
		else:
			away /= distance
		var tangent := Vector2(-away.y, away.x)
		var side := 1.0 if desired.cross(away) >= 0.0 else -1.0
		var strength := 1.0 - distance / influence
		steering += (away * 0.65 + tangent * side * 0.8) * strength
	return steering.normalized()

## Ceifadora: arremetida curta (corpo a corpo) ou salva de três projéteis.
func _start_reaver_attack(distance: float) -> void:
	var use_volley := distance > 150.0 and (boss_phase >= 3 or randf() < 0.5)
	if use_volley:
		boss_action = "volley"
		boss_action_radius = 0.0
		boss_action_duration = 0.8
		boss_action_center = global_position
	else:
		boss_action = "charge"
		boss_action_radius = 95.0 + 22.0 * boss_phase
		boss_action_duration = 0.7
		boss_action_center = target.global_position if is_instance_valid(target) else global_position
	boss_action_timer = boss_action_duration
	queue_redraw()

func _fire_boss_volley() -> void:
	if not is_instance_valid(target):
		return
	var base_direction := global_position.direction_to(target.global_position)
	for offset in [-0.28, 0.0, 0.28]:
		var direction := base_direction.rotated(offset)
		Projectile.spawn(get_parent(), global_position + direction * 18.0, direction, contact_damage + boss_phase * 2, Color("#d38bff"), self, target)

func _resolve_boss_action() -> void:
	if boss_action == "volley":
		_fire_boss_volley()
		boss_action = ""
		boss_recover = 0.5
		boss_attack_cooldown = maxf(2.2 - 0.35 * boss_phase, 1.0)
		attack_visual = 1.0
		queue_redraw()
		return
	var inside := is_instance_valid(target) and target.global_position.distance_to(boss_action_center) <= boss_action_radius
	if inside and target is Node2D and not _has_line_of_sight(target as Node2D):
		inside = false
	if inside and target.has_method("take_damage"):
		var multiplier := 1.5 if boss_action == "charge" else (1.7 if boss_action == "slam" else 1.25)
		target.take_damage(int(contact_damage * multiplier) + boss_phase * 4, display_name)
	attack_visual = 1.0
	boss_action = ""
	boss_recover = 0.6
	boss_attack_cooldown = maxf(2.4 - 0.4 * boss_phase, 1.0)
	queue_redraw()

## Velocidade atual com os debuffs de status aplicados.
func effective_speed() -> float:
	return move_speed * status_speed_multiplier()

func status_speed_multiplier() -> float:
	var multiplier := 1.0
	for status_id in statuses:
		if float((statuses[status_id] as Dictionary).get("time_left", 0.0)) <= 0.0:
			continue
		multiplier = minf(multiplier, Statuses.speed_multiplier(str(status_id)))
	return multiplier

func is_stunned() -> bool:
	for status_id in statuses:
		if float((statuses[status_id] as Dictionary).get("time_left", 0.0)) > 0.0 and Statuses.is_stun(str(status_id)):
			return true
	return false

func has_status(status_id: String) -> bool:
	if not statuses.has(status_id):
		return false
	return float((statuses[status_id] as Dictionary).get("time_left", 0.0)) > 0.0

func active_status_ids() -> Array[String]:
	var ids: Array[String] = []
	for status_id in statuses:
		if has_status(str(status_id)):
			ids.append(str(status_id))
	return ids

## Aplica/renova um status; devolve false para ids desconhecidos ou duração zero.
func apply_status(status_id: String, duration: float, power: int = 0) -> bool:
	if not Statuses.has(status_id) or duration <= 0.0 or dying:
		return false
	var entry: Dictionary = statuses.get(status_id, {"time_left": 0.0, "power": 0, "tick": 0.0})
	entry["time_left"] = maxf(float(entry.get("time_left", 0.0)), duration)
	entry["power"] = maxi(int(entry.get("power", 0)), power)
	statuses[status_id] = entry
	queue_redraw()
	return true

func clear_statuses() -> void:
	if statuses.is_empty():
		return
	statuses.clear()
	queue_redraw()

## Avança durações e aplica o dano por segundo de veneno/queimadura.
func _tick_statuses(delta: float) -> void:
	if statuses.is_empty() or dying:
		return
	var expired: Array[String] = []
	for status_id in statuses.keys():
		var entry: Dictionary = statuses[status_id]
		entry["time_left"] = float(entry.get("time_left", 0.0)) - delta
		var per_tick := Statuses.damage_per_tick(str(status_id), int(entry.get("power", 0)))
		if per_tick > 0 and not dying:
			entry["tick"] = float(entry.get("tick", 0.0)) + delta
			while float(entry["tick"]) >= Statuses.TICK_SECONDS and not dying:
				entry["tick"] = float(entry["tick"]) - Statuses.TICK_SECONDS
				take_damage(per_tick)
		if float(entry["time_left"]) <= 0.0:
			expired.append(str(status_id))
		else:
			statuses[status_id] = entry
	for status_id in expired:
		statuses.erase(status_id)

func take_damage(amount: int, source: String = "") -> void:
	if current_health <= 0 or dying:
		return
	var applied := maxi(amount, 1)
	current_health -= applied
	flash_timer = 0.14
	FloatingText.spawn(get_parent(), global_position + Vector2(0, -visual_height - 18.0), "%d" % applied, Color("#ffe6a3"), 14)
	Fx.play("hit_spark", global_position + Vector2(0, -visual_height * 0.5), Vector2.ZERO, get_parent())
	_update_boss_phase()
	if current_health <= 0:
		_die()
	else:
		queue_redraw()

## Toca a animação de morte (quando há sprites) e libera o nó depois do quadro final.
func _die() -> void:
	if dying:
		return
	dying = true
	Fx.play("death_burst", global_position + Vector2(0, -visual_height * 0.5), Vector2.ZERO, get_parent())
	velocity = Vector2.ZERO
	boss_action = ""
	chaser_windup = 0.0
	queue_redraw()
	remove_from_group("enemies")
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	var direction := Vector2.DOWN
	if is_instance_valid(target):
		direction = (target.global_position - global_position).normalized()
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		direction = direction.rotated(-camera.global_rotation)
	if visual != null and visual.active:
		visual.modulate = Color.WHITE
		visual.play_state("die", direction)
		var timer := Timer.new()
		timer.one_shot = true
		timer.wait_time = 1.1
		add_child(timer)
		timer.timeout.connect(queue_free)
		timer.start()
	else:
		queue_free()
	RunStats.register_kill()
	GameState.register_bestiary_kill(self)
	if is_boss:
		GameState.register_weekly("bosses")
	elif is_elite:
		GameState.register_weekly("elites")
	defeated.emit(global_position, xp_reward)

func _draw() -> void:
	if is_boss:
		_draw_boss_telegraph()
	elif is_ranged:
		_draw_shot_telegraph()
	else:
		_draw_chaser_telegraph()
	if is_elite:
		draw_arc(Vector2.ZERO, 17.0, 0.0, TAU, 20, Color("#f2c14e"), 2.0)
		draw_arc(Vector2.ZERO, 13.0, -0.6, 0.6, 10, Color(0.95, 0.76, 0.30, 0.7), 2.0)
	if visual != null and visual.active:
		_draw_overlay_plate()
		return
	var scale_factor := 1.65 if is_boss else 1.0
	var body := enemy_color
	if flash_timer > 0.0:
		body = Color(1.0, 0.94, 0.9)
	draw_circle(Vector2(0, 4) * scale_factor, 12 * scale_factor, Color(0.04, 0.03, 0.03))
	draw_rect(Rect2(Vector2(-10, -12) * scale_factor, Vector2(20, 22) * scale_factor), body)
	draw_rect(Rect2(Vector2(-7, -18) * scale_factor, Vector2(14, 8) * scale_factor), body.lightened(0.25))
	if is_boss:
		draw_line(Vector2(-22, -36), Vector2(22, -36), Color("#421b2b"), 7.0)
		draw_line(Vector2(-22, -36), Vector2(-22 + 44.0 * float(current_health) / maxf(float(max_health), 1.0), -36), Color("#e34c76"), 7.0)
		draw_string(ThemeDB.fallback_font, Vector2(-70, -48), "%s  •  FASE %d" % [boss_kind_label(), boss_phase], HORIZONTAL_ALIGNMENT_LEFT, 150, 10, Color("#f3c1cf"))
	else:
		draw_rect(Rect2(-8, -24, 16, 3), Color(0.15, 0.08, 0.08))
		draw_rect(Rect2(-8, -24, 16.0 * float(current_health) / maxf(float(max_health), 1.0), 3), Color(0.85, 0.16, 0.18))

## Telegrafo do golpe do vilão comum: arco que fecha conforme o golpe se aproxima.
func _draw_chaser_telegraph() -> void:
	if chaser_windup <= 0.0 or not is_instance_valid(target):
		return
	var progress := clampf(1.0 - chaser_windup / CHASER_WINDUP, 0.0, 1.0)
	var angle := (target.global_position - global_position).angle()
	var color := Color(1.0, 0.42, 0.36, 0.30 + 0.45 * progress)
	draw_arc(Vector2.ZERO, CHASER_REACH, angle - 0.85, angle + 0.85, 16, color, 4.0)
	draw_arc(Vector2.ZERO, CHASER_REACH * (1.0 - 0.35 * progress), angle - 0.6, angle + 0.6, 12, Color(1.0, 0.55, 0.5, 0.30), 2.0)

## Telegraph de mira do atirador.
func _draw_shot_telegraph() -> void:
	if shot_windup <= 0.0:
		return
	var progress := clampf(1.0 - shot_windup / SHOT_WINDUP, 0.0, 1.0)
	draw_line(Vector2.ZERO, aim_direction * SHOT_RANGE, Color(1.0, 0.62, 0.35, 0.10 + 0.30 * progress), 2.0)
	draw_arc(Vector2.ZERO, 26.0, aim_direction.angle() - 0.5, aim_direction.angle() + 0.5, 10, Color(1.0, 0.66, 0.4, 0.35 + 0.4 * progress), 2.0)

## Barra de vida (e placa do chefe) flutuando sobre o sprite.
func _draw_overlay_plate() -> void:
	var ratio := clampf(float(current_health) / maxf(float(max_health), 1.0), 0.0, 1.0)
	var top := -visual_height - 10.0
	if is_elite and not is_boss:
		draw_rect(Rect2(-11, top - 2, 22, 4), Color(0.12, 0.09, 0.03))
		draw_rect(Rect2(-11, top - 2, 22.0 * ratio, 4), Color("#f2c14e"))
		draw_string(ThemeDB.fallback_font, Vector2(-26, top - 7.0), "ELITE", HORIZONTAL_ALIGNMENT_CENTER, 52, 9, Color("#f2c14e"))
	elif is_boss:
		draw_line(Vector2(-24, top), Vector2(24, top), Color("#421b2b"), 7.0)
		draw_line(Vector2(-24, top), Vector2(-24 + 48.0 * ratio, top), Color("#e34c76"), 7.0)
		draw_string(ThemeDB.fallback_font, Vector2(-70, top - 12.0), "%s  •  FASE %d" % [boss_kind_label(), boss_phase], HORIZONTAL_ALIGNMENT_LEFT, 150, 10, Color("#f3c1cf"))
	else:
		draw_rect(Rect2(-9, top, 18, 3), Color(0.15, 0.08, 0.08))
		draw_rect(Rect2(-9, top, 18.0 * ratio, 3), Color(0.85, 0.16, 0.18))

func _draw_boss_telegraph() -> void:
	if boss_action == "":
		return
	var progress := clampf(1.0 - boss_action_timer / maxf(boss_action_duration, 0.01), 0.0, 1.0)
	var local_center := to_local(boss_action_center)
	var fill := Color(0.95, 0.28, 0.32, 0.10 + 0.16 * progress)
	if boss_action_radius > 0.0:
		draw_circle(local_center, boss_action_radius, fill)
		draw_arc(local_center, boss_action_radius, -PI * 0.5, -PI * 0.5 + TAU * progress, 48, Color("#ff6b7a"), 4.0)
		draw_arc(local_center, boss_action_radius * 0.55, 0.0, TAU, 32, Color(0.95, 0.35, 0.4, 0.35), 2.0)
	var label := "INVESTIDA"
	match boss_action:
		"nova":
			label = "NOVA ABISSAL"
		"charge":
			label = "ARREMETIDA"
		"volley":
			label = "SALVA ABISSAL"
	draw_string(ThemeDB.fallback_font, local_center + Vector2(-60, -boss_action_radius - 8.0), label, HORIZONTAL_ALIGNMENT_CENTER, 120, 11, Color("#ffb3bd"))
