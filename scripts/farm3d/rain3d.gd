extends Node3D
## Lluvia: una nube de gotas que sigue al jugador. `set_amount` (0..1) decide cuantas caen.

var follow: Node3D
var _p: CPUParticles3D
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

func set_amount(a: float) -> void:
	_p.emitting = a > 0.02
	if absf(a - _last) > 0.08:
		_last = a
		_p.amount = int(120 + 520 * clampf(a, 0.0, 1.0))

func _process(_delta: float) -> void:
	if follow != null and is_instance_valid(follow):
		global_position = follow.global_position + Vector3(0, 14, 0)
