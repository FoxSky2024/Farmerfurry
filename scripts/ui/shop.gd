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
	var title := Label.new()
	title.text = "El cofre del trueque"
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)
	_money = Label.new()
	_money.add_theme_font_size_override("font_size", 22)
	box.add_child(_money)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	box.add_child(_list)
	_refresh()

func _add_button(text: String, enabled: bool, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(action)
	_list.add_child(b)

func _refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	var s: Dictionary = GameState.state
	_money.text = "Dinero: $%d    Cartuchos: %d" % [s["money"], s["shells"]]
	for id in GameData.crops():
		var crop: Dictionary = GameData.crops()[id]
		_add_button("Semilla de %s  (tienes %d)  —  $%d" % [crop["name"], s["seeds"].get(id, 0), crop["seed_price"]],
			s["money"] >= crop["seed_price"], _buy_seed.bind(id))
	_add_button("5 cartuchos  —  $%d" % Economy.SHELL_PACK_PRICE, s["money"] >= Economy.SHELL_PACK_PRICE, _buy_shells)
	var cost := Economy.upgrade_cost(s["shotgun_level"])
	_add_button("Mejorar escopeta (nivel %d → %d)  —  $%d" % [s["shotgun_level"], s["shotgun_level"] + 1, cost],
		s["money"] >= cost, _upgrade)
	_add_button("Cerrar", true, _close)

func _buy_seed(id: String) -> void:
	GameState.state = Economy.buy_seed(GameState.state, id)
	_changed()

func _buy_shells() -> void:
	GameState.state = Economy.buy_shells(GameState.state)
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
