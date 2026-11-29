extends Node2D
## Sombra ovalada bajo un personaje u objeto, para dar sensacion 2.5D.

@export var radius := 8.0
@export var squash := 0.4
@export var strength := 0.32

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, squash))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, strength))
