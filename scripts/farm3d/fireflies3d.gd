extends Node3D
## Luciernagas: puntos de luz verde-amarilla que flotan alrededor del jugador (la granja es de noche).

var follow: Node3D
var _p: CPUParticles3D

func _ready() -> void:
	_p = CPUParticles3D.new()
	_p.amount = 36
	_p.lifetime = 5.0
	_p.lifetime_randomness = 0.5
	_p.local_coords = false
	_p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_p.emission_box_extents = Vector3(11, 1.0, 8)
	_p.direction = Vector3(0, 1, 0)
	_p.spread = 180.0
	_p.initial_velocity_min = 0.15
	_p.initial_velocity_max = 0.5
	_p.gravity = Vector3.ZERO
	_p.scale_amount_min = 0.7
	_p.scale_amount_max = 1.3
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0))
	curve.add_point(Vector2(0.3, 1))
	curve.add_point(Vector2(0.6, 0.2))
	curve.add_point(Vector2(0.8, 1))
	curve.add_point(Vector2(1, 0))
	_p.scale_amount_curve = curve
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.09, 0.09, 0.09)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.85, 1.0, 0.35)
	mat.disable_fog = true
	mesh.material = mat
	_p.mesh = mesh
	_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_p)

func _process(_delta: float) -> void:
	if follow != null and is_instance_valid(follow):
		global_position = follow.global_position + Vector3(0, 0.9, 0)
