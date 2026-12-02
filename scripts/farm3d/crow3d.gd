extends Node3D
## Cuervo: llega volando, se posa sobre un cultivo maduro y se lo come tras unos segundos.
## Huye si el jugador se acerca; muere de un perdigon (grupo "enemies").

const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")

signal ate(index: int)
signal scared

const EAT_TIME := 5.0
const FLY_SPEED := 5.0
const SCARE_RADIUS := 3.2

var alive := true
var plot_index := -1
var spot := Vector3.ZERO
var home := Vector3.ZERO
var is_ripe: Callable
var _state := "arrive"   # arrive, eat, flee
var _t := 0.0
var _hp := 1
var _body: Node3D

func setup(target_pos: Vector3, index: int, from: Vector3) -> void:
	spot = target_pos + Vector3(0, 0.35, 0)
	plot_index = index
	home = from

func _ready() -> void:
	add_to_group("enemies")
	var b := LowPoly.new()
	var c := Color("15151a")
	b.add_box(Vector3(0.3, 0.26, 0.55), Vector3(0, 0.2, 0), c)
	b.add_box(Vector3(0.2, 0.2, 0.2), Vector3(0, 0.34, 0.32), c)
	b.add_pyramid(Vector3(0.08, 0.08, 0.2), Vector3(0, 0.32, 0.52), Color("b8a24a"))
	b.add_box(Vector3(0.9, 0.04, 0.3), Vector3(0, 0.3, -0.02), Color("1f1f26"))
	b.add_box(Vector3(0.14, 0.04, 0.3), Vector3(0, 0.18, -0.4), c)
	_body = Models.node(b)
	add_child(_body)

func take_damage(_amount: int, _from: Vector3) -> void:
	if not alive:
		return
	alive = false
	Fx3D.burst(get_parent(), global_position + Vector3(0, 0.3, 0), "feather", 1.5)
	scared.emit()
	queue_free()

func _process(delta: float) -> void:
	_t += delta
	_body.position.y = sin(_t * 12.0) * 0.06 if _state != "eat" else 0.0
	match _state:
		"arrive":
			_move_to(spot, delta)
			if global_position.distance_to(spot) < 0.15:
				_state = "eat"
				_t = 0.0
		"eat":
			_body.rotation.x = sin(_t * 7.0) * 0.25   # picotea
			if is_ripe.is_valid() and not is_ripe.call(plot_index):
				_flee()
			elif _t >= EAT_TIME:
				ate.emit(plot_index)
				_flee()
			elif _player_near():
				_flee()
				scared.emit()
		"flee":
			_move_to(home + Vector3(0, 8, 0), delta)
			if global_position.distance_to(home) < 9.0 and _t > 1.0 and global_position.y > 6.0:
				queue_free()

func _flee() -> void:
	_state = "flee"
	_t = 0.0
	_body.rotation.x = 0.0

func _player_near() -> bool:
	var p := get_tree().get_first_node_in_group("player")
	return p != null and Vector2(p.global_position.x, p.global_position.z).distance_to(Vector2(global_position.x, global_position.z)) < SCARE_RADIUS

func _move_to(dest: Vector3, delta: float) -> void:
	var d := dest - global_position
	if d.length() > 0.05:
		look_at(global_position + Vector3(d.x, 0, d.z) + Vector3(0.0001, 0, 0), Vector3.UP)
		global_position += d.normalized() * minf(FLY_SPEED * delta, d.length())
