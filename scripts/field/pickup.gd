extends Node2D
## Recurso en el suelo; se recoge al pasar cerca (si cabe en la mochila).

const Sprites = preload("res://scripts/core/sprites.gd")
const Shadow = preload("res://scripts/fx/shadow.gd")

var item := "wood"
var _sprite: Sprite2D
var _t := 0.0

func _ready() -> void:
	var sh := Shadow.new()
	sh.radius = 5.0
	add_child(sh)
	_sprite = Sprite2D.new()
	_sprite.texture = Sprites.tex("item_" + item)
	_sprite.offset = Vector2(0, -14)
	add_child(_sprite)
	_t = randf() * TAU
	add_to_group("pickups")

func _process(delta: float) -> void:
	_t += delta * 3.0
	_sprite.position.y = sin(_t) * 1.5
