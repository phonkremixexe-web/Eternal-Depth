extends CharacterBody2D
class_name PlayerCharacter

signal health_changed(current: int, maximum: int)
signal player_died
signal attack_performed
signal stamina_changed(current: float, maximum: float)

@export var move_speed: float = 190.0
@export var max_health: int = 100
@export var attack_damage: int = 24
@export var attack_range: float = 78.0
@export var attack_cooldown: float = 0.42
## Tempo entre o input e o dano, alinhado ao quadro de impacto do Melee.
@export var attack_windup: float = 0.12

@export_group("Stamina")
@export var max_stamina: float = 100.0
@export var stamina_regen: float = 20.0
@export var stamina_regen_delay: float = 0.9

@export_group("Esquiva")
@export var dodge_cost: float = 22.0
@export var dodge_duration: float = 0.32
@export var dodge_iframes: float = 0.22
@export var dodge_cooldown: float = 0.55
@export var dodge_speed_multiplier: float = 2.7

@export_group("Bloqueio")
@export var block_move_multiplier: float = 0.45
@export var block_damage_multiplier: float = 0.3
@export var block_hit_cost: float = 12.0
@export var block_drain: float = 9.0
@export var block_break_lockout: float = 0.7

const WALL_MASK := 4
const HERO_SPRITE_FOLDER := "res://assets/characters/hero"
const HERO_SPRITE_HEIGHT := 58.0
const KAEL_HD_SPRITE_HEIGHT := 115.0
const KAEL_HD_SPRITES := {
	"s": "res://assets/characters/caju_hd/kael_sul.png",
	"n": "res://assets/characters/caju_hd/kael_norte.png",
	"e": "res://assets/characters/caju_hd/kael_leste.png",
	"w": "res://assets/characters/caju_hd/kael_oeste.png",
}
const KAEL_STILL_WALK_CYCLES_PER_SECOND := 2.4
const SKILL_DIR := "res://resources/skills"
## Distância mínima entre o herói e o cursor para considerar uma direção de mira.
const AIM_DEADZONE := 6.0

var current_health: int
var attack_timer: float = 0.0
var attack_pending := false
var attack_windup_timer := 0.0
var invulnerable_time: float = 0.0
var stamina: float
var stamina_delay_timer: float = 0.0
var is_dodging := false
var dodge_invulnerable := false
var dodge_timer: float = 0.0
var dodge_cooldown_timer: float = 0.0
var dodge_direction: Vector2 = Vector2.DOWN
var is_blocking := false
var block_lockout: float = 0.0
var attack_visual: float = 0.0
var hurt_visual: float = 0.0
var is_dead: bool = false
var defense_value: int = 5
var facing: Vector2 = Vector2.DOWN
## A mira do mouse comanda a direção do herói e das animações; desligue em testes automáticos.
var aim_with_mouse: bool = true
## Ponto de mira forçado (usado por testes/capturas); Vector2.INF significa "usar o mouse".
var aim_point_override: Vector2 = Vector2.INF
var camera_rotation_speed: float = 2.2
var camera_zoom_step: float = 0.08
## Tremor de câmera (game feel sem assets): força, tempo restante e duração total.
var shake_time: float = 0.0
var shake_duration: float = 0.0
var shake_strength: float = 0.0
var selected_class: CharacterClassData
var skill_controller: SkillController
var visual: DirectionalSprite
var kael_still_walk_phase := 0.0

@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	current_health = max_health
	stamina = max_stamina
	camera.make_current()
	skill_controller = SkillController.new()
	add_child(skill_controller)
	visual = DirectionalSprite.new()
	visual.name = "Visual"
	visual.visible = false
	add_child(visual)
	_load_starting_skills()
	GameState.derived_changed.connect(apply_derived)
	health_changed.emit(current_health, max_health)

func configure_class(data: CharacterClassData) -> void:
	if data == null:
		return
	selected_class = data
	GameState.configure_from_class(data)
	attack_range = data.basic_attack_range
	attack_cooldown = data.basic_attack_cooldown
	apply_derived()
	current_health = max_health
	health_changed.emit(current_health, max_health)
	_setup_visual()
	queue_redraw()

