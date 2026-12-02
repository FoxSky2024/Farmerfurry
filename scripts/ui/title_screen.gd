extends Control
## Pantalla de titulo de MicroFarmer.

const FarmScene = preload("res://scripts/farm3d/farm.gd")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Fondo: el plano de la granja desde arriba, sin personaje ni interfaz.
	var farm: Node = FarmScene.new()
	farm.preview = true
	var back := CanvasLayer.new()
	back.layer = -1
	add_child(back)
	back.add_child(farm)

	var title := Label.new()
	title.text = "MicroFarmer"
	Ui.style(title, 66, Color("ecece4"), 0)
	title.add_theme_color_override("font_shadow_color", Color("c0392b"))
	title.add_theme_constant_override("shadow_offset_x", 6)
	title.add_theme_constant_override("shadow_offset_y", 6)
	title.position = Vector2(0, 30)
	title.size = Vector2(1280, 110)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var sub := Label.new()
	sub.text = "cultiva tu granja y explora el bosque al atardecer"
	Ui.style(sub, 22)
	sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	sub.add_theme_constant_override("shadow_offset_x", 2)
	sub.add_theme_constant_override("shadow_offset_y", 2)
	sub.position = Vector2(0, 150)
	sub.size = Vector2(1280, 40)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sub)

	var box := VBoxContainer.new()
	box.position = Vector2(480, 560)
	box.custom_minimum_size = Vector2(320, 0)
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	if GameState.has_save():
		box.add_child(_button("play", _continue))
	box.add_child(_button("new", _new_game))
	var crt_btn := Button.new()
	crt_btn.icon = _crt_icon()
	crt_btn.position = Vector2(1180, 24)
	crt_btn.custom_minimum_size = Vector2(72, 60)
	Ui.style(crt_btn, 22)
	crt_btn.pressed.connect(_toggle_crt.bind(crt_btn))
	add_child(crt_btn)

func _crt_icon() -> Texture2D:
	return Ui.icon("tv" if Crt.enabled else "tv_off", 4)

func _toggle_crt(b: Button) -> void:
	Crt.set_and_save(not Crt.enabled)
	b.icon = _crt_icon()

func _button(icon_name: String, action: Callable) -> Button:
	var b := Button.new()
	b.icon = Ui.icon(icon_name, 5)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(320, 56)
	Ui.style(b, 22)
	b.pressed.connect(action)
	return b

func _continue() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _new_game() -> void:
	GameState.new_game()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
