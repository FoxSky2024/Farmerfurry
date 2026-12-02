extends Node
## Prueba de humo: tirar objetos, colocar y recoger un panal, crecimiento y lluvia en la granja real.

func _ready() -> void:
	GameState.new_game()
	GameState.state["inventory"] = {"wood": 2, "hive": 1}
	GameState.state["plots"][0] = {"state": "planted", "crop": "carrot", "age": 0.0, "watered": false}
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	farm.player.position = Vector3(14, 0, 14)
	farm._on_item_dropped("wood")
	farm._on_item_dropped("hive")
	print("drops=%d hives=%d wood=%s" % [GameState.state["drops"].size(), GameState.state["hives"].size(), GameState.state["inventory"].get("wood", 0)])
	farm.weather.set_kind("rain")
	for i in 60:
		farm.weather.step(0.5)
	await get_tree().create_timer(2.0).timeout
	print("lluvia=%.2f edad=%.3f regada=%s" % [farm.weather.rain_amount(), GameState.state["plots"][0]["age"], GameState.state["plots"][0]["watered"]])
	farm.player.position = farm._hive_nodes[0]["node"].position + Vector3(0, 0, 1)
	farm.player.facing = Vector2(0, -1)
	farm._interact(farm._find_target())
	print("panal recogido: hives=%d inv=%s" % [GameState.state["hives"].size(), GameState.state["inventory"]])
	get_tree().quit()