## Recalcula vida, dano, defesa e velocidade a partir de GameState (atributos + itens).
func apply_derived() -> void:
	var values := GameState.derived()
	var previous_max := max_health
	max_health = maxi(int(values["max_health"]), 1)
	attack_damage = maxi(int(values["damage"]), 1)
	move_speed = float(values["move_speed"])
	defense_value = int(values["defense"])
	if previous_max <= 0:
		current_health = max_health
	elif max_health > previous_max:
		current_health += max_health - previous_max
	current_health = clampi(current_health, 0, max_health)
	health_changed.emit(current_health, max_health)

func _setup_visual() -> void:
	if visual == null:
		return
	if selected_class != null and selected_class.class_id == "kael":
		if visual.apply_still_directions(KAEL_HD_SPRITES, KAEL_HD_SPRITE_HEIGHT):
			queue_redraw()
			return
	if selected_class != null and selected_class.sprite_set != null:
		if visual.apply(selected_class.sprite_set):
			queue_redraw()
			return
	var folder := HERO_SPRITE_FOLDER
	if selected_class != null and not selected_class.sprite_folder.is_empty():
		folder = selected_class.sprite_folder
	var config := CharacterSpriteSet.new()
	config.folder = folder
	config.target_height = HERO_SPRITE_HEIGHT
	config.attack_fps = 24.0
	visual.apply(config)
	queue_redraw()

