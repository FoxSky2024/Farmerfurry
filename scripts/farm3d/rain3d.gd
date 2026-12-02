extends Node3D
## Lluvia: una nube de gotas que sigue al jugador. `set_amount` (0..1) decide cuantas caen.

var follow: Node3D
var _p: CPUParticles3D
var _splash: CPUParticles3D
var _last := -1.0

func _ready() -> void:
	_p = CPUParticles3D.new()
	_p.amount = 600
	_p.lifetime = 0.75
	_p.lifetime_randomness = 0.2
	_p.local_coords = false
	_p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_p.emission_box_extents = Vector3(15, 0.1, 11)
	_p.direction = Vector3(0.12, -1, 0)
	_p.spread = 2.0
	_p.initial_velocity_min = 17.0
	_p.initial_velocity_max = 20.0
	_p.gravity = Vector3(0, -8, 0)
	_p.emitting = false
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.03, 0.8, 0.03)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.72, 0.82, 0.98, 0.75)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.disable_fog = true
	mesh.material = mat
	_p.mesh = mesh
	_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_p)
	_splash = CPUParticles3D.new()
	_splash.amount = 140
	_splash.lifetime = 0.28
	_splash.local_coords = false
	_splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_splash.emission_box_extents = Vector3(13, 0.02, 9)
	_splash.direction = Vector3.UP
	_splash.spread = 60.0
	_splash.initial_velocity_min = 0.6
	_splash.initial_velocity_max = 1.4
	_splash.gravity = Vector3(0, -7, 0)
	_splash.emitting = false
	var sm := BoxMesh.new()
	sm.size = Vector3(0.05, 0.05, 0.05)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.albedo_color = Color(0.8, 0.88, 1.0, 0.6)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.disable_fog = true
	sm.material = smat
	_splash.mesh = sm
	_splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_splash)

func set_amount(a: float) -> void:
	_p.emitting = a > 0.02
	_splash.emitting = a > 0.02
	_splash.amount = int(30 + 110 * clampf(a, 0.0, 1.0))
	if absf(a - _last) > 0.08:
		_last = a
		_p.amount = int(120 + 520 * clampf(a, 0.0, 1.0))

func _process(_delta: float) -> void:
	if follow != null and is_instance_valid(follow):
		global_position = follow.global_position + Vector3(0, 14, 0)
		_splash.global_position = Vector3(follow.global_position.x, 0.08, follow.global_position.z)
