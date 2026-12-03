extends "res://scripts/ui/menu_panel.gd"
## Interior del granero: almacén de recursos. Guarda lo de la mochila y sácalo cuando lo necesites.
## Las herramientas se quedan siempre en la mochila.

const Placement = preload("res://scripts/farm/placement.gd")
const Storage = preload("res://scripts/farm/storage.gd")

var _scroll: ScrollContainer

func _ready() -> void:
	super._ready()
	_dim.color = Color(0.1, 0.05, 0.02, 0.7)   # penumbra de madera: estas dentro
	head.add_child(Ui.icon_rect_mono("home", 4))
	var title := Label.new()
	title.text = "Granero"
	Ui.style(title, 22)
	head.add_child(title)
	# La lista puede ser larga: va dentro de un recuadro con desplazamiento.
	var box := list.get_parent()
	box.remove_child(list)
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(0, 430)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(list)
	box.add_child(_scroll)
	_refresh()

func _label(id: String) -> String:
	return Placement.label_for({"seed": "", "item": id})

func _refresh() -> void:
	clear_rows()
	var inv: Dictionary = GameState.state["inventory"]
	var stored: Dictionary = GameState.state["storage"]
	var carry := inv.keys().filter(func(id: String) -> bool: return Placement.droppable(id))
	add_row("close", "Salir", "", 0, true, close)
	add_row("bag", "Guardar todo", "", 0, not carry.is_empty(), _deposit_all)
	for id in stored:
		add_row(Placement.icon_for(id), "Sacar " + _label(id), "x%d" % int(stored[id]), 0, true, _withdraw.bind(id))
	for id in carry:
		add_row(Placement.icon_for(id), "Guardar " + _label(id), "x%d" % int(inv[id]), 0, true, _deposit.bind(id))
	if stored.is_empty() and carry.is_empty():
		add_row("", "Nada que guardar", "", 0, false, close)

func _deposit(id: String) -> void:
	GameState.state = Storage.deposit(GameState.state, id, int(GameState.state["inventory"].get(id, 0)))
	_changed()

func _deposit_all() -> void:
	GameState.state = Storage.deposit_all(GameState.state)
	_changed()

func _withdraw(id: String) -> void:
	GameState.state = Storage.withdraw(GameState.state, id, int(GameState.state["storage"].get(id, 0)))
	_changed()

func _changed() -> void:
	GameState.save_game()
	_refresh()
