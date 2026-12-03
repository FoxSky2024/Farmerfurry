extends Node3D
## Abejas de un panal: salen a buscar flores cercanas, liban un rato y vuelven al panal.
## `flowers` son posiciones del mundo; `honey_ready` enciende un brillo ambar sobre el panal.

const Fx3D = preload("res://scripts/gfx/fx3d.gd")

const SPEED := 3.2
const RANGE := 13.0

var flowers: Array = []
var honey_ready := false : set = _set_honey_ready

var _bees: Array = []        # {node, state, wait, target, t}
var _glow: CPUParticles3D
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.08, 0.06, 0.12)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffd23a")
	mat.disable_fog = true
	mesh.material = mat
	for i in 5:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
		_bees.append({"node": m, "state": "inside", "wait": _rng.randf_range(0.5, 6.0), "target": Vector3.ZERO, "t": 0.0})
	_glow = CPUParticles3D.new()
	_glow.amount = maxi(int(8 * Fx3D.quality()), 3)
	_glow.lifetime = 2.6
	_glow.local_coords = false
	_glow.position = Vector3(0, 0.7, 0)
	_glow.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_glow.emission_sphere_radius = 0.5
	_glow.direction = Vector3.UP
	_glow.spread = 30.0
	_glow.initial_velocity_min = 0.2
	_glow.initial_velocity_max = 0.5
	_glow.gravity = Vector3.ZERO
	var q := QuadMesh.new()
	q.size = Vector2(0.14, 0.14)
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color = Color(1.0, 0.72, 0.18, 0.85)
	gm.disable_fog = true
	q.material = gm
	_glow.mesh = q
	_glow.emitting = honey_ready
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_glow)

func _set_honey_ready(v: bool) -> void:
	honey_ready = v
	if _glow != null:
		_glow.emitting = v

func _pick_flower() -> Vector3:
	var near: Array = []
	for f in flowers:
		if f.distance_to(global_position) <= RANGE:
			near.append(f)
	if near.is_empty():
		var a := _rng.randf() * TAU
		return global_position + Vector3(cos(a) * 3.0, 0.5, sin(a) * 3.0)
	return near[_rng.randi() % near.size()] + Vector3(0, 0.35, 0)

func _process(delta: float) -> void:
	var home := global_position + Vector3(0, 0.7, 0)
	for b in _bees:
		var n: MeshInstance3D = b["node"]
		match b["state"]:
			"inside":
				b["wait"] -= delta
				if b["wait"] <= 0.0:
					b["state"] = "out"
					b["target"] = _pick_flower()
					n.visible = true
					n.global_position = home
			"out":
				if _fly(b, b["target"], delta):
					b["state"] = "gather"
					b["t"] = _rng.randf_range(1.2, 2.4)
					Fx3D.burst(get_tree().current_scene if get_tree().current_scene != null else self, b["target"], "harvest", 0.25)
			"gather":
				b["t"] -= delta
				n.global_position = b["target"] + Vector3(sin(b["t"] * 9.0) * 0.08, cos(b["t"] * 7.0) * 0.05, 0)
				if b["t"] <= 0.0:
					b["state"] = "home"
			"home":
				if _fly(b, home, delta):
					b["state"] = "inside"
					b["wait"] = _rng.randf_range(2.0, 7.0)
					n.visible = false

## Vuela hacia `dest` con un zumbido ondulante. true al llegar.
func _fly(b: Dictionary, dest: Vector3, delta: float) -> bool:
	var n: MeshInstance3D = b["node"]
	var to := dest - n.global_position
	if to.length() < 0.15:
		return true
	b["t"] += delta
	var wob := Vector3(sin(b["t"] * 11.0), cos(b["t"] * 8.0), sin(b["t"] * 9.0 + 1.0)) * 0.35 * delta * SPEED
	n.global_position += to.normalized() * minf(SPEED * delta, to.length()) + wob
	n.rotation.y = atan2(to.x, to.z)
	return false
