extends "res://tests/test_base.gd"

const PlotGrid = preload("res://scripts/farm/plot_grid.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func test_core_is_24_owned_cells() -> void:
	var s := SaveGame.default_state()
	assert_eq(s["plots"].size(), PlotGrid.COLS * PlotGrid.ROWS, "una parcela posible por baldosa")
	assert_eq(s["owned"].size(), 24, "empiezas con 24")
	assert_true(PlotGrid.index(4, 3) in s["owned"] and PlotGrid.index(9, 6) in s["owned"], "el bloque central es tuyo")

func test_old_24_plot_saves_move_into_the_core() -> void:
	var old := {"plots": []}
	for i in 24:
		old["plots"].append({"state": "ready", "crop": "wheat", "age": 3, "watered": false} if i == 7 else {"state": "empty", "crop": "", "age": 0, "watered": false})
	var s := SaveGame.parse(JSON.stringify(old))
	assert_eq(s["plots"].size(), 140, "ahora 140")
	assert_eq(s["plots"][PlotGrid.legacy_index(7)]["state"], "ready", "el cultivo se queda en su sitio")
	assert_eq(s["owned"].size(), 24, "con su bloque central")
