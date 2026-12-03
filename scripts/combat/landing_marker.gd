extends Node3D
## Aviso de aterrizaje del slime: un circulo rojo con cruceta de punteria en el suelo.
## `progress` (0 a 1) cierra un anillo interior: cuando llega a 1, el slime cae.

var radius := 1.1
var _inner: MeshInstance3D
var _t := 0.0

func _ready() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.18, 0.16, 0.9)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.disable_fog = true
	mat.no_depth_test = true
	var fill := StandardMaterial3D.new()
	fill.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fill.albedo_color = Color(1.0, 0.18, 0.16, 0.22)
	fill.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fill.disable_fog = true
	# disco tenue
	var disc := CylinderMesh.new()
	disc.top_radius = radius
	disc.bottom_radius = radius
	disc.height = 0.01
	disc.radial_segments = 20
	disc.material = fill
	var d := MeshInstance3D.new()
	d.mesh = disc
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)
	# aro exterior hecho de segmentos
	for i in 16:
		var a := i * TAU / 16.0
		add_child(_bar(mat, Vector3(0.28, 0.02, 0.07), Vector3(cos(a), 0, sin(a)) * radius, -a + PI / 2.0))
	# cruceta
	add_child(_bar(mat, Vector3(radius * 1.4, 0.02, 0.06), Vector3.ZERO, 0.0))
	add_child(_bar(mat, Vector3(0.06, 0.02, radius * 1.4), Vector3.ZERO, 0.0))
	# anillo interior que se cierra
	var ring := CylinderMesh.new()
	ring.top_radius = radius
	ring.bottom_radius = radius
	ring.height = 0.015
	ring.radial_segments = 20
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.albedo_color = Color(1.0, 0.45, 0.35, 0.45)
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.disable_fog = true
	ring.material = rm
	_inner = MeshInstance3D.new()
	_inner.mesh = ring
	_inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_inner)
	progress = 0.0

var progress := 0.0 : set = _set_progress

func _set_progress(v: float) -> void:
	progress = clampf(v, 0.0, 1.0)
	if _inner != null:
		var s := lerpf(0.15, 1.0, progress)
		_inner.scale = Vector3(s, 1.0, s)

func _bar(mat: Material, size: Vector3, pos: Vector3, yaw: float) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	m.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = pos + Vector3(0, 0.02, 0)
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _process(delta: float) -> void:
	_t += delta
	rotation.y = _t * 0.8
