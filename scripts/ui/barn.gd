extends "res://scripts/ui/menu_panel.gd"
## Interior del granero: aqui se cambia la herramienta que llevas.

const Tools = preload("res://scripts/farm/tools.gd")

func _ready() -> void:
	super._ready()
	_dim.color = Color(0.1, 0.05, 0.02, 0.7)   # penumbra de madera: estas dentro
	head.add_child(Ui.icon_rect_mono("home", 4))
	var title := Label.new()
	title.text = "Granero"
	Ui.style(title, 22)
	head.add_child(title)
	_refresh()

func _refresh() -> void:
	clear_rows()
	var cur: String = GameState.state.get("tool", "hoe")
	for t in Tools.ALL:
		add_row(t, Tools.NAMES[t], "en mano" if t == cur else "", 0, true, _pick.bind(t), t == cur)
	add_row("close", "Salir", "", 0, true, close)

func _pick(t: String) -> void:
	GameState.state["tool"] = t
	GameState.save_game()
	_refresh()
