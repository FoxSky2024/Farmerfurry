extends Node
## Captura del titulo. xvfb-run godot --path . res://tools/shot_title.tscn -- salida.png

func _ready() -> void:
	GameState.new_game()
	var t: Control = load("res://scripts/ui/title_screen.gd").new()
	get_tree().root.add_child.call_deferred(t)
	await get_tree().create_timer(1.0).timeout
	print("DBG ", t.size, " ", t.get_child(0).size, " ", t.get_child(0).get_child(0).size, " ", t.get_child(0).viewport.size, " ", t.get_child(0).viewport.get_camera_3d())
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
