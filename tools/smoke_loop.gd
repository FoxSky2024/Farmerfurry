extends Node
## Prueba de humo del bucle de granja: labrar, sembrar, regar, cosechar y vender con el boton Usar.

func _press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().create_timer(0.1).timeout
	ev = InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)
	await get_tree().create_timer(0.1).timeout

func _ready() -> void:
	GameState.new_game()
	var farm: Node2D = load("res://scenes/farm/farm.tscn").instantiate()
	add_child(farm)
	await get_tree().process_frame
	var p: CharacterBody2D = farm.player
	# parado frente a la parcela 0 (col 4, fila 3), mirando hacia ella
	p.position = farm.tile_to_world(4, 3) + Vector2(0, 8)
	p.facing = Vector2.UP
	await get_tree().create_timer(0.2).timeout
	print("jugador=%s facing=%s objetivo=%s" % [p.position, p.facing, farm._target])
	for i in 3:
		await _press("interact")
		print("paso %d: parcela0=%s seeds=%s" % [i, GameState.state["plots"][0]["state"], GameState.state["seeds"]])
	GameState.state["plots"][0] = {"state": "ready", "crop": "carrot", "age": 2, "watered": false}
	farm.refresh_all()
	await _press("interact")
	print("cosecha: inventario=%s" % [GameState.state["inventory"]])
	p.position = farm.tile_to_world(11, 3) + Vector2(0, 8)
	p.facing = Vector2.UP
	await get_tree().create_timer(0.2).timeout
	await _press("interact")
	print("venta: dinero=%d inventario=%s" % [GameState.state["money"], GameState.state["inventory"]])
	get_tree().quit()
