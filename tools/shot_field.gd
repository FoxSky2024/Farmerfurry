extends Node
## Captura de un campo 3D. xvfb-run godot --path . res://tools/shot_field.tscn -- salida.png [semilla] [bioma]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	GameState.new_game()
	var Expedition = load("res://scripts/run/expedition.gd")
	GameState.state = Expedition.begin(GameState.state, int(args[1]) if args.size() > 1 else 5)
	if args.size() > 2:
		GameState.state["expedition"]["biomes"][0] = args[2]
	var field: Node = load("res://scripts/field3d/field.gd").new()
	add_child(field)
	await get_tree().process_frame
	var e: Node3D = get_tree().get_nodes_in_group("enemies")[0]
	field.player.position = e.position + Vector3(-9, 0, 2)
	field.player.facing = Vector2(1, 0)
	await get_tree().create_timer(1.5).timeout
	Input.action_press("shoot")
	await get_tree().create_timer(0.3).timeout
	Input.action_release("shoot")
	get_viewport().get_texture().get_image().save_png(args[0])
	get_tree().quit()
