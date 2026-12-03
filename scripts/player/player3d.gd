extends CharacterBody3D
## El gato en 3D. Se mueve en el plano XZ (las acciones move_* van a x y z) y, en los campos,
## dispara la escopeta: dos tiros y luego 3 s de recarga automatica (cartuchos infinitos).

const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const Parry = preload("res://scripts/player/parry.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const ShotgunLogic = preload("res://scripts/combat/shotgun.gd")

signal shot(origin: Vector3, directions: Array)
signal hurt(hp: int)
signal died
signal parried
signal blue_changed(count: int)
signal ammo_changed(loaded: int, reload_left: float)
signal message(text: String)

const SPEED := 5.5
const MAX_HP := 5
const FIRE_COOLDOWN := 0.3
const RECOIL := 13.0
const RETICLE_DIST := 6.5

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
var _parry_t := 0.0          # segundos que le quedan a la ventana del parry
var _parry_cd := 0.0
var blue_shells := 0
var last_shot_blue := false  # el ultimo disparo fue con bala azul (lo lee quien crea los perdigones)
var _shield: MeshInstance3D
var _flash := 0.0
var _push := Vector3.ZERO
var _kick := 0.0
var equipped := false
var gun: Node3D
var hands: Array[MeshInstance3D] = []
var tool_node: MeshInstance3D
var _tool_name := ""
var _tool_t := 0.0
var reticle: Node3D
var _ticks: Array[MeshInstance3D] = []
var _dust: CPUParticles3D
var _t := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_build_reticle()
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
	for hx in [Vector3(0.55, 0.65, 0.1)]:
		var h := Models.node(Models.hand(), "white", Color.WHITE)
		h.position = hx
		h.visible = false
		visual.add_child(h)
		hands.append(h)
	tool_node = MeshInstance3D.new()
	tool_node.position = Vector3(0.55, 0.65, 0.1)
	tool_node.visible = false
	visual.add_child(tool_node)
	gun = Models.node(Models.shotgun(), "white", Color.WHITE)
	gun.position = Vector3(0.55, 0.65, 0.12)
	gun.visible = false
	visual.add_child(gun)
	var m := LowPoly.new()
	m.add_pyramid(Vector3(0.3, 0.7, 0.3), Vector3.ZERO, Color("ffd34a"))
	_muzzle = MeshInstance3D.new()
	_muzzle.mesh = m.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"emission": 1.0}))
	_muzzle.rotation_degrees = Vector3(90, 0, 0)
	_muzzle.position = Vector3(0, -0.07, 1.0)
	_muzzle.visible = false
	gun.add_child(_muzzle)
	# Lampara de aceite en la mano izquierda: luz calida que parpadea.
	var lantern := Models.node(Models.lantern(), "white", Color.WHITE)
	lantern.position = Vector3(-0.55, 0.3, 0.12)
	visual.add_child(lantern)
	_lamp_flame = Models.glow_node(Models.flame())
	_lamp_flame.position = Vector3(-0.55, 0.34, 0.12)
	_lamp_flame.visible = false
	visual.add_child(_lamp_flame)
	_lamp_light = OmniLight3D.new()
	_lamp_light.light_color = Color(1.0, 0.72, 0.4)
	_lamp_light.omni_range = 8.0
	_lamp_light.omni_attenuation = 1.6
	_lamp_light.light_energy = 0.0
	_lamp_light.shadow_enabled = false
	_lamp_light.position = Vector3(0, 1.4, 0.4)
	add_child(_lamp_light)
	_dust = CPUParticles3D.new()
	_dust.amount = 14
	_dust.lifetime = 0.55
	_dust.local_coords = false
	_dust.position = Vector3(0, 0.05, 0)
	_dust.direction = Vector3.UP
	_dust.spread = 50.0
	_dust.initial_velocity_min = 0.2
	_dust.initial_velocity_max = 0.7
	_dust.gravity = Vector3(0, 0.4, 0)
	var dm := BoxMesh.new()
	dm.size = Vector3(0.12, 0.12, 0.12)
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.vertex_color_use_as_albedo = true
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.material = dmat
	_dust.mesh = dm
	var dg := Gradient.new()
	dg.set_color(0, Color(0.78, 0.66, 0.5, 0.55))
	dg.set_color(1, Color(0.78, 0.66, 0.5, 0.0))
	_dust.color_ramp = dg
	var dc := Curve.new()
	dc.add_point(Vector2(0, 0.6))
	dc.add_point(Vector2(1, 1.4))
	_dust.scale_amount_curve = dc
	_dust.emitting = false
	_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_dust)
	add_to_group("player")

