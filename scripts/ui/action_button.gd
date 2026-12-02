extends Control
## Boton tactil circular que pulsa una accion de entrada. Soporta multitoque:
## cada boton recuerda el dedo que lo pulso.

var action := ""
var icon_name := ""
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
	# Sin borde: un disco tenue y el icono en una sola tinta.
	draw_circle(center, radius, Color(1, 1, 1, 0.07 if not down else 0.22))
	var f := 6 if radius >= 55.0 else (5 if radius >= 40.0 else 4)
	var tex: Texture2D = Ui.icon(icon_name, f, true, Ui.INK if not down else Color.WHITE)
	draw_texture(tex, center - tex.get_size() / 2.0)
