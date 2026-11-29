extends Node
## Prueba de humo: el gato choca con la valla y puede salir por la puerta.
## godot --path . res://tools/smoke_farm.tscn   (necesita pantalla virtual: xvfb-run)

func _ready() -> void:
	var farm: Node2D = load("res://scenes/farm/farm.tscn").instantiate()
	add_child(farm)
	await get_tree().process_frame
	var p: CharacterBody2D = farm.player
	Input.action_press("move_down")
	await get_tree().create_timer(2.5).timeout
	Input.action_release("move_down")
	print("abajo: y=%.1f (valla en y~%.0f)" % [p.position.y, 9.5 * 32])
	p.position = Vector2(12.5 * 32, 5.9 * 32)
	Input.action_press("move_right")
	await get_tree().create_timer(2.0).timeout
	Input.action_release("move_right")
	print("derecha por la puerta: x=%.1f (tras la valla x>%.0f)" % [p.position.x, 14 * 32])
	get_tree().quit()