## Cabeceo de la escopeta durante la recarga: la levanta y la bombea, y vuelve a reposo.
static func gun_pitch(left: float, total: float) -> float:
	var p := 1.0 - left / total
	if p <= 0.0 or p >= 1.0:
		return 0.0
	var arc := sin(PI * p)
	return -(1.1 * arc + 0.18 * sin(p * TAU * 3.0) * arc)

## Golpe de herramienta: un pequeno impulso hacia delante.
func punch(tool: String = "") -> void:
	if tool != "":
		_set_tool(tool)
	var tw := create_tween()
	tw.tween_property(visual, "position:z", 0.25, 0.06)
	tw.tween_property(visual, "position:z", 0.0, 0.12)

func _set_tool(name: String) -> void:
	if name != _tool_name:
		_tool_name = name
		tool_node.mesh = Models.node(Models.tool(name), "white", Color.WHITE).mesh
	_tool_t = 0.7
	_refresh_hands()

## La unica mano visible es la que sostiene algo: la escopeta o la herramienta en uso.
func _refresh_hands() -> void:
	tool_node.visible = _tool_t > 0.0 and not equipped
	for h in hands:
		h.visible = equipped or tool_node.visible

func toggle_gun() -> void:
	equipped = not equipped
	gun.visible = equipped
	_refresh_hands()
	if not equipped:
		_flash = 0.0

func _fire_input(pressed: bool) -> void:
	if not pressed:
		return
	if not equipped:
		toggle_gun()
		return
	if _fire_cd <= 0.0 and (_reload_t <= 0.0 or not Parry.spends_normal_ammo(blue_shells)):
		_try_shoot(_aim_direction())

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
	if _tool_t > 0.0:
		_tool_t -= delta
		if _tool_t <= 0.0:
			_refresh_hands()
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_parry_cd = maxf(_parry_cd - delta, 0.0)
	if Input.is_action_just_pressed("parry") and Parry.can_start(_parry_cd, _parry_t):
		_parry_t = Parry.WINDOW
		_parry_cd = Parry.COOLDOWN
	_parry_t = maxf(_parry_t - delta, 0.0)
	_update_shield()
	velocity = Vector3(v.x, 0, v.y) * SPEED + _push
	_push = _push.move_toward(Vector3.ZERO, 22.0 * delta)
	var moving := v.length() > 0.05
	if moving:
		facing = v.normalized()
	move_and_slide()
	_dust.emitting = Vector2(velocity.x, velocity.z).length() > 0.8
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
		if equipped:
			look = _aim_direction()
		if Input.is_action_just_pressed("equip"):
			toggle_gun()
		_update_combat(delta)
	_update_reticle(delta)
	var yaw := atan2(look.x, look.y)
	visual.rotation.y = lerp_angle(visual.rotation.y, yaw, 1.0 - exp(-16.0 * delta))
	visual.position.y = absf(sin(_t * 11.0)) * 0.09 if moving else sin(_t * 2.5) * 0.015
	visual.rotation.x = 0.0
	visual.scale = Vector3.ONE * (1.0 + (0.05 * sin(_t * 11.0) if moving else 0.0))
	_muzzle.visible = _flash > 0.0
	gun.rotation.x = (gun_pitch(_reload_t, ShotgunLogic.RELOAD_TIME) if _reload_t > 0.0 else 0.0) - _kick * 0.35
	var hit_t := maxf(_invuln - 0.85, 0.0) / 0.15
	_material.set_shader_parameter("tint", Color(1, 1, 1) * (1.0 + 2.0 * hit_t))
	visual.visible = not (_invuln > 0.0 and _invuln < 0.85 and int(_invuln * 14.0) % 2 == 0)

## La mira: cuatro marcas en el suelo hacia donde apunta la escopeta; se abren con cada disparo.
func _build_reticle() -> void:
	reticle = Node3D.new()
	reticle.top_level = true
	reticle.visible = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.disable_fog = true
	mat.no_depth_test = true
	mat.render_priority = 10
	for i in 4:
		var b := LowPoly.new()
		b.add_box(Vector3(0.05, 0.02, 0.16), Vector3.ZERO, Color("ffffff"))
		var m := MeshInstance3D.new()
		m.mesh = b.build(mat)
		m.rotation.y = i * PI / 2.0
		reticle.add_child(m)
		_ticks.append(m)
	var dot := LowPoly.new()
	dot.add_box(Vector3(0.06, 0.02, 0.06), Vector3.ZERO, Color("ffffff"))
	var dm := MeshInstance3D.new()
	dm.mesh = dot.build(mat)
	reticle.add_child(dm)
	add_child(reticle)

