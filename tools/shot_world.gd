extends Node
## Captura con clima, panal e inventario: xvfb-run godot --path . res://tools/shot_world.tscn -- salida.png

func _ready() -> void:
	GameState.new_game()
	GameState.state["inventory"] = {"wood": 3, "stone": 2, "carrot": 4, "hive": 1, "herb": 5}
	GameState.state["hives"] = [[14.0, 12.0, 1.0]]
	GameState.state["seeds"] = {"carrot": 3, "wheat": 5}
	GameState.state["plots"][8] = {"state": "planted", "crop": "carrot", "age": 0.5, "watered": false}
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	farm.player.position = Vector3(14, 0, 14)
	farm.player.facing = Vector2(0, -1)
	farm.weather.set_kind("clear")
	await get_tree().create_timer(4.0).timeout
	var extra := OS.get_cmdline_user_args()
	if extra.size() > 1 and extra[1] == "inv":
		farm._open_inventory()
	if extra.size() > 1 and extra[1] == "gate":
		farm.player.position = Vector3(6.1, 0, 17.4)
		farm.player.facing = Vector2(0, 1)
	if extra.size() > 1 and extra[1] == "out":
		farm.player.position = Vector3(30.0, 0, 38.0)
		farm.player.facing = Vector2(0, 1)
		farm._cam.snap()
	farm._flash = 0.0
	await get_tree().create_timer(1.6).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
