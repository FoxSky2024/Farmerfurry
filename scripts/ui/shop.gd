extends "res://scripts/ui/menu_panel.gd"
## Cofre del trueque: semillas y mejora de la escopeta, en el recuadro de la esquina.

const Economy = preload("res://scripts/farm/economy.gd")
const GameData = preload("res://scripts/core/game_data.gd")

var _money: Label

func _ready() -> void:
	super._ready()
	head.add_child(Ui.icon_rect_mono("chest", 4))
	var title := Label.new()
	title.text = "Cofre"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.style(title, 22)
	head.add_child(title)
	head.add_child(Ui.icon_rect_mono("coin", 4))
	_money = Label.new()
	Ui.style(_money, 22)
	head.add_child(_money)
	_refresh()

func _refresh() -> void:
	clear_rows()
	var s: Dictionary = GameState.state
	_money.text = "%d" % s["money"]
	for id in GameData.crops():
		var crop: Dictionary = GameData.crops()[id]
		add_row(id, crop["name"], "x%d" % s["seeds"].get(id, 0), crop["seed_price"], s["money"] >= crop["seed_price"], _buy_seed.bind(id))
	var hive_price: int = GameData.items()["hive"]["shop_price"]
	add_row("hive", "Panal", "x%d" % s["inventory"].get("hive", 0), hive_price, s["money"] >= hive_price, _buy_hive)
	var cost := Economy.upgrade_cost(s["shotgun_level"])
	add_row("upgrade", "Escopeta", "nv %d" % s["shotgun_level"], cost, s["money"] >= cost, _upgrade)
	add_row("close", "Cerrar", "", 0, true, close)

func _buy_seed(id: String) -> void:
	GameState.state = Economy.buy_seed(GameState.state, id)
	_changed()

func _buy_hive() -> void:
	GameState.state = Economy.buy_item(GameState.state, "hive")
	_changed()

func _upgrade() -> void:
	GameState.state = Economy.upgrade_shotgun(GameState.state)
	_changed()

func _changed() -> void:
	GameState.save_game()
	_refresh()
