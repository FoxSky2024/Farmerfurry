extends Node
## Prueba de humo de una expedicion: granja -> campo -> disparar -> salida -> resultado; y muerte.

func _press(action: String, secs: float = 0.1) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().create_timer(secs).timeout
	ev = InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)

func _ready() -> void:
	GameState.new_game()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	main._begin_expedition()
	await get_tree().create_timer(0.5).timeout
	var field: Node2D = main._current
	print("campo: bioma=%s enemigos=%d recursos=%d" % [field.data["biome"], get_tree().get_nodes_in_group("enemies").size(), get_tree().get_nodes_in_group("pickups").size()])
	# disparar contra el primer enemigo
	var enemy: Node2D = get_tree().get_nodes_in_group("enemies")[0]
	var p: CharacterBody2D = field.player
	p.position = enemy.position + Vector2(-60, 0)
	p.facing = Vector2.RIGHT
	var hp0: int = enemy.hp
	await _press("shoot", 0.2)
	await get_tree().create_timer(0.6).timeout
	print("disparo: municion=%d reserva=%d vida enemigo %d -> %s" % [p.ammo, p.reserve, hp0, str(enemy.hp) if is_instance_valid(enemy) else "muerto"])
	# recoger un recurso
	var pk: Node2D = get_tree().get_nodes_in_group("pickups")[0]
	p.position = pk.position
	await get_tree().create_timer(0.3).timeout
	print("mochila: %s" % [GameState.state["expedition"]["backpack"]])
	# cruzar los tres campos
	for i in 3:
		field = main._current
		field.player.position = Vector2((field.data["size"].x - 1) * 32 + 12, field.data["exit"].y * 32 + 40)
		await get_tree().create_timer(0.8).timeout
	var screen: Node = main._current
	print("resultado: %s lineas=%s dia=%d inventario=%s" % [screen.title_text, screen.lines, GameState.state["day"], GameState.state["inventory"]])
	screen.continue_pressed.emit()
	await get_tree().create_timer(0.4).timeout
	# segunda expedicion: morir
	main._begin_expedition()
	await get_tree().create_timer(0.4).timeout
	field = main._current
	field.player.hp = 1
	field.player.take_hit(1, field.player.position + Vector2(5, 0))
	await get_tree().create_timer(1.3).timeout
	screen = main._current
	print("muerte: %s dia=%d cartuchos=%d dinero=%d" % [screen.title_text, GameState.state["day"], GameState.state["shells"], GameState.state["money"]])
	get_tree().quit()
