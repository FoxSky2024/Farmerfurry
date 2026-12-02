extends CharacterBody3D
## Enemigo 3D: acecha desde lejos, persigue, se lanza al gato y muerde al contacto.

const Models = preload("res://scripts/gfx/models.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const EnemyAI = preload("res://scripts/combat/enemy_ai.gd")

signal died(pos: Vector3, drop: String)

const CONTACT_RANGE := 1.3
const DROP_CHANCE := 0.6

var type_id := "slime"
var hp := 3
var speed := 3.4
var damage := 1
var drop := ""
var attack_cooldown := 0.7
var lunge_cooldown := 2.5
var target: Node3D

var _visual: MeshInstance3D
var _material: ShaderMaterial
var _hurt := 0.0
var _attack_cd := 0.0
var _lunge_cd := 1.0
var _lunge_t := 0.0
var _lunge_dir := Vector3.ZERO
var _knock := Vector3.ZERO
var _t := 0.0

func setup(id: String) -> void:
	type_id = id
	var d: Dictionary = GameData.enemies().get(id, {})
	hp = d.get("hp", 3)
	speed = d.get("speed", 3.4)
	damage = d.get("damage", 1)
	drop = d.get("drop", "")
	attack_cooldown = d.get("attack_cooldown", 0.7)
	lunge_cooldown = d.get("lunge_cooldown", 2.5)

func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.5
	shape.height = 1.2
	col.shape = shape
	col.position = Vector3(0, 0.6, 0)
	add_child(col)
	_visual = Models.node(Models.enemy(type_id), "white", Color.WHITE, false)
	add_child(_visual)
	_material = _visual.mesh.surface_get_material(0)
	_t = randf() * TAU
	_lunge_cd = randf_range(0.3, lunge_cooldown)
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	_t += delta
	_hurt = maxf(_hurt - delta, 0.0)
	_attack_cd = maxf(_attack_cd - delta, 0.0)
	_lunge_cd = maxf(_lunge_cd - delta, 0.0)
	var dist := INF
	var dir := Vector3.ZERO
	if is_instance_valid(target):
		var to := target.global_position - global_position
		to.y = 0.0
		dist = to.length()
		dir = to.normalized()
	if _hurt > 0.0:
		velocity = _knock
	elif _lunge_t > 0.0:
		_lunge_t -= delta
		var lv := EnemyAI.lunge_velocity(Vector2(_lunge_dir.x, _lunge_dir.z))
		velocity = Vector3(lv.x, 0, lv.y)
	elif EnemyAI.choose_state(dist, EnemyAI.AGGRO_RANGE, 0.0) == "chase":
		velocity = dir * speed
		if EnemyAI.lunge_ready(dist, _lunge_cd):
			_lunge_t = EnemyAI.LUNGE_TIME
			_lunge_dir = dir
			_lunge_cd = lunge_cooldown * randf_range(0.8, 1.2)
	else:
		velocity = Vector3.ZERO
	_knock = _knock.move_toward(Vector3.ZERO, 30.0 * delta)
	move_and_slide()
	global_position.y = 0.0
	if velocity.length() > 0.2 and _hurt <= 0.0:
		_visual.rotation.y = lerp_angle(_visual.rotation.y, atan2(velocity.x, velocity.z), 1.0 - exp(-14.0 * delta))
	elif dist < INF and dist < EnemyAI.AGGRO_RANGE:
		_visual.rotation.y = lerp_angle(_visual.rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-10.0 * delta))
	var wob := sin(_t * (14.0 if _lunge_t <= 0.0 else 30.0))
	_visual.scale = Vector3(1.0 + 0.05 * wob, 1.0 - 0.06 * wob, 1.0 + 0.05 * wob)
	var k := clampf(_hurt / 0.22, 0.0, 1.0)
	_material.set_shader_parameter("tint", Color(1, 1, 1) * (1.0 + 2.0 * k))
	if dist < CONTACT_RANGE and _attack_cd <= 0.0 and target.has_method("take_hit"):
		_attack_cd = attack_cooldown
		target.take_hit(damage, global_position)

func take_damage(amount: int, from: Vector3) -> void:
	if hp <= 0:
		return
	hp -= amount
	_hurt = 0.22
	_lunge_t = 0.0
	var away := position - from
	away.y = 0.0
	_knock = away.normalized() * 6.0
	Fx3D.burst(get_parent(), global_position + Vector3(0, 0.7, 0), "slime" if type_id == "slime" else "blood", 0.6)
	if hp <= 0:
		var item := ""
		if drop != "" and randf() < DROP_CHANCE:
			item = drop
		remove_from_group("enemies")
		Fx3D.burst(get_parent(), global_position + Vector3(0, 0.6, 0), "puff", 1.5)
		Fx3D.burst(get_parent(), global_position + Vector3(0, 0.6, 0), "slime" if type_id == "slime" else "blood", 1.6)
		died.emit(position, item)
		queue_free()
