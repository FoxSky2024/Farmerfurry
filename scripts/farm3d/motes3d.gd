extends Node3D
## Polvo y polen dorado flotando en la luz del atardecer, y (si `leaves`) hojas que caen girando.

var follow: Node3D
var leaves := false

func _ready() -> void:
	add_child(_dust())
	if leaves:
		add_child(_leaves())

func _dust() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 70
	p.lifetime = 7.0
	p.lifetime_randomness = 0.5
	p.preprocess = 7.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(13, 2.2, 10)
	p.direction = Vector3(1, 0.2, 0.3)
	p.spread = 60.0
	p.initial_velocity_min = 0.15
	p.initial_velocity_max = 0.45
	p.gravity = Vector3(0, -0.02, 0)
	var curve := Curve.new()
	for pt in [[0.0, 0.0], [0.2, 1.0], [0.8, 1.0], [1.0, 0.0]]:
		curve.add_point(Vector2(pt[0], pt[1]))
	p.scale_amount_curve = curve
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.055, 0.055)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.78, 0.45, 0.65)
	mat.disable_fog = true
	mesh.material = mat
	p.mesh = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

func _leaves() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 26
	p.lifetime = 6.0
	p.lifetime_randomness = 0.4
	p.preprocess = 6.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(12, 0.3, 9)
	p.direction = Vector3(0.7, -1, 0.2)
	p.spread = 25.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.2
	p.gravity = Vector3(0, -0.15, 0)
	p.angular_velocity_min = -300.0
	p.angular_velocity_max = 300.0
	p.damping_min = 0.4
	p.damping_max = 0.9
	p.color_ramp = _leaf_colors()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.16, 0.12)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material = mat
	p.mesh = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position.y = 5.0
	return p

func _leaf_colors() -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color("c8742a"))
	g.set_color(1, Color("9fae3a"))
	return g

func _process(_delta: float) -> void:
	if follow != null and is_instance_valid(follow):
		global_position = follow.global_position + Vector3(0, 1.4, 0)
