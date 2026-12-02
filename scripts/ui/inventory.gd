extends CanvasLayer
## Inventario visual: una cuadricula de huecos. Se arrastra un objeto fuera del recuadro para tirarlo al suelo.

const Placement = preload("res://scripts/farm/placement.gd")

signal dropped(item_id: String)
signal closed

const COLS := 5
const ROWS := 4
const SLOT := 70
const GAP := 6
const ORIGIN := Vector2(36, 110)

var _panel: Panel
var _slots: Array = []       # {rect, item}
var _drag_item := ""
var _ghost: TextureRect
var _hint: Label

func _ready() -> void:
	layer = 15
	_panel = Panel.new()
	_panel.position = ORIGIN - Vector2(14, 56)
	_panel.size = Vector2(COLS * (SLOT + GAP) + 22, ROWS * (SLOT + GAP) + 108)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.07, 0.09, 0.94)
	sb.border_color = Color(0.55, 0.55, 0.6)
	sb.set_border_width_all(3)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)
	var head := Label.new()
	head.text = "Mochila"
	head.position = _panel.position + Vector2(58, 12)
	Ui.style(head, 22)
	add_child(head)
	var bag := Ui.icon_rect_mono("bag", 4)
	bag.position = _panel.position + Vector2(14, 10)
	add_child(bag)
	_hint = Label.new()
	_hint.text = "Arrastra fuera para tirar"
	_hint.position = _panel.position + Vector2(14, _panel.size.y - 38)
	Ui.style(_hint, 22, Color(0.6, 0.6, 0.65))
	add_child(_hint)
	_ghost = Ui.icon_rect_mono("bag", 5)
	_ghost.visible = false
	_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ghost)
	refresh()

func slot_rect(i: int) -> Rect2:
	return Rect2(ORIGIN + Vector2((i % COLS) * (SLOT + GAP), (i / COLS) * (SLOT + GAP)), Vector2(SLOT, SLOT))

func panel_rect() -> Rect2:
	return Rect2(_panel.position, _panel.size)

func refresh() -> void:
	for c in get_children():
		if c.has_meta("slot"):
			c.queue_free()
	_slots.clear()
	var items := Placement.item_list(GameState.state["inventory"])
	for i in COLS * ROWS:
		var r := slot_rect(i)
		var cell := Panel.new()
		cell.set_meta("slot", true)
		cell.position = r.position
		cell.size = r.size
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(1, 1, 1, 0.05)
		csb.border_color = Color(1, 1, 1, 0.18)
		csb.set_border_width_all(2)
		cell.add_theme_stylebox_override("panel", csb)
		add_child(cell)
		var item := ""
		if i < items.size():
			item = items[i]
			var ic := Ui.icon_rect(Placement.icon_for(item), 6)
			ic.position = Vector2(11, 11)
			cell.add_child(ic)
			var n := Label.new()
			n.text = "%d" % GameState.state["inventory"][item]
			n.position = Vector2(SLOT - 28, SLOT - 30)
			Ui.style(n, 22, Ui.INK, 4)
			cell.add_child(n)
		_slots.append({"rect": r, "item": item})

func _slot_at(p: Vector2) -> String:
	for s in _slots:
		if s["rect"].has_point(p):
			return s["item"]
	return ""

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_item = _slot_at(event.position)
			if _drag_item != "":
				_ghost.texture = Ui.icon(Placement.icon_for(_drag_item), 6)
				_ghost.size = Vector2(48, 48)
				_ghost.position = event.position - Vector2(24, 24)
				_ghost.visible = true
		elif _drag_item != "":
			var item := _drag_item
			_drag_item = ""
			_ghost.visible = false
			if not panel_rect().has_point(event.position):
				dropped.emit(item)
				refresh()
	elif event is InputEventMouseMotion and _drag_item != "":
		_ghost.position = event.position - Vector2(24, 24)
		_hint.add_theme_color_override("font_color", Color("e0b84a") if not panel_rect().has_point(event.position) else Color(0.6, 0.6, 0.65))
	elif event.is_action_pressed("inventory"):
		closed.emit()
		queue_free()
