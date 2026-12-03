extends Node
## Captura del almacén del granero: salida.png
func _ready() -> void:
	GameState.new_game()
	GameState.state["inventory"].merge({"wood": 7, "stone": 3, "carrot": 2})
	GameState.state["storage"] = {"wood": 4, "herb": 9}
	var m: Node = load("res://scripts/ui/barn.gd").new()
	add_child(m)
	await get_tree().create_timer(0.5).timeout
	m._deposit("stone")
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	print("storage ", GameState.state["storage"])
	get_tree().quit()
