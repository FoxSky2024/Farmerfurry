extends CanvasLayer
## Pantalla al terminar una expedicion: lo que traes o lo que perdiste.

signal continue_pressed

var title_text := ""
var lines: Array[String] = []
var accent := Color("c0392b")

func _ready() -> void:
	layer = 30
	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.07, 0.09, 1.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.custom_minimum_size = Vector2(620, 0)
	center.add_child(box)
	var title := Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", accent)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	for l in lines:
		var lab := Label.new()
		lab.text = l
		lab.add_theme_font_size_override("font_size", 24)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(lab)
	var b := Button.new()
	b.text = "Volver a la granja"
	b.custom_minimum_size = Vector2(0, 64)
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(func() -> void: continue_pressed.emit())
	box.add_child(b)
