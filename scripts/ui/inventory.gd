extends CanvasLayer
## Mochila visual: cuadricula con todo lo que llevas (cultivos, materiales, panales y semillas).
## Toca un hueco para elegirlo y usa "Poner" / "Tirar", o arrastralo fuera del recuadro para tirarlo.
## Se cierra con el boton X o con el boton de mochila (la granja la abre y cierra).

const Placement = preload("res://scripts/farm/placement.gd")
const GameData = preload("res://scripts/core/game_data.gd")

signal dropped(item_id: String)
signal closed

const COLS := 5
const ROWS := 4
const SLOT := 70
const GAP := 6
const ORIGIN := Vector2(36, 110)
const NAMES := {"herb": "Hierba", "stone": "Piedra", "wood": "Madera", "hive": "Panal"}

var _panel: Panel
var _slots: Array = []       # {rect, item, seed, count}
var _selected := -1
var _drag := -1
var _ghost: TextureRect
var _info: Label
var _put_btn: Button
var _drop_btn: Button

## Lista de huecos: objetos de la mochila y despues las semillas.
static func entries(state: Dictionary) -> Array:
	var out: Array = []
	for id in Placement.item_list(state["inventory"]):
		out.append({"item": id, "seed": "", "count": state["inventory"][id]})
	var seeds: Dictionary = state.get("seeds", {})
	var ids := seeds.keys()
	ids.sort()
	for id in ids:
		if seeds[id] > 0:
			out.append({"item": "", "seed": id, "count": seeds[id]})
	return out

static func label_for(e: Dictionary) -> String:
	if e["seed"] != "":
		return "Semillas de " + String(GameData.get_crop(e["seed"]).get("name", e["seed"]))
	var id: String = e["item"]
	return NAMES.get(id, String(GameData.get_crop(id).get("name", id)))

func _ready() -> void:
	layer = 15
	_panel = Panel.new()
	_panel.position = ORIGIN - Vector2(14, 56)
	_panel.size = Vector2(COLS * (SLOT + GAP) + 22, ROWS * (SLOT + GAP) + 150)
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
	var x := _button("X", Vector2(_panel.position.x + _panel.size.x - 58, _panel.position.y + 8), Vector2(48, 40))
	x.pressed.connect(close)
	_info = Label.new()
	_info.position = _panel.position + Vector2(14, _panel.size.y - 92)
	Ui.style(_info, 22, Color(0.7, 0.7, 0.75))
	add_child(_info)
	_put_btn = _button("Poner", Vector2(_panel.position.x + 14, _panel.position.y + _panel.size.y - 52), Vector2(150, 40))
	_put_btn.pressed.connect(func() -> void: _use(true))
	_drop_btn = _button("Tirar", Vector2(_panel.position.x + 178, _panel.position.y + _panel.size.y - 52), Vector2(150, 40))
	_drop_btn.pressed.connect(func() -> void: _use(false))
	_ghost = Ui.icon_rect_mono("bag", 5)
	_ghost.visible = false
	_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ghost)
	refresh()

func _button(text: String, pos: Vector2, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	Ui.style(b, 22)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color(1, 1, 1, 0.12 if st != "pressed" else 0.28)
		s.border_color = Color(1, 1, 1, 0.35)
		s.set_border_width_all(2)
		b.add_theme_stylebox_override(st, s)
	add_child(b)
	return b

func slot_rect(i: int) -> Rect2:
	return Rect2(ORIGIN + Vector2((i % COLS) * (SLOT + GAP), (i / COLS) * (SLOT + GAP)), Vector2(SLOT, SLOT))

func panel_rect() -> Rect2:
	return Rect2(_panel.position, _panel.size)

func close() -> void:
	closed.emit()
	queue_free()

func refresh() -> void:
	for c in get_children():
		if c.has_meta("slot"):
			c.queue_free()
	_slots.clear()
	var list := entries(GameState.state)
	if _selected >= list.size():
		_selected = -1
	for i in COLS * ROWS:
		var r := slot_rect(i)
		var cell := Panel.new()
		cell.set_meta("slot", true)
		cell.position = r.position
		cell.size = r.size
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(1, 1, 1, 0.05)
		csb.border_color = Color("e0b84a") if i == _selected else Color(1, 1, 1, 0.18)
		csb.set_border_width_all(3 if i == _selected else 2)
		cell.add_theme_stylebox_override("panel", csb)
		add_child(cell)
		var e := {}
		if i < list.size():
			e = list[i]
			var icon_name: String = "seed" if e["seed"] != "" else Placement.icon_for(e["item"])
			var ic := Ui.icon_rect(icon_name, 6)
			ic.position = Vector2(11, 11)
			cell.add_child(ic)
			var n := Label.new()
			n.text = "%d" % e["count"]
			n.position = Vector2(SLOT - 28, SLOT - 30)
			Ui.style(n, 22, Ui.INK, 4)
			cell.add_child(n)
		_slots.append({"rect": r, "entry": e})
	_update_info()

func _update_info() -> void:
	var e := _selected_entry()
	_put_btn.visible = not e.is_empty() and e["item"] == "hive"
	_drop_btn.visible = not e.is_empty() and e["seed"] == ""
	if e.is_empty():
		_info.text = "Toca un objeto" if not _slots.is_empty() and _slots[0]["entry"].size() > 0 else "La mochila esta vacia"
	else:
		_info.text = "%s  x%d" % [label_for(e), e["count"]]

func _selected_entry() -> Dictionary:
	if _selected < 0 or _selected >= _slots.size():
		return {}
	return _slots[_selected]["entry"]

func _use(_place: bool) -> void:
	var e := _selected_entry()
	if e.is_empty() or e["item"] == "":
		return
	dropped.emit(e["item"])
	refresh()

func _slot_at(p: Vector2) -> int:
	for i in _slots.size():
		if _slots[i]["rect"].has_point(p) and not _slots[i]["entry"].is_empty():
			return i
	return -1

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var i := _slot_at(event.position)
			if i >= 0:
				_selected = i
				var e: Dictionary = _slots[i]["entry"]
				if e["seed"] == "":
					_drag = i
					_ghost.texture = Ui.icon(Placement.icon_for(e["item"]), 6)
					_ghost.size = Vector2(48, 48)
					_ghost.position = event.position - Vector2(24, 24)
					_ghost.visible = true
				_refresh_keep_drag()
		elif _drag >= 0:
			var e: Dictionary = _slots[_drag]["entry"]
			_drag = -1
			_ghost.visible = false
			if not panel_rect().has_point(event.position):
				dropped.emit(e["item"])
				refresh()
	elif event is InputEventMouseMotion and _drag >= 0:
		_ghost.position = event.position - Vector2(24, 24)

func _refresh_keep_drag() -> void:
	var d := _drag
	refresh()
	_drag = d
