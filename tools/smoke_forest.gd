extends Node
## Humo: granja -> bosque -> recoger -> volver. godot --headless --path . res://tools/smoke_forest.tscn

func _ready() -> void:
	GameState.new_game()
	var main: Node = load("res://scripts/main.gd").new()
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	main._go_forest()
	await get_tree().create_timer(1.5).timeout
	var forest: Node = main._current
	print("escena: ", forest.get_script().resource_path.get_file())
	GameState.state["inventory"] = {}
	forest._add_pickup("wood", forest.player.position)
	await get_tree().create_timer(0.5).timeout
	print("madera tras recoger: ", GameState.state["inventory"].get("wood", 0), " viaje: ", GameState.state["trip"])
	forest.player.position.x = 79.5
	await get_tree().create_timer(1.5).timeout
	print("escena: ", main._current.get_script().resource_path.get_file(), " viaje cerrado: ", GameState.state["trip"].is_empty(), " madera: ", GameState.state["inventory"].get("wood", 0))
	get_tree().quit()
