extends Node
## Captura del bosque: xvfb-run godot --path . res://tools/shot_forest.tscn -- salida.png [x]

func _ready() -> void:
	GameState.new_game()
	var f: Node = load("res://scripts/farm3d/forest.gd").new()
	f.forest_seed = 11
	add_child(f)
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	if args.size() > 1:
		f.player.position.x = float(args[1])
	f.player.facing = Vector2(1, 0)
	await get_tree().create_timer(1.8).timeout
	get_viewport().get_texture().get_image().save_png(args[0])
	get_tree().quit()
