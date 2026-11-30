extends Node3D
## Recurso en el suelo; gira y flota. Se recoge al pasar cerca (si cabe en la mochila).

const Models = preload("res://scripts/gfx/models.gd")

var item := "wood"
var _mesh: MeshInstance3D
var _t := 0.0

func _ready() -> void:
	_mesh = Models.node(Models.pickup(item))
	_mesh.scale = Vector3.ONE * 1.6
	add_child(_mesh)
	_t = randf() * TAU
	add_to_group("pickups")

func _process(delta: float) -> void:
	_t += delta
	_mesh.rotation.y = _t * 2.0
	_mesh.position.y = 0.25 + sin(_t * 3.0) * 0.1
