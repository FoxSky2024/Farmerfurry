extends Node
## Captura de pesca. args: salida.png [bite|reel]
func _ready() -> void:
	GameState.new_game()
	GameState.state["tool"] = "rod"
	var farm: Node = load("res://scripts/farm3d/farm.gd").new()
	add_child(farm)
	await get_tree().process_frame
	farm.player.position = Vector3(15, 0, 6.2)
	farm.player.facing = Vector2(0, -1)
	farm.weather.set_kind("clear")
	await get_tree().create_timer(3.0).timeout
	var mode := "reel" if OS.get_cmdline_user_args().size() > 1 else ""
	if mode != "":
		farm._start_fishing(farm._ponds[0])
		var s: Node = farm.get_child(farm.get_child_count() - 1)
		for c in farm.get_children():
			if c.get_script() != null and "FishingSession" in str(c.get_script().resource_path) or (c.get_script() != null and c.get_script().resource_path.ends_with("fishing_session.gd")):
				s = c
		s._wait = 0.1
		await get_tree().create_timer(0.9).timeout
		# Simula el "pulsar a tiempo" (el arnes no entrega pulsaciones entre fotogramas).
		var F = load("res://scripts/farm/fishing.gd")
		s._g = F.start(0.5)
		s._ui.g = s._g
		s._ui.bite = false
		s._ui.visible_bar = true
		s._state = "reel"
		Input.action_press("interact")
		await get_tree().create_timer(0.5).timeout
	else:
		await get_tree().create_timer(0.5).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
