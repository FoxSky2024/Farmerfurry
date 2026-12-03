extends CanvasLayer
## Menu de ajustes: pestanas CRT, Botones (arrastrar y cambiar tamano), Graficos y Shaders.
## Pausa el juego mientras esta abierto. Todo se guarda al instante en el autoload Settings.

const SettingsData = preload("res://scripts/core/settings_data.gd")

signal closed

const TABS := ["CRT", "Botones", "Graficos", "Shaders"]
const ROWS := {
	"CRT": [["crt", "CRT"], ["crt_curvature", "Curvatura"], ["crt_scanlines", "Lineas"], ["crt_mask", "Fosforo"], ["crt_noise", "Ruido"], ["crt_aberration", "Color"], ["crt_vignette", "Vineta"]],
	"Graficos": [["resolution_shrink", "Pixel"], ["shadows", "Sombras"], ["particles", "Particulas"], ["fog", "Niebla"]],
	"Shaders": [["bloom", "Resplandor"], ["tilt_shift", "Miniatura"], ["outline", "Contorno"], ["fx_strength", "Fuerza"]],
}
const LEVELS := {"particles": ["pocas", "medias", "todas"]}

var _tab := "CRT"
var _body: VBoxContainer
var _editor: Control
var _selected := "interact"
var _was_paused := false

func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_was_paused = get_tree().paused
	get_tree().paused = true
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(290, 60)
	panel.custom_minimum_size = Vector2(700, 0)
	add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	col.add_child(tabs)
	for t in TABS:
		var b := Button.new()
		b.text = t
		b.custom_minimum_size = Vector2(150, 48)
		Ui.style(b, 22)
		b.pressed.connect(_show_tab.bind(t))
		tabs.add_child(b)
	var x := Button.new()
	x.icon = Ui.icon("close", 4)
	x.custom_minimum_size = Vector2(60, 48)
	x.pressed.connect(_close)
	tabs.add_child(x)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 6)
	col.add_child(_body)
	_show_tab("CRT")

func _close() -> void:
	get_tree().paused = _was_paused
	closed.emit()
	queue_free()

func _show_tab(t: String) -> void:
	_tab = t
	if _editor != null:
		_editor.queue_free()
		_editor = null
	for c in _body.get_children():
		c.queue_free()
	if t == "Botones":
		_build_buttons_tab()
		return
	for r in ROWS[t]:
		_body.add_child(_row(r[0], r[1]))

func _value_text(key: String) -> String:
	var v = Settings.data[key]
	if typeof(v) == TYPE_BOOL:
		return "si" if v else "no"
	if LEVELS.has(key):
		return LEVELS[key][int(v)]
	if key == "resolution_shrink":
		return "x%d" % int(v)
	return "%.2f" % float(v) if typeof(v) == TYPE_FLOAT else str(v)

func _row(key: String, label: String) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(240, 0)
	Ui.style(l, 22)
	h.add_child(l)
	var val := Label.new()
	val.custom_minimum_size = Vector2(120, 0)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Ui.style(val, 22, Color("f2c94c"))
	val.text = _value_text(key)
	if typeof(Settings.data[key]) == TYPE_BOOL:
		var t := Button.new()
		t.text = _value_text(key)
		t.custom_minimum_size = Vector2(160, 44)
		Ui.style(t, 22)
		t.pressed.connect(func() -> void:
			Settings.toggle(key)
			t.text = _value_text(key))
		h.add_child(t)
		return h
	for d in [-1, 1]:
		var b := Button.new()
		b.text = "-" if d < 0 else "+"
		b.custom_minimum_size = Vector2(56, 44)
		Ui.style(b, 22)
		b.pressed.connect(func() -> void:
			Settings.step(key, d)
			val.text = _value_text(key))
		h.add_child(b)
		if d < 0:
			h.add_child(val)
	return h

func _build_buttons_tab() -> void:
	var tip := Label.new()
	tip.text = "arrastra los botones"
	Ui.style(tip, 22)
	_body.add_child(tip)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	_body.add_child(bar)
	for pair in [["-", -0.1], ["+", 0.1]]:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(56, 44)
		Ui.style(b, 22)
		b.pressed.connect(_scale_selected.bind(pair[1]))
		bar.add_child(b)
	var r := Button.new()
	r.text = "Restablecer"
	r.custom_minimum_size = Vector2(220, 44)
	Ui.style(r, 22)
	r.pressed.connect(func() -> void: Settings.apply(SettingsData.reset_buttons(Settings.data)))
	bar.add_child(r)
	_editor = ButtonEditor.new()
	_editor.menu = self
	add_child(_editor)
	move_child(_editor, 1)

func _scale_selected(delta: float) -> void:
	var s := Settings.button_scale(_selected) + delta
	Settings.apply(SettingsData.set_button_scale(Settings.data, _selected, s))

## Lienzo a pantalla completa con los botones como circulos que se arrastran.
class ButtonEditor extends Control:
	var menu
	var _drag := ""

	func _ready() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		Settings.changed.connect(queue_redraw)

	func _hit(p: Vector2) -> String:
		for n in SettingsData.BUTTONS:
			var spec: Array = SettingsData.BUTTONS[n]
			var c := Settings.button_center(n, spec[0])
			if p.distance_to(c) <= spec[1] * Settings.button_scale(n):
				return n
		return ""

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_drag = _hit(e.position)
				if _drag != "":
					menu._selected = _drag
					queue_redraw()
			else:
				_drag = ""
		elif e is InputEventMouseMotion and _drag != "":
			Settings.apply(SettingsData.move_button(Settings.data, _drag, e.position))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, SettingsData.SCREEN), Color(1, 1, 1, 0.15), false, 3.0)
		for n in SettingsData.BUTTONS:
			var spec: Array = SettingsData.BUTTONS[n]
			var c := Settings.button_center(n, spec[0])
			var r: float = spec[1] * Settings.button_scale(n)
			var sel: bool = n == menu._selected
			draw_circle(c, r, Color(1, 1, 1, 0.22 if sel else 0.10))
			draw_arc(c, r, 0.0, TAU, 32, Color("f2c94c") if sel else Color(1, 1, 1, 0.5), 3.0)
			var tex: Texture2D = Ui.icon(spec[2], 5, true)
			draw_texture(tex, c - tex.get_size() / 2.0)
