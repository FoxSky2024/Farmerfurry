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
	var field: Node = main._current
	print("campo: bioma=%s enemigos=%d recursos=%d" % [field.data["biome"], get_tree().get_nodes_in_group("enemies").size(), get_tree().get_nodes_in_group("pickups").size()])
	# disparar contra el primer enemigo
	var enemy: CharacterBody3D = get_tree().get_nodes_in_group("enemies")[0]
	var p: CharacterBody3D = field.player
	p.position = enemy.position + Vector3(-6, 0, 0)
	p.facing = Vector2.RIGHT
	enemy.set_physics_process(false)
	var hp0: int = enemy.hp
	await _press("shoot", 0.2)
	await get_tree().create_timer(0.6).timeout
	print("disparo: municion=%d recarga=%.1f vida enemigo %d -> %s" % [p.ammo, p.reload_left(), hp0, str(enemy.hp) if is_instance_valid(enemy) else "muerto"])
	# recoger un recurso
	var pk: Node3D = get_tree().get_nodes_in_group("pickups")[0]
	p.position = pk.position
	await get_tree().create_timer(0.3).timeout
	print("mochila: %s" % [GameState.state["expedition"]["backpack"]])
	# cruzar los tres campos
	for i in 3:
		field = main._current
		field.player.position = Vector3((field.data["size"].x - 1) * 2.0 + 1.5, 0, field.data["exit"].y * 2.0 + 1.0)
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
	field.player.take_hit(1, field.player.position + Vector3(1, 0, 0))
	await get_tree().create_timer(1.3).timeout
	screen = main._current
	print("muerte: %s dia=%d dinero=%d" % [screen.title_text, GameState.state["day"], GameState.state["money"]])
	get_tree().quit()
