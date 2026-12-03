extends Node3D
## Perdigon: vuela en linea recta por el plano XZ, se detiene en obstaculos y al golpear.

const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

const SPEED := 32.0
const RANGE := 14.0
const HIT_RADIUS := 0.8

static var _mesh: ArrayMesh
static var _mesh_blue: ArrayMesh

var dir := Vector2.RIGHT
var blue := false           # bala azul (parry): mas dano
var damage := 1
var is_blocked: Callable = func(_p: Vector2) -> bool: return false
var _left := RANGE

func _ready() -> void:
	if _mesh == null:
		_mesh = Models.pellet().build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"emission": 1.0}))
		_mesh_blue = Models.pellet().build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color(0.35, 0.6, 1.0), {"emission": 1.0}))
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh_blue if blue else _mesh
	mi.scale = Vector3.ONE * 1.4
	add_child(mi)

func _process(delta: float) -> void:
	var from := Vector2(position.x, position.z)
	var step := dir * SPEED * minf(delta, 0.05)
	_left -= step.length()
	position += Vector3(step.x, 0, step.y)
	var to := Vector2(position.x, position.z)
	if _left <= 0.0 or _blocked_between(from, to):
		if _left > 0.0:
			Fx3D.burst(get_parent(), position, "spark", 0.4)
		queue_free()
		return
	# Barrido del segmento recorrido: a poca velocidad de cuadros no atraviesa enemigos.
	for e in get_tree().get_nodes_in_group("enemies"):
		var ep := Vector2(e.global_position.x, e.global_position.z)
		var closest := Geometry2D.get_closest_point_to_segment(ep, from, to)
		if ep.distance_to(closest) < HIT_RADIUS:
			e.take_damage(damage, global_position)
			queue_free()
			return

func _blocked_between(a: Vector2, b: Vector2) -> bool:
	var n := maxi(int(a.distance_to(b) / 0.5), 1)
	for i in range(1, n + 1):
		if is_blocked.call(a.lerp(b, float(i) / n)):
			return true
	return false
