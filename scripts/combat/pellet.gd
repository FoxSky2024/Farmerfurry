extends Node2D
## Perdigon: vuela recto, golpea al primer enemigo o se pierde en un obstaculo.

const Sprites = preload("res://scripts/core/sprites.gd")

var dir := Vector2.RIGHT
var speed := 340.0
var life := 0.34
var damage := 1
var is_blocked: Callable = func(_p: Vector2) -> bool: return false

func _ready() -> void:
	var s := Sprite2D.new()
	s.texture = Sprites.tex("fx_pellet")
	add_child(s)
	z_index = 10

func _process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	position += dir * speed * delta
	if is_blocked.call(position):
		queue_free()
		return
	for e in get_tree().get_nodes_in_group("enemies"):
		if position.distance_to(e.position + Vector2(0, -8)) < 11.0:
			e.take_damage(damage, position - dir * 4.0)
			queue_free()
			return