## Registra todas as habilidades do disco; as teclas 1/2 usam as da classe escolhida.
func _load_starting_skills() -> void:
	var dir := DirAccess.open(SKILL_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if not dir.current_is_dir() and entry.ends_with(".tres"):
			var skill := load(SKILL_DIR.path_join(entry)) as SkillData
			if skill != null:
				skill_controller.register_skill(skill)
		entry = dir.get_next()
	dir.list_dir_end()

func _physics_process(delta: float) -> void:
	attack_timer = maxf(attack_timer - delta, 0.0)
	if attack_pending:
		attack_windup_timer -= delta
		if attack_windup_timer <= 0.0:
			attack_pending = false
			_resolve_attack()
	invulnerable_time = maxf(invulnerable_time - delta, 0.0)
	attack_visual = maxf(attack_visual - delta * 2.4, 0.0)
	hurt_visual = maxf(hurt_visual - delta * 3.2, 0.0)
	modulate.a = 0.55 if invulnerable_time > 0.0 else 1.0
	skill_controller.tick(delta)
	_tick_stamina(delta)
	_update_camera(delta)
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var world_direction := input_vector.rotated(camera.global_rotation)
	# O mouse manda na direção: o personagem olha e ataca para onde o cursor está.
	# Durante o rolamento a direção fica travada na esquiva, e sem mouse válido
	# (headless/testes) volta a seguir o movimento.
	var aim := _aim_direction()
	if not is_dodging and not is_dead:
		if aim != Vector2.ZERO:
			facing = aim
		elif world_direction.length() > 0.01:
			facing = world_direction.normalized()
	if Input.is_action_just_pressed("dodge"):
		try_dodge(world_direction)
	_update_block(delta)
	if is_dodging:
		velocity = dodge_direction * move_speed * dodge_speed_multiplier
	elif world_direction.length() > 0.01:
		var speed := move_speed * (block_move_multiplier if is_blocking else 1.0)
		velocity = world_direction.normalized() * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	_update_visual(world_direction)
	_update_kael_still_walk_motion(delta)
	if Input.is_action_just_pressed("attack") and not is_dodging and not is_blocking:
		try_attack()
	if Input.is_action_just_pressed("skill_1"):
		_use_first_available_skill()
	if Input.is_action_just_pressed("skill_2"):
		_use_class_skill(1)
	if Input.is_action_just_pressed("save_game"):
		if SaveManager.save_game():
			GameState.loot_message.emit("Jogo salvo.")
	if invulnerable_time > 0.0 or attack_visual > 0.0:
		queue_redraw()

func _update_kael_still_walk_motion(delta: float) -> void:
	if selected_class == null or selected_class.class_id != "kael" or visual == null:
		return
	var moving := velocity.length_squared() > 0.01
	if moving:
		var movement_ratio := clampf(velocity.length() / maxf(move_speed, 1.0), 0.0, 1.0)
		kael_still_walk_phase = fposmod(
			kael_still_walk_phase + delta * TAU * KAEL_STILL_WALK_CYCLES_PER_SECOND * movement_ratio,
			TAU
		)
	var screen_direction := velocity.normalized().rotated(-camera.global_rotation) if moving else Vector2.ZERO
	visual.apply_still_walk_motion(screen_direction, kael_still_walk_phase, moving)

## Direção do cursor no mundo (zero quando não há mouse utilizável ou ele está sobre o herói).
func _aim_direction() -> Vector2:
	var point := _aim_world_point()
	if point == Vector2.INF:
		return Vector2.ZERO
	return aim_direction_from(point)

func _aim_world_point() -> Vector2:
	if aim_point_override != Vector2.INF:
		return aim_point_override
	if not aim_with_mouse or DisplayServer.get_name() == "headless":
		return Vector2.INF
	return get_global_mouse_position()

## Converte um ponto do mundo na direção normalizada usada para mirar/animação.
func aim_direction_from(world_point: Vector2) -> Vector2:
	var to_point := world_point - global_position
	if to_point.length() < AIM_DEADZONE:
		return Vector2.ZERO
	return to_point.normalized()

func _update_visual(world_direction: Vector2) -> void:
	if visual == null or not visual.active:
		return
	visual.modulate = Color(1.9, 0.8, 0.8) if hurt_visual > 0.7 else Color.WHITE
	var screen_direction := facing.rotated(-camera.global_rotation)
	if is_dodging:
		visual.play_state("roll", screen_direction)
	elif is_blocking:
		visual.play_state("block", screen_direction)
	elif attack_visual > 0.0:
		visual.play_state("attack", screen_direction)
	elif hurt_visual > 0.0:
		visual.play_state("hurt", screen_direction)
	elif world_direction.length() > 0.01:
		visual.play_state("walk", screen_direction)
	else:
		visual.play_state("idle", screen_direction)

func _update_camera(delta: float) -> void:
	var turn := Input.get_axis("rotate_left", "rotate_right")
	camera.rotation += turn * camera_rotation_speed * delta
	if Input.is_action_just_pressed("wheel_up"):
		camera.zoom = (camera.zoom + Vector2.ONE * camera_zoom_step).clamp(Vector2(0.65, 0.65), Vector2(2.0, 2.0))
	if Input.is_action_just_pressed("wheel_down"):
		camera.zoom = (camera.zoom - Vector2.ONE * camera_zoom_step).clamp(Vector2(0.65, 0.65), Vector2(2.0, 2.0))
	_update_shake(delta)

## Tremor determinístico (círculo), sem aleatoriedade por quadro; some sozinho.
func shake(amount: float, duration: float) -> void:
	if GameState.reduce_motion:
		return
	if amount <= 0.0 or duration <= 0.0:
		return
	shake_strength = maxf(shake_strength, amount)
	shake_duration = maxf(shake_duration, duration)
	shake_time = maxf(shake_time, duration)

func _update_shake(delta: float) -> void:
	if shake_time <= 0.0:
		if camera.offset != Vector2.ZERO:
			camera.offset = Vector2.ZERO
		shake_strength = 0.0
		return
	shake_time = maxf(shake_time - delta, 0.0)
	var falloff := clampf(shake_time / maxf(shake_duration, 0.001), 0.0, 1.0)
	var angle := shake_time * 47.0
	camera.offset = Vector2(cos(angle), sin(angle)) * shake_strength * falloff

func _use_first_available_skill() -> void:
	_use_class_skill(0)

## Habilidades da classe escolhida (1 = primeira tecla, 2 = segunda).
func _class_skill_ids() -> Array[String]:
	var ids: Array[String] = []
	if selected_class != null:
		for entry in selected_class.starting_skill_ids:
			ids.append(str(entry))
	if ids.is_empty():
		ids = ["shield_bash", "frost_nova"]
	return ids

func _use_class_skill(index: int) -> void:
	var ids := _class_skill_ids()
	if ids.is_empty():
		return
	skill_controller.use_skill(ids[clampi(index, 0, ids.size() - 1)], self, attack_damage)

func _tick_stamina(delta: float) -> void:
	dodge_cooldown_timer = maxf(dodge_cooldown_timer - delta, 0.0)
	block_lockout = maxf(block_lockout - delta, 0.0)
	if is_dodging:
		dodge_timer = maxf(dodge_timer - delta, 0.0)
		if dodge_invulnerable and dodge_timer <= maxf(dodge_duration - dodge_iframes, 0.0):
			dodge_invulnerable = false
		if dodge_timer <= 0.0:
			is_dodging = false
			dodge_invulnerable = false
	if stamina_delay_timer > 0.0:
		stamina_delay_timer = maxf(stamina_delay_timer - delta, 0.0)
	elif not is_blocking:
		_set_stamina(stamina + stamina_regen * delta)

func _set_stamina(value: float) -> void:
	var clamped := clampf(value, 0.0, max_stamina)
	if is_equal_approx(clamped, stamina):
		return
	stamina = clamped
	stamina_changed.emit(stamina, max_stamina)

func spend_stamina(amount: float) -> void:
	stamina_delay_timer = stamina_regen_delay
	_set_stamina(stamina - amount)

## Rolamento com i-frames; retorna false sem stamina, em cooldown ou morto.
func try_dodge(direction: Vector2) -> bool:
	if is_dodging or is_dead or dodge_cooldown_timer > 0.0 or stamina < dodge_cost:
		return false
	var dir := direction
	if dir.length() < 0.01:
		dir = facing
	dodge_direction = dir.normalized()
	facing = dodge_direction
	is_dodging = true
	is_blocking = false
	attack_pending = false
	dodge_timer = dodge_duration
	dodge_cooldown_timer = dodge_duration + 0.2
	dodge_invulnerable = true
	spend_stamina(dodge_cost)
	return true

func _update_block(delta: float) -> void:
	var wants := Input.is_action_pressed("block") and not is_dead and not is_dodging and block_lockout <= 0.0
	if wants and stamina > 0.0:
		if not is_blocking:
			attack_pending = false
		is_blocking = true
		stamina_delay_timer = stamina_regen_delay
		_set_stamina(stamina - block_drain * delta)
		if stamina <= 0.0:
			break_block()
	elif is_blocking:
		is_blocking = false

func break_block() -> void:
	is_blocking = false
	block_lockout = block_break_lockout
	Fx.play("shield_break", global_position + Vector2(0, -18), Vector2.ZERO, get_parent())
	FloatingText.spawn(get_parent(), global_position + Vector2(0, -62), "GUARDA QUEBRADA", Color("#9fd3ff"), 11)

func try_attack() -> void:
	if attack_timer > 0.0 or is_dead:
		return
	attack_timer = attack_cooldown
	attack_visual = 1.0
	attack_pending = true
	attack_windup_timer = attack_windup
	if selected_class == null or selected_class.basic_attack_type != "projectile":
		GameState.play_cue("slash")
		Fx.play("slash_arc", global_position + facing.normalized() * 24.0, facing, get_parent())
	queue_redraw()

## Aplica o dano no quadro de impacto, somente no que está à frente do herói.
## Vilões exigem linha de visão; paredes quebráveis (segredo) são o próprio alvo.
func _resolve_attack() -> void:
	var nearest: Node2D = null
	var nearest_distance := attack_range
	var facing_direction := facing.normalized()
	for group in ["enemies", "breakables"]:
		var needs_line_of_sight: bool = group == "enemies"
		for target in get_tree().get_nodes_in_group(group):
			if not is_instance_valid(target) or not target.has_method("take_damage"):
				continue
			var to_target: Vector2 = target.global_position - global_position
			var distance := to_target.length()
			if distance > nearest_distance:
				continue
			if distance > 0.01 and facing_direction.dot(to_target / distance) < -0.15:
				continue
			if needs_line_of_sight and target is Node2D and not _has_line_of_sight(target as Node2D):
				continue
			nearest_distance = distance
			nearest = target
	if nearest != null:
		if selected_class != null and selected_class.basic_attack_type == "projectile":
			var direction := (nearest.global_position - global_position).normalized()
			var shot := Projectile.spawn(get_parent(), global_position + direction * 18.0, direction,
				attack_damage, selected_class.basic_attack_color, self, nearest)
			if shot != null:
				shot.speed = 420.0 if selected_class.class_id == "eldrin" else 560.0
				shot.radius = 7.0 if selected_class.class_id == "eldrin" else 4.0
		else:
			nearest.take_damage(attack_damage)
			RunStats.register_damage_dealt(attack_damage)
			shake(2.0, 0.10)
	attack_performed.emit()
	queue_redraw()

## Último agressor que causou dano (para o recap de morte).
var last_attacker := ""

func take_damage(amount: int, source: String = "") -> void:
	if is_dead or invulnerable_time > 0.0 or dodge_invulnerable:
		return
	if not source.is_empty():
		last_attacker = source
	invulnerable_time = 0.9
	hurt_visual = 1.0
	shake(4.5, 0.20)
	GameState.play_cue("hit")
	Fx.play("hurt_flash", global_position + Vector2(0, -20), Vector2.ZERO, get_parent())
	var reduction := defense_value / 2
	var applied := maxi(amount - reduction, 1)
	if is_blocking:
		applied = maxi(int(ceil(applied * block_damage_multiplier)), 1)
		spend_stamina(block_hit_cost)
		if stamina <= 0.0:
			break_block()
	var health_before := current_health
	current_health = maxi(current_health - applied, 0)
	GameState.report_damage(health_before - current_health)
	FloatingText.spawn(get_parent(), global_position + Vector2(0, -58), "-%d" % applied, Color("#ff6b6b"), 14)
	health_changed.emit(current_health, max_health)
	queue_redraw()
	if current_health <= 0:
		is_dead = true
		player_died.emit()

## Custo de vida fora de combate (altares); nunca reduz abaixo de 1.
func spend_health(amount: int) -> void:
	var cost := maxi(amount, 0)
	if current_health - cost < 1:
		cost = maxi(current_health - 1, 0)
	if cost <= 0:
		return
	current_health -= cost
	FloatingText.spawn(get_parent(), global_position + Vector2(0, -58), "-%d" % cost, Color("#c58cff"), 13)
	health_changed.emit(current_health, max_health)
	queue_redraw()

func revive_full() -> void:
	is_dead = false
	last_attacker = ""
	attack_pending = false
	is_dodging = false
	dodge_invulnerable = false
	is_blocking = false
	block_lockout = 0.0
	_set_stamina(max_stamina)
	current_health = max_health
	invulnerable_time = 1.5
	health_changed.emit(current_health, max_health)
	queue_redraw()

func is_invulnerable() -> bool:
	return invulnerable_time > 0.0

func _has_line_of_sight(target: Node2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position, WALL_MASK)
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _draw() -> void:
	_draw_class_aura()
	if attack_visual > 0.0 and (selected_class == null or selected_class.basic_attack_type != "projectile"):
		_draw_attack_arc()
	if visual != null and visual.active:
		return
	var body_color := Color("#596e91")
	var trim_color := Color("#c8b98e")
	if selected_class != null:
		body_color = selected_class.primary_color
		trim_color = selected_class.secondary_color
	draw_circle(Vector2(0, 3), 13, Color(0.08, 0.06, 0.07))
	draw_rect(Rect2(-9, -16, 18, 25), body_color)
	draw_rect(Rect2(-7, -22, 14, 12), trim_color)
	draw_line(Vector2.ZERO, facing * 22.0, Color(0.85, 0.88, 0.95), 3.0)

## Identidade visual da classe sem arte nova: anel na cor primária sob os pés.
func _draw_class_aura() -> void:
	var color := Color("#596e91")
	if selected_class != null:
		color = selected_class.primary_color
	draw_circle(Vector2(0, 9), 15.0, Color(color, 0.10))
	draw_arc(Vector2(0, 9), 17.0, 0.0, TAU, 28, Color(color, 0.45), 1.5)

func _draw_attack_arc() -> void:
	var angle := facing.angle()
	var swing := lerpf(-0.9, 0.9, 1.0 - attack_visual)
	draw_arc(Vector2.ZERO, attack_range * 0.75, angle + swing - 0.45, angle + swing + 0.45, 12, Color(0.95, 0.9, 0.72, attack_visual), 4.0)
