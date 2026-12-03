extends Node3D
## Mariposas pequenas que revolotean cerca del jugador. Se esconden cuando llueve.

const Fx3D = preload("res://scripts/gfx/fx3d.gd")

const COLORS := [Color("f2c744"), Color("e4739a"), Color("8ab4f0"), Color("f4f0e6"), Color("e8873a")]

var follow: Node3D
var hidden_in_rain := false : set = _set_hidden

var _flies: Array = []
var _rng := RandomNumberGenerator.new()
var _t := 0.0

func _ready() -> void:
	_rng.randomize()
	var count := maxi(int(10 * Fx3D.quality()), 3)
	for i in count:
		_flies.append(_make(COLORS[i % COLORS.size()]))

func _make(color: Color) -> Dictionary:
	var root := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_fog = true
	var wing := QuadMesh.new()
	wing.size = Vector2(0.2, 0.16)
	wing.orientation = PlaneMesh.FACE_Y
	wing.material = mat
	var pivots: Array = []
	for side in [-1.0, 1.0]:
		var pivot := Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = wing
		mi.position = Vector3(side * 0.1, 0, 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(mi)
		root.add_child(pivot)
		pivots.append(pivot)
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.04, 0.04, 0.14)
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.albedo_color = Color("2a2024")
	bm.material = bmat
	body.mesh = bm
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(body)
	add_child(root)
	root.top_level = true
	root.global_position = Vector3(_rng.randf_range(-6, 6), 1.2, _rng.randf_range(-5, 5))
	return {"node": root, "wings": pivots, "target": root.global_position, "phase": _rng.randf() * TAU,
		"speed": _rng.randf_range(0.8, 1.6)}

func _set_hidden(v: bool) -> void:
	hidden_in_rain = v
	for f in _flies:
		f["node"].visible = not v

func _process(delta: float) -> void:
	_t += delta
	var center := Vector3.ZERO
	if follow != null and is_instance_valid(follow):
		center = follow.global_position
	for f in _flies:
		var n: Node3D = f["node"]
		var to: Vector3 = f["target"] - n.global_position
		if to.length() < 0.4 or n.global_position.distance_to(center) > 16.0:
			f["target"] = center + Vector3(_rng.randf_range(-9, 9), _rng.randf_range(0.7, 1.9), _rng.randf_range(-7, 7))
			to = f["target"] - n.global_position
		var dir := to.normalized()
		n.global_position += dir * f["speed"] * delta + Vector3(0, sin(_t * 3.0 + f["phase"]) * 0.4 * delta, 0)
		n.rotation.y = lerp_angle(n.rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-4.0 * delta))
		var flap := sin((_t + f["phase"]) * 18.0) * 0.9
		f["wings"][0].rotation.z = flap
		f["wings"][1].rotation.z = -flap
