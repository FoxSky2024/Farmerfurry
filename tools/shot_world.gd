extends Node
## Captura con clima, panal e inventario: xvfb-run godot --path . res://tools/shot_world.tscn -- salida.png

func _ready() -> void:
	GameState.new_game()
	GameState.state["inventory"] = {"wood": 3, "stone": 2, "carrot": 4, "hive": 1, "herb": 5}
	GameState.state["hives"] = [[14.0, 12.0]]
	GameState.state["seeds"] = {"carrot": 3, "wheat": 5}
	GameState.state["plots"][8] = {"state": "planted", "crop": "carrot", "age": 0.5, "watered": false}
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	farm.view.fixed_time = 0.0
	farm.player.position = Vector3(14, 0, 14)
	farm.player.facing = Vector2(0, -1)
	farm.weather.set_kind("clear")
	for i in 80:
		farm.weather.step(0.5)
	if OS.get_cmdline_user_args().size() > 1:
		farm._open_inventory()
	farm._flash = 0.0
	await get_tree().create_timer(1.6).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
