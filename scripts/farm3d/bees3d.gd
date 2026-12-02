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
