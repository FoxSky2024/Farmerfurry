extends CanvasLayer
## Tienda del cofre: semillas, cartuchos y mejora de la escopeta.

const Economy = preload("res://scripts/farm/economy.gd")
const GameData = preload("res://scripts/core/game_data.gd")

signal closed

var _money: Label
var _list: VBoxContainer

func _ready() -> void:
	layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	head.add_child(Ui.icon_rect("chest", 5))
	head.add_child(Ui.icon_rect("coin", 4))
	_money = Label.new()
	Ui.style(_money, 33, Color("f2c94c"))
	head.add_child(_money)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	box.add_child(_list)
	_refresh()

## Boton de la tienda sin texto de descripcion: icono del objeto, cantidad que tienes y precio con moneda.
func _add_button(icon_name: String, owned: int, price: int, enabled: bool, action: Callable) -> void:
	var b := Button.new()
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(0, 60)
	b.pressed.connect(action)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	row.add_child(Ui.icon_rect(icon_name, 4))
	if owned >= 0:
		var n := Label.new()
		n.text = "x%d" % owned
		Ui.style(n, 22)
		row.add_child(n)
	if price > 0:
		row.add_child(Ui.icon_rect("coin", 3))
		var p := Label.new()
		p.text = "%d" % price
		Ui.style(p, 22)
		row.add_child(p)
	_list.add_child(b)

func _refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	var s: Dictionary = GameState.state
	_money.text = "%d" % s["money"]
	for id in GameData.crops():
		var crop: Dictionary = GameData.crops()[id]
		_add_button(id, s["seeds"].get(id, 0), crop["seed_price"], s["money"] >= crop["seed_price"], _buy_seed.bind(id))
	var cost := Economy.upgrade_cost(s["shotgun_level"])
	_add_button("upgrade", s["shotgun_level"], cost, s["money"] >= cost, _upgrade)
	_add_button("close", -1, 0, true, _close)

func _buy_seed(id: String) -> void:
	GameState.state = Economy.buy_seed(GameState.state, id)
	_changed()

func _upgrade() -> void:
	GameState.state = Economy.upgrade_shotgun(GameState.state)
	_changed()

func _changed() -> void:
	GameState.save_game()
	_refresh()

func _close() -> void:
	closed.emit()
	queue_free()
