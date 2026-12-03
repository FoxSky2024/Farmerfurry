extends Node
## Captura de ajustes. args: salida.png [CRT|Botones|Graficos|Shaders] [fx]

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var t: Control = load("res://scripts/ui/title_screen.gd").new()
	get_tree().root.add_child.call_deferred(t)
	await get_tree().create_timer(0.8).timeout
	if a.size() > 2:
		var d: Dictionary = Settings.data.duplicate(true)
		for k in ["bloom", "tilt_shift", "outline"]:
			d[k] = true
		Settings.apply(d, false)
	if a.size() > 1:
		var m: Node = load("res://scripts/ui/settings_menu.gd").new()
		t.add_child(m)
		m._show_tab(a[1])
	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png(a[0])
	get_tree().quit()
