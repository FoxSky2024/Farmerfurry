extends Node
## Captura de la granja 3D. xvfb-run godot --path . res://tools/shot_farm.tscn -- salida.png

func _ready() -> void:
	GameState.new_game()
	GameState.state["plots"][0] = {"state": "tilled", "crop": "", "age": 0, "watered": false}
	GameState.state["plots"][1] = {"state": "ready", "crop": "carrot", "age": 2, "watered": false}
	GameState.state["plots"][2] = {"state": "planted", "crop": "carrot", "age": 1, "watered": true}
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	farm.player.position = farm.tile_center(5, 6)
	farm.player.facing = Vector2(0, -1)
	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
