extends Node
## Captura del parry y del fuego: salida.png
func _ready() -> void:
	GameState.new_game()
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	farm.player.position = Vector3(14, 0, 14)
	farm.player.facing = Vector2(0, -1)
	farm.weather.set_kind("clear")
	await get_tree().create_timer(2.0).timeout
	farm.player.blue_shells = 2
	farm.hud.set_blue(2)
	farm.player.toggle_gun()
	farm.player._try_shoot(Vector2(0, -1))
	farm.hud.popup("PARRY")
	farm.player._parry_t = 0.2
	await get_tree().create_timer(0.18).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
