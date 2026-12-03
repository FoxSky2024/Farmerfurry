extends Node3D
## Lluvia: gotas que caen y, al llegar al suelo, salpican (gotitas que saltan) y dibujan ondas.
## `set_amount` (0..1) cambia con suavidad: la transparencia sube y baja de forma continua y la
## cantidad de particulas solo cambia en escalones, para que empezar y terminar de llover no sea brusco.

const Fx3D = preload("res://scripts/gfx/fx3d.gd")

var follow: Node3D
var _drops: CPUParticles3D
var _splash: CPUParticles3D
var _ripples: CPUParticles3D
var _drop_mat: StandardMaterial3D
var _splash_mat: StandardMaterial3D
var _ripple_mat: StandardMaterial3D
var _tier := -1

func _ready() -> void:
	_drop_mat = _material(Color(0.72, 0.82, 0.98, 0.75))
	_drops = _emitter(BoxMesh.new(), _drop_mat)
	(_drops.mesh as BoxMesh).size = Vector3(0.03, 0.8, 0.03)
	_drops.lifetime = 0.75
	_drops.lifetime_randomness = 0.2
	_drops.emission_box_extents = Vector3(15, 0.1, 11)
	_drops.direction = Vector3(0.12, -1, 0)
	_drops.spread = 2.0
	_drops.initial_velocity_min = 17.0
	_drops.initial_velocity_max = 20.0
	_drops.gravity = Vector3(0, -8, 0)
	_drops.preprocess = 0.75
	add_child(_drops)

	# Salpicadura: gotitas que rebotan hacia arriba al tocar el suelo.
	_splash_mat = _material(Color(0.85, 0.92, 1.0, 0.8))
	_splash = _emitter(BoxMesh.new(), _splash_mat)
	(_splash.mesh as BoxMesh).size = Vector3(0.06, 0.06, 0.06)
	_splash.lifetime = 0.34
	_splash.emission_box_extents = Vector3(13, 0.02, 9)
	_splash.direction = Vector3.UP
	_splash.spread = 55.0
	_splash.initial_velocity_min = 0.8
	_splash.initial_velocity_max = 2.0
	_splash.gravity = Vector3(0, -9, 0)
	_splash.preprocess = 0.34
	add_child(_splash)

	# Ondas: anillos planos que se abren y se desvanecen sobre el suelo.
	_ripple_mat = _material(Color(0.85, 0.92, 1.0, 0.55))
	var quad := QuadMesh.new()
	quad.orientation = PlaneMesh.FACE_Y
	quad.size = Vector2(0.5, 0.5)
	_ripples = _emitter(quad, _ripple_mat)
	_ripples.lifetime = 0.55
	_ripples.emission_box_extents = Vector3(13, 0.02, 9)
	_ripples.direction = Vector3.UP
	_ripples.spread = 0.0
	_ripples.initial_velocity_min = 0.0
	_ripples.initial_velocity_max = 0.0
	_ripples.gravity = Vector3.ZERO
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.15))
	grow.add_point(Vector2(1, 1.0))
	_ripples.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	_ripples.color_ramp = fade
	_ripples.preprocess = 0.55
	add_child(_ripples)
	set_amount(0.0)

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.disable_fog = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _emitter(mesh: Mesh, mat: StandardMaterial3D) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emitting = false
	mesh.material = mat
	p.mesh = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

func set_amount(a: float) -> void:
	a = clampf(a, 0.0, 1.0)
	var on := a > 0.02
	_drops.emitting = on
	_splash.emitting = on
	_ripples.emitting = on
	# Transparencia continua: la llovizna se ve tenue y el aguacero opaco.
	var fade := 0.25 + 0.75 * a
	_drop_mat.albedo_color.a = 0.75 * fade
	_splash_mat.albedo_color.a = 0.8 * fade
	_ripple_mat.albedo_color.a = 0.55 * fade
	# Cantidad en tres escalones (cambiar la cantidad reinicia el emisor).
	var tier := 0 if a < 0.3 else (1 if a < 0.7 else 2)
	if tier != _tier:
		_tier = tier
		var q := Fx3D.quality()
		_drops.amount = maxi(int([160, 360, 640][tier] * q), 20)
		_splash.amount = maxi(int([60, 130, 230][tier] * q), 10)
		_ripples.amount = maxi(int([30, 70, 120][tier] * q), 8)

func _process(_delta: float) -> void:
	if follow != null and is_instance_valid(follow):
		var f := follow.global_position
		global_position = f + Vector3(0, 14, 0)
		_splash.global_position = Vector3(f.x, 0.1, f.z)
		_ripples.global_position = Vector3(f.x, 0.09, f.z)
