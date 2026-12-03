extends CharacterBody3D
## Slime: salta hacia el gato. Se agacha (avisa con un circulo rojo con cruceta donde va a caer),
## salta en arco, aplasta el suelo al aterrizar (dano si estas dentro del circulo) y descansa.

const Models = preload("res://scripts/gfx/models.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const EnemyAI = preload("res://scripts/combat/enemy_ai.gd")
const LandingMarker = preload("res://scripts/combat/landing_marker.gd")

signal died(pos: Vector3, drop: String)

const JUMP_TIME := 0.55
const JUMP_PEAK := 1.7
const LAND_TIME := 0.25
const HIT_RADIUS := 0.85
const DROP_CHANCE := 0.6

var type_id := "slime"
var hp := 3
var damage := 1
var drop := ""
var hop_range := 5.0
var windup := 0.6
var rest := 0.9
var target: Node3D

var _visual: MeshInstance3D
var _material: ShaderMaterial
var _marker: Node3D
var _state := "rest"   # rest, windup, jump, land
var _t := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _hurt := 0.0
var _knock := Vector3.ZERO
var _clock := 0.0
var _blocked := false

func setup(id: String) -> void:
	type_id = id
	var d: Dictionary = GameData.enemies().get(id, {})
	hp = d.get("hp", 3)
	damage = d.get("damage", 1)
	drop = d.get("drop", "")
	hop_range = d.get("hop_range", 5.0)
	windup = d.get("windup", 0.6)
	rest = d.get("rest", 0.9)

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
	_clock = randf() * TAU
	_t = randf_range(0.2, rest)
	add_to_group("enemies")

func _distance_to_target() -> float:
	if not is_instance_valid(target):
		return INF
	var to := target.global_position - global_position
	to.y = 0.0
	return to.length()

func _physics_process(delta: float) -> void:
	_clock += delta
	_hurt = maxf(_hurt - delta, 0.0)
	match _state:
		"rest":
			_rest(delta)
		"windup":
			_wind(delta)
		"jump":
			_jump(delta)
		"land":
			_land(delta)
	var k := clampf(_hurt / 0.22, 0.0, 1.0)
	_material.set_shader_parameter("tint", Color(1, 1, 1) * (1.0 + 2.0 * k))

func _rest(delta: float) -> void:
	velocity = _knock
	_knock = _knock.move_toward(Vector3.ZERO, 30.0 * delta)
	move_and_slide()
	global_position.y = 0.0
	var breathe := sin(_clock * 4.0) * 0.04
	_visual.scale = Vector3(1.0 + breathe, 1.0 - breathe, 1.0 + breathe)
	_t -= delta
	var dist := _distance_to_target()
	if _t <= 0.0 and dist < 22.0:
		_begin_windup()

func _begin_windup() -> void:
	var here := Vector2(global_position.x, global_position.z)
	var there := Vector2(target.global_position.x, target.global_position.z)
	var aim := EnemyAI.jump_target(here, there, hop_range)
	# si hay un muro en el camino, el salto se queda corto
	var motion := Vector3(aim.x - here.x, 0, aim.y - here.y)
	# Los obstaculos se saltan por encima: solo hay que caer en un sitio libre.
	_blocked = move_and_collide(motion, true) != null
	motion = _free_landing(motion)
	_from = global_position
	_to = _from + motion
	_to.y = 0.0
	_state = "windup"
	_t = 0.0
	_marker = LandingMarker.new()
	get_parent().add_child(_marker)
	_marker.global_position = _to + Vector3(0, 0.05, 0)
	_visual.rotation.y = atan2(motion.x, motion.z)

## Acorta el salto hasta un punto donde no haya nada solido (un arbol, una roca).
func _free_landing(motion: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 0.5
	q.shape = sh
	q.collision_mask = 1
	q.exclude = [get_rid()]
	for i in 12:
		var m := motion * (1.0 - i * 0.08)
		q.transform = Transform3D(Basis.IDENTITY, global_position + m + Vector3(0, 0.7, 0))
		if space.intersect_shape(q, 1).is_empty():
			return m
	return motion * 0.2

func _wind(delta: float) -> void:
	_t += delta
	var p := clampf(_t / windup, 0.0, 1.0)
	_visual.scale = Vector3(1.0 + 0.25 * p, 1.0 - 0.4 * p, 1.0 + 0.25 * p)   # se agacha
	if is_instance_valid(_marker):
		_marker.progress = p * 0.7
	if p >= 1.0:
		_state = "jump"
		_t = 0.0
		collision_mask = 0   # en el aire pasa por encima de arboles y rocas

func _jump(delta: float) -> void:
	_t += delta
	var p := clampf(_t / JUMP_TIME, 0.0, 1.0)
	var flat := _from.lerp(_to, p)
	global_position = Vector3(flat.x, EnemyAI.jump_height(p, EnemyAI.jump_peak(_blocked)), flat.z)
	_visual.scale = Vector3(0.85, 1.25, 0.85)   # estirado en el aire
	if is_instance_valid(_marker):
		_marker.progress = 0.7 + 0.3 * p
	if p >= 1.0:
		global_position = Vector3(_to.x, 0.0, _to.z)
		collision_mask = 1
		_state = "land"
		_t = 0.0
		Fx3D.burst(get_parent(), global_position + Vector3(0, 0.1, 0), "puff", 1.2)
		Fx3D.burst(get_parent(), global_position + Vector3(0, 0.1, 0), "slime", 0.8)
		if is_instance_valid(_marker):
			_marker.queue_free()
		if is_instance_valid(target) and target.has_method("take_hit"):
			var d := Vector2(target.global_position.x - _to.x, target.global_position.z - _to.z).length()
			if d <= HIT_RADIUS:
				target.take_hit(damage, global_position)

func _land(delta: float) -> void:
	_t += delta
	var p := clampf(_t / LAND_TIME, 0.0, 1.0)
	_visual.scale = Vector3(1.0 + 0.35 * (1.0 - p), 1.0 - 0.45 * (1.0 - p), 1.0 + 0.35 * (1.0 - p))
	if p >= 1.0:
		_state = "rest"
		_t = rest * randf_range(0.8, 1.3)

func _exit_tree() -> void:
	if is_instance_valid(_marker):
		_marker.queue_free()

func take_damage(amount: int, from: Vector3) -> void:
	if hp <= 0:
		return
	hp -= amount
	_hurt = 0.22
	if _state == "windup":
		_state = "rest"   # el golpe lo interrumpe
		_t = rest * 0.6
		if is_instance_valid(_marker):
			_marker.queue_free()
	if _state == "rest" or _state == "land":
		var away := position - from
		away.y = 0.0
		_knock = away.normalized() * 6.0
	Fx3D.burst(get_parent(), global_position + Vector3(0, 0.7, 0), "slime", 0.6)
	if hp <= 0:
		var item := ""
		if drop != "" and randf() < DROP_CHANCE:
			item = drop
		remove_from_group("enemies")
		if is_instance_valid(_marker):
			_marker.queue_free()
		Fx3D.burst(get_parent(), global_position + Vector3(0, 0.6, 0), "puff", 1.5)
		Fx3D.burst(get_parent(), global_position + Vector3(0, 0.6, 0), "slime", 1.6)
		died.emit(position, item)
		queue_free()
