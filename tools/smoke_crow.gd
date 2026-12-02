extends Node
const PlotGridRef = preload("res://scripts/farm/plot_grid.gd")
## Humo: un cuervo se come un cultivo maduro. godot --headless --path . res://tools/smoke_crow.tscn

func _ready() -> void:
	GameState.new_game()
	GameState.state["plots"][PlotGridRef.index(5, 4)] = {"state": "ready", "crop": "carrot", "age": 1.0, "watered": false}
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	farm.player.position = Vector3(2, 0, 2)
	farm._crow_wait = 0.0
	for i in 40:
		await get_tree().create_timer(0.5).timeout
		if GameState.state["plots"][PlotGridRef.index(5, 4)]["state"] != "ready":
			break
	print("estado parcela: ", GameState.state["plots"][PlotGridRef.index(5, 4)]["state"])
	get_tree().quit()