func _update_reticle(delta: float) -> void:
	reticle.visible = combat_enabled and equipped
	if not (combat_enabled and equipped):
		return
	_kick = maxf(_kick - delta * 3.0, 0.0)
	var a := _aim_direction()
	reticle.position = Vector3(global_position.x + a.x * RETICLE_DIST, 0.12, global_position.z + a.y * RETICLE_DIST)
	var open := 0.28 + 0.3 * _kick
	for t in _ticks:
		t.position = Vector3.ZERO
		t.position = (Vector3.FORWARD * open).rotated(Vector3.UP, t.rotation.y)
	reticle.rotation.y = 0.0

func _update_combat(delta: float) -> void:
	if _reload_t > 0.0:
		_reload_t -= delta
		if _reload_t <= 0.0:
			_reload_t = 0.0
			ammo = ShotgunLogic.refilled(ShotgunLogic.CAPACITY)
		ammo_changed.emit(ammo, _reload_t)
		return
	_fire_input(Input.is_action_pressed("shoot"))

func _aim_direction() -> Vector2:
	var targets: Array[Vector2] = enemy_positions.call()
	return ShotgunLogic.aim_assist(Vector2(global_position.x, global_position.z), facing, targets,
		ShotgunLogic.AIM_CONE_DEG, ShotgunLogic.AIM_RANGE)

func _try_shoot(aim: Vector2) -> void:
	var normal := Parry.spends_normal_ammo(blue_shells)
	if normal:
		var r := ShotgunLogic.try_fire(ammo)
		if not r["fired"]:
			return
		ammo = r["ammo"]
	_fire_cd = FIRE_COOLDOWN
	_flash = 0.1
	_push -= Vector3(aim.x, 0, aim.y) * RECOIL
	_kick = 1.0
	var blue := Parry.use_blue(blue_shells)
	last_shot_blue = blue["used"]
	if blue["used"]:
		blue_shells = blue["left"]
		blue_changed.emit(blue_shells)
	var dirs := ShotgunLogic.pellet_directions(aim, ShotgunLogic.pellets_for_level(shotgun_level), ShotgunLogic.SPREAD_DEG, _rng)
	var muzzle := global_position + Vector3(0, 1.0, 0) + Vector3(aim.x, 0, aim.y) * 1.1
	var flame := Vector3(aim.x, 0.1, aim.y)
	Fx3D.burst(get_parent(), muzzle, "blue_fire" if last_shot_blue else "fire", 1.0, flame)
	Fx3D.burst(get_parent(), muzzle, "smoke", 1.0, flame)
	shot.emit(muzzle, dirs)
	if normal and ammo <= 0:
		_reload_t = ShotgunLogic.RELOAD_TIME
		message.emit("Recargando...")
	ammo_changed.emit(ammo, _reload_t)

## Anillo de escudo mientras dura la ventana del parry.
func _update_shield() -> void:
	if _shield == null:
		# Anillo pixelado: una textura de 16 x 16 con filtro "nearest" sobre un plano en el suelo.
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var d := Vector2(x - 7.5, y - 7.5).length()
				if d <= 7.6 and d >= 5.4:
					img.set_pixel(x, y, Color(0.55, 0.78, 1.0, 0.9))
				elif d < 5.4:
					img.set_pixel(x, y, Color(0.4, 0.65, 1.0, 0.18))
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_texture = img_to_tex(img)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.disable_fog = true
		var quad := PlaneMesh.new()
		quad.size = Vector2.ONE
		quad.material = m
		_shield = MeshInstance3D.new()
		_shield.mesh = quad
		_shield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_shield.position.y = 0.12
		add_child(_shield)
	_shield.visible = _parry_t > 0.0
	if _parry_t > 0.0:
		var k := 1.0 - _parry_t / Parry.WINDOW
		_shield.scale = Vector3.ONE * lerpf(1.0, 1.7, k)

static func img_to_tex(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)

## Despierta de nuevo (tras ser derribado) en `pos`, con la vida llena.
func revive(pos: Vector3) -> void:
	hp = MAX_HP
	position = pos
	velocity = Vector3.ZERO
	_invuln = 2.0
	set_physics_process(true)
	hurt.emit(hp)

func take_hit(damage: int, from: Vector3) -> void:
	if _invuln > 0.0 or hp <= 0:
		return
	if Parry.active(_parry_t):
		_parry_t = 0.0
		_invuln = 0.5
		blue_shells = Parry.add_blue(blue_shells)
		blue_changed.emit(blue_shells)
		Fx3D.burst(get_parent(), global_position + Vector3(0, 1.0, 0), "blue_fire", 1.4)
		parried.emit()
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
