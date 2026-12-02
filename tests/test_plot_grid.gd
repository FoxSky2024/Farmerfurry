extends "res://tests/test_base.gd"

const PlotGrid = preload("res://scripts/farm/plot_grid.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func test_core_is_24_owned_cells_and_the_rest_cost_money() -> void:
	var s := SaveGame.default_state()
	assert_eq(s["plots"].size(), PlotGrid.COLS * PlotGrid.ROWS, "una parcela posible por baldosa")
	assert_eq(s["owned"].size(), 24, "empiezas con 24")
	assert_true(PlotGrid.index(4, 3) in s["owned"] and PlotGrid.index(9, 6) in s["owned"], "el bloque central es tuyo")

func test_price_grows_with_distance_from_the_center() -> void:
	var near := PlotGrid.price(10, 4)
	var mid := PlotGrid.price(12, 4)
	var far := PlotGrid.price(13, 9)
	assert_true(near < mid and mid < far, "%d < %d < %d" % [near, mid, far])
	assert_eq(PlotGrid.price(3, 4), PlotGrid.price(10, 4), "simetrico a izquierda y derecha")

func test_buy_needs_money_and_a_neighbouring_owned_cell() -> void:
	var s := SaveGame.default_state()
	s["money"] = 1000
	var far := PlotGrid.buy(s, 13, 9)
	assert_eq(far["state"]["owned"].size(), 24, "no se compra lejos de tu tierra")
	assert_true(far["message"] != "", "explica por que")
	var ok := PlotGrid.buy(s, 10, 4)
	assert_true(PlotGrid.index(10, 4) in ok["state"]["owned"], "comprada al lado")
	assert_eq(ok["state"]["money"], 1000 - PlotGrid.price(10, 4), "cobra el precio")
	var poor := SaveGame.default_state()
	poor["money"] = 1
	assert_eq(PlotGrid.buy(poor, 10, 4)["state"]["owned"].size(), 24, "sin dinero no")

func test_expands_in_every_direction() -> void:
	var s := SaveGame.default_state()
	s["money"] = 100000
	for c in [Vector2i(3, 4), Vector2i(10, 4), Vector2i(5, 2), Vector2i(5, 7)]:
		s = PlotGrid.buy(s, c.x, c.y)["state"]
	assert_eq(s["owned"].size(), 28, "izquierda, derecha, arriba y abajo")

func test_blocked_cells_cannot_be_bought() -> void:
	var s := SaveGame.default_state()
	s["money"] = 100000
	var r := PlotGrid.buy(s, 10, 4, true)
	assert_eq(r["state"]["owned"].size(), 24, "hay algo encima")

func test_old_24_plot_saves_move_into_the_core() -> void:
	var old := {"plots": []}
	for i in 24:
		old["plots"].append({"state": "ready", "crop": "wheat", "age": 3, "watered": false} if i == 7 else {"state": "empty", "crop": "", "age": 0, "watered": false})
	var s := SaveGame.parse(JSON.stringify(old))
	assert_eq(s["plots"].size(), 140, "ahora 140")
	assert_eq(s["plots"][PlotGrid.legacy_index(7)]["state"], "ready", "el cultivo se queda en su sitio")
	assert_eq(s["owned"].size(), 24, "con su bloque central")
