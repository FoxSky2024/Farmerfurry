extends Node
## Captura de un campo: xvfb-run godot --path . res://tools/shot_field.tscn -- salida.png [semilla]

const Expedition = preload("res://scripts/run/expedition.gd")

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	GameState.new_game()
	GameState.state = Expedition.begin(GameState.state, int(args[1]) if args.size() > 1 else 5)
	var field: Node2D = load("res://scenes/field/field.tscn").instantiate()
	add_child(field)
	await get_tree().create_timer(1.2).timeout
	field.player.position = field.player.position + Vector2(90, 0)
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png(args[0])
	print("captura ", args[0], " bioma ", field.data["biome"])
	get_tree().quit()
