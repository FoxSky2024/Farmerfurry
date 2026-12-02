extends Node3D
## Luciernagas: dos capas de luz verde-amarilla que laten y derivan alrededor del jugador:
## un nucleo pequeno y brillante y un halo grande y tenue (mezcla aditiva).

var follow: Node3D

func _ready() -> void:
	add_child(_layer(34, 0.085, 0.95, Color(0.95, 1.0, 0.45), 5.5))
	add_child(_layer(34, 0.3, 0.22, Color(0.75, 1.0, 0.35), 5.5))

func _layer(amount: int, size: float, alpha: float, color: Color, life: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.lifetime_randomness = 0.4
	p.local_coords = false
	p.preprocess = life
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(11, 1.1, 8)
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.12
	p.initial_velocity_max = 0.55
	p.gravity = Vector3(0.05, 0.02, 0)
	p.damping_min = 0.15
	p.damping_max = 0.3
	var curve := Curve.new()   # late dos veces por vida
	for pt in [[0.0, 0.0], [0.15, 1.0], [0.3, 0.15], [0.5, 1.0], [0.68, 0.2], [0.85, 1.0], [1.0, 0.0]]:
		curve.add_point(Vector2(pt[0], pt[1]))
	p.scale_amount_curve = curve
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(color.r, color.g, color.b, alpha)
	mat.disable_fog = true
	mesh.material = mat
	p.mesh = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

func _process(_delta: float) -> void:
	if follow != null and is_instance_valid(follow):
		global_position = follow.global_position + Vector3(0, 0.9, 0)
