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
	farm.player._parry_t = 0.2
	farm.player.take_hit(1, farm.player.global_position + Vector3(1, 0, 0))
	farm.player._parry_t = 0.2
	farm.player._update_shield()
	await get_tree().create_timer(0.18).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
