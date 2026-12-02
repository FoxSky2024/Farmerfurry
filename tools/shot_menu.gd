extends Node
## Captura de un menu: xvfb-run godot --path . res://tools/shot_menu.tscn -- salida.png shop|barn

func _ready() -> void:
	GameState.new_game()
	GameState.state["money"] = 42
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	farm.view.fixed_time = 0.0
	farm._open_menu(load("res://scripts/ui/%s.gd" % ("shop" if args[1] == "shop" else "barn")).new())
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(args[0])
	get_tree().quit()
