extends CanvasLayer
## Base de los menus de la esquina superior derecha (cofre y granero): recuadro con borde de pixel,
## iconos monocromaticos y filas con texto. Quien lo use rellena `list` con filas de `add_row`.

signal closed

var panel: PanelContainer
var list: VBoxContainer
var head: HBoxContainer
var _dim: ColorRect

func _ready() -> void:
	layer = 20
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.35)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 0)
	var sb: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	sb.bg_color = Color(0.08, 0.08, 0.1, 1.0)
	panel.add_theme_stylebox_override("panel", sb)
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.offset_left = -450
	panel.offset_right = -20
	panel.offset_top = 20
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	box.add_child(list)

## Fila: [icono] nombre ... [extra] [moneda precio]. Todo en una sola tinta.
func add_row(icon_name: String, text: String, extra: String, price: int, enabled: bool, action: Callable, selected := false) -> Button:
	var b := Button.new()
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(0, 56)
	b.pressed.connect(action)
	if selected:
		var sb: StyleBoxFlat = b.get_theme_stylebox("normal", "Button").duplicate()
		sb.border_color = Color("f2c94c")
		b.add_theme_stylebox_override("normal", sb)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var tint: Color = Ui.INK if enabled else Color(0.45, 0.45, 0.5)
	if icon_name != "":
		row.add_child(Ui.icon_rect_mono(icon_name, 4, tint))
	var l := Label.new()
	l.text = text
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Ui.style(l, 22, tint)
	row.add_child(l)
	if extra != "":
		var e := Label.new()
		e.text = extra
		e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		Ui.style(e, 22, tint)
		row.add_child(e)
	if price > 0:
		row.add_child(Ui.icon_rect_mono("coin", 3, tint))
		var p := Label.new()
		p.text = "%d" % price
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		Ui.style(p, 22, tint)
		row.add_child(p)
	list.add_child(b)
	return b

func clear_rows() -> void:
	for c in list.get_children():
		c.queue_free()

func close() -> void:
	closed.emit()
	queue_free()
