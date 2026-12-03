extends CanvasLayer
## Interfaz de la pesca: aviso "!" cuando pica y la barra vertical estilo Stardew
## (pez que se mueve, barra verde que subes al mantener el boton, y medidor de progreso).

var g := {}
var bite := false
var visible_bar := false
var _c: Control

func _ready() -> void:
	layer = 12
	_c = Control.new()
	_c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_c.draw.connect(_draw_ui)
	add_child(_c)

func _process(_delta: float) -> void:
	_c.queue_redraw()

func _draw_ui() -> void:
	if bite:
		var t: Texture2D = Ui.icon("fish", 8)
		_c.draw_texture(t, Vector2(640, 250) - t.get_size() / 2.0 + Vector2(0, sin(Time.get_ticks_msec() * 0.03) * 4.0))
		_c.draw_string(Ui.font("l"), Vector2(600, 330), "!", HORIZONTAL_ALIGNMENT_CENTER, 80, 66, Color("f2c94c"))
	if not visible_bar or g.is_empty():
		return
	var track := Rect2(860, 120, 46, 460)
	_c.draw_rect(Rect2(track.position - Vector2(8, 8), track.size + Vector2(46, 16)), Color(0.07, 0.07, 0.09, 0.92))
	_c.draw_rect(track, Color(0.2, 0.34, 0.45, 0.9))
	# Barra verde (el jugador): `bar` es el centro, 0 abajo y 1 arriba.
	var size := 0.26
	var top: float = track.position.y + (1.0 - clampf(float(g["bar"]) + size / 2.0, 0.0, 1.0)) * track.size.y
	var bottom: float = track.position.y + (1.0 - clampf(float(g["bar"]) - size / 2.0, 0.0, 1.0)) * track.size.y
	_c.draw_rect(Rect2(track.position.x, top, track.size.x, bottom - top), Color(0.35, 0.8, 0.35, 0.85))
	# Pez.
	var fy: float = track.position.y + (1.0 - float(g["fish"])) * track.size.y
	var ft: Texture2D = Ui.icon("fish", 4)
	_c.draw_texture(ft, Vector2(track.position.x + track.size.x / 2.0, fy) - ft.get_size() / 2.0)
	# Progreso.
	var pr := Rect2(track.end.x + 8, track.position.y, 22, track.size.y)
	_c.draw_rect(pr, Color(0.12, 0.12, 0.15, 0.9))
	var p: float = g["progress"]
	var col := Color("d8402e").lerp(Color("6fbf4a"), p)
	_c.draw_rect(Rect2(pr.position.x, pr.end.y - pr.size.y * p, pr.size.x, pr.size.y * p), col)
	_c.draw_string(Ui.font("s"), Vector2(track.position.x - 160, track.end.y + 40), "manten para subir", HORIZONTAL_ALIGNMENT_LEFT, 360, 22, Color(0.85, 0.85, 0.9))
