extends Node
## Captura de pantalla para revisar visualmente:
## xvfb-run godot --path . res://tools/shot.tscn -- salida.png [segundos] [escena]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "shot.png"
	var secs: float = float(args[1]) if args.size() > 1 else 1.0
	var scene_path: String = args[2] if args.size() > 2 else ProjectSettings.get_setting("application/run/main_scene")
	var scene: PackedScene = load(scene_path)
	add_child(scene.instantiate())
	await get_tree().create_timer(secs).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png(out)
	print("captura: ", out, " ", img.get_size())
	get_tree().quit()
