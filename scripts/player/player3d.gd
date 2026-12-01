extends CharacterBody3D
## El gato en 3D. Se mueve en el plano XZ (las acciones move_* van a x y z) y, en los campos,
## dispara la escopeta: dos tiros y luego 3 s de recarga automatica (cartuchos infinitos).

const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const ShotgunLogic = preload("res://scripts/combat/shotgun.gd")

signal shot(origin: Vector3, directions: Array)
signal hurt(hp: int)
signal died
signal ammo_changed(loaded: int, reload_left: float)
signal message(text: String)

const SPEED := 5.5
const MAX_HP := 5
const FIRE_COOLDOWN := 0.3
const RECOIL := 4.5

var facing := Vector2(1, 0)       # (x, z)
var hp := MAX_HP
var combat_enabled := false
var shotgun_level := 1
var ammo := ShotgunLogic.CAPACITY
var enemy_positions: Callable = func() -> Array[Vector2]: return []

var visual: MeshInstance3D
var lamp_on := false
var _lamp_light: OmniLight3D
var _lamp_flame: MeshInstance3D
var _muzzle: MeshInstance3D
var _material: ShaderMaterial
var _fire_cd := 0.0
var _reload_t := 0.0
var _invuln := 0.0
var _flash := 0.0
var _push := Vector3.ZERO
var _t := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.6
	col.shape = shape
	col.position = Vector3(0, 0.8, 0)
	add_child(col)
	visual = Models.node(Models.cat(), "white", Color.WHITE, false)
	add_child(visual)
	_material = visual.mesh.surface_get_material(0)
	var m := LowPoly.new()
	m.add_pyramid(Vector3(0.3, 0.7, 0.3), Vector3.ZERO, Color("ffd34a"))
	_muzzle = MeshInstance3D.new()
	_muzzle.mesh = m.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"emission": 1.0}))
	_muzzle.rotation_degrees = Vector3(90, 0, 0)
	_muzzle.position = Vector3(0.68, 0.79, 1.05)
	_muzzle.visible = false
	visual.add_child(_muzzle)
	# Lampara de aceite en la mano izquierda: luz calida que parpadea.
	var lantern := Models.node(Models.lantern(), "white", Color.WHITE)
	lantern.position = Vector3(-0.68, 0.45, 0.12)
	visual.add_child(lantern)
	_lamp_flame = Models.glow_node(Models.flame())
	_lamp_flame.position = Vector3(-0.68, 0.49, 0.12)
	_lamp_flame.visible = false
	visual.add_child(_lamp_flame)
	_lamp_light = OmniLight3D.new()
	_lamp_light.light_color = Color(1.0, 0.72, 0.4)
	_lamp_light.omni_range = 14.0
	_lamp_light.light_energy = 0.0
	_lamp_light.shadow_enabled = false
	_lamp_light.position = Vector3(0, 1.4, 0.4)
	add_child(_lamp_light)
	add_to_group("player")

func enable_combat(level: int) -> void:
	combat_enabled = true
	shotgun_level = level
	ammo = ShotgunLogic.CAPACITY
	_reload_t = 0.0
	ammo_changed.emit(ammo, 0.0)

func reload_left() -> float:
	return _reload_t

func _physics_process(delta: float) -> void:
	_t += delta
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = Vector3(v.x, 0, v.y) * SPEED + _push
	_push = _push.move_toward(Vector3.ZERO, 22.0 * delta)
	var moving := v.length() > 0.05
	if moving:
		facing = v.normalized()
	move_and_slide()
	global_position.y = 0.0

	if Input.is_action_just_pressed("lamp"):
		lamp_on = not lamp_on
		_lamp_flame.visible = lamp_on
	_lamp_light.light_energy = (4.2 + sin(_t * 17.0) * 0.2 + sin(_t * 7.3) * 0.15) if lamp_on else 0.0
	_fire_cd = maxf(_fire_cd - delta, 0.0)
	_invuln = maxf(_invuln - delta, 0.0)
	_flash = maxf(_flash - delta, 0.0)
	var look := facing
	if combat_enabled:
		look = _aim_direction()
		_update_combat(delta)
	var yaw := atan2(look.x, look.y)
	visual.rotation.y = lerp_angle(visual.rotation.y, yaw, 1.0 - exp(-16.0 * delta))
	visual.position.y = absf(sin(_t * 11.0)) * 0.09 if moving else sin(_t * 2.5) * 0.015
	visual.scale = Vector3.ONE * (1.0 + (0.05 * sin(_t * 11.0) if moving else 0.0))
	_muzzle.visible = _flash > 0.0
	var hit_t := maxf(_invuln - 0.85, 0.0) / 0.15
	_material.set_shader_parameter("tint", Color(1, 1, 1) * (1.0 + 2.0 * hit_t))
	visual.visible = not (_invuln > 0.0 and _invuln < 0.85 and int(_invuln * 14.0) % 2 == 0)

func _update_combat(delta: float) -> void:
	if _reload_t > 0.0:
		_reload_t -= delta
		if _reload_t <= 0.0:
			_reload_t = 0.0
			ammo = ShotgunLogic.refilled(ShotgunLogic.CAPACITY)
		ammo_changed.emit(ammo, _reload_t)
		return
	if Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
		_try_shoot(_aim_direction())

func _aim_direction() -> Vector2:
	var targets: Array[Vector2] = enemy_positions.call()
	return ShotgunLogic.aim_assist(Vector2(global_position.x, global_position.z), facing, targets,
		ShotgunLogic.AIM_CONE_DEG, ShotgunLogic.AIM_RANGE)

func _try_shoot(aim: Vector2) -> void:
	var r := ShotgunLogic.try_fire(ammo)
	if not r["fired"]:
		return
	ammo = r["ammo"]
	_fire_cd = FIRE_COOLDOWN
	_flash = 0.1
	_push -= Vector3(aim.x, 0, aim.y) * RECOIL
	var dirs := ShotgunLogic.pellet_directions(aim, ShotgunLogic.pellets_for_level(shotgun_level), ShotgunLogic.SPREAD_DEG, _rng)
	shot.emit(global_position + Vector3(0, 1.0, 0) + Vector3(aim.x, 0, aim.y) * 1.1, dirs)
	if ammo <= 0:
		_reload_t = ShotgunLogic.RELOAD_TIME
		message.emit("Recargando...")
	ammo_changed.emit(ammo, _reload_t)

func take_hit(damage: int, from: Vector3) -> void:
	if _invuln > 0.0 or hp <= 0:
		return
	hp = maxi(hp - damage, 0)
	_invuln = 1.0
	var away := global_position - from
	away.y = 0.0
	_push = away.normalized() * 8.0
	hurt.emit(hp)
	if hp <= 0:
		died.emit()
		set_physics_process(false)
