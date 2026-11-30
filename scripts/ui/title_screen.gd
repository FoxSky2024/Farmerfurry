extends Control
## Pantalla de titulo de MicroFarmer.

const Sprites = preload("res://scripts/core/sprites.gd")

var _cat: Sprite2D
var _t := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	RenderingServer.set_default_clear_color(Color("16161c"))
	var bg := ColorRect.new()
	bg.color = Color("233326")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var ground := ColorRect.new()
	ground.color = Color("356338")
	ground.position = Vector2(0, 520)
	ground.size = Vector2(1280, 200)
	add_child(ground)

	_cat = Sprite2D.new()
	_cat.texture = Sprites.tex("cat_idle_0")
	_cat.scale = Vector2(6, 6)
	_cat.position = Vector2(640, 430)
	add_child(_cat)

	var title := Label.new()
	title.text = "MicroFarmer"
	title.add_theme_font_size_override("font_size", 84)
	title.add_theme_color_override("font_color", Color("ecece4"))
	title.add_theme_color_override("font_outline_color", Color("c0392b"))
	title.add_theme_constant_override("outline_size", 14)
	title.position = Vector2(0, 40)
	title.size = Vector2(1280, 110)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var sub := Label.new()
	sub.text = "cultiva de día, sobrevive de campo en campo"
	sub.add_theme_font_size_override("font_size", 26)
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
		box.add_child(_button("Continuar", _continue))
	box.add_child(_button("Nueva partida", _new_game))

func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 56)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(action)
	return b

func _continue() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _new_game() -> void:
	GameState.new_game()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _process(delta: float) -> void:
	_t += delta
	_cat.position.y = 430 + sin(_t * 2.0) * 4.0
	_cat.texture = Sprites.tex("cat_idle_%d" % (int(_t * 3.0) % 4))
