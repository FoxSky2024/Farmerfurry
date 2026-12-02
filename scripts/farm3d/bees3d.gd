extends Node3D
## Un enjambre de abejas diminutas que zumba alrededor de un panal.

var _bees: Array[MeshInstance3D] = []
var _t := 0.0

func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.07, 0.05, 0.1)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffd23a")
	mat.disable_fog = true
	mesh.material = mat
	var pollen := CPUParticles3D.new()
	pollen.amount = 10
	pollen.lifetime = 2.2
	pollen.local_coords = false
	pollen.position = Vector3(0, 0.9, 0)
	pollen.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	pollen.emission_sphere_radius = 0.7
	pollen.direction = Vector3.UP
	pollen.spread = 120.0
	pollen.initial_velocity_min = 0.1
	pollen.initial_velocity_max = 0.35
	pollen.gravity = Vector3.ZERO
	var pm := QuadMesh.new()
	pm.size = Vector2(0.06, 0.06)
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	pmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.albedo_color = Color(1.0, 0.85, 0.35, 0.8)
	pmat.disable_fog = true
	pm.material = pmat
	pollen.mesh = pm
	pollen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pollen)
	for i in 5:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_bees.append(m)

func _process(delta: float) -> void:
	_t += delta
	for i in _bees.size():
		var a := _t * (1.6 + i * 0.35) + i * 1.3
		_bees[i].position = Vector3(cos(a) * (0.6 + 0.12 * i), 0.7 + sin(a * 2.1 + i) * 0.25, sin(a * 1.2) * (0.6 + 0.1 * i))
		_bees[i].rotation.y = -a
