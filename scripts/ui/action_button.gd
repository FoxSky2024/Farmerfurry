extends Control
## Boton tactil circular que pulsa una accion de entrada. Soporta multitoque:
## cada boton recuerda el dedo que lo pulso.

var action := ""
var label := ""
var radius := 50.0
var center := Vector2.ZERO
var _finger := -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1 and event.position.distance_to(center) <= radius:
			_finger = event.index
			Input.action_press(action)
			queue_redraw()
		elif not event.pressed and event.index == _finger:
			_finger = -1
			Input.action_release(action)
			queue_redraw()

func _draw() -> void:
	var down := _finger != -1
	draw_circle(center, radius, Color(0.09, 0.09, 0.11, 0.55 if not down else 0.8))
	draw_arc(center, radius, 0.0, TAU, 40, Color(0.75, 0.22, 0.17, 0.9), 4.0)
	var font := ThemeDB.fallback_font
	var size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
	draw_string(font, center + Vector2(-size.x / 2.0, 6), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.93, 0.93, 0.89))
