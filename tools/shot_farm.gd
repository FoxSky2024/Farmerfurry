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
	var args := OS.get_cmdline_user_args()
	if args.size() > 1:
		farm.view.fixed_time = float(args[1])
	farm.player.position = farm.tile_center(3, 5)
	if args.size() > 3:
		farm.player.toggle_gun()
	farm.player.facing = Vector2(0, -1)
	if args.size() > 2:
		Input.action_press("lamp")
		await get_tree().create_timer(0.3).timeout
		Input.action_release("lamp")
	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
