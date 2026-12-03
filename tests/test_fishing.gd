extends "res://tests/test_base.gd"

const Fishing = preload("res://scripts/farm/fishing.gd")
const GameData = preload("res://scripts/core/game_data.gd")

func test_holding_raises_the_bar_and_releasing_lets_it_fall() -> void:
	var g := Fishing.start(0.5)
	g["bar"] = 0.5
	var up := Fishing.step(g, 0.3, true, 0.5)
	assert_true(up["bar"] > 0.5, "sube al mantener")
	var down := Fishing.step(g, 0.3, false, 0.5)
	assert_true(down["bar"] < 0.5, "cae al soltar")

func test_bar_stays_inside_the_track() -> void:
	var g := Fishing.start(0.5)
	for i in 200:
		g = Fishing.step(g, 0.05, true, 0.5)
	assert_true(g["bar"] <= 1.0 and g["bar"] >= 0.0, "arriba dentro")
	for i in 200:
		g = Fishing.step(g, 0.05, false, 0.5)
	assert_true(g["bar"] >= 0.0 and g["bar"] <= 1.0, "abajo dentro")

func test_progress_grows_on_fish_and_shrinks_off_fish() -> void:
	var g := Fishing.start(0.5)
	g["bar"] = 0.5
	g["fish"] = 0.5
	g["fish_target"] = 0.5
	var on := Fishing.step(g, 0.2, false, 0.5)
	assert_true(on["progress"] > g["progress"], "sube encima del pez")
	g["fish"] = 0.95
	g["fish_target"] = 0.95
	var off := Fishing.step(g, 0.2, false, 0.5)
	assert_true(off["progress"] < g["progress"], "baja lejos del pez")

func test_result_won_lost_playing() -> void:
	var g := Fishing.start(0.5)
	assert_eq(Fishing.result(g), "playing", "empieza")
	g["progress"] = 1.0
	assert_eq(Fishing.result(g), "won", "ganado")
	g["progress"] = 0.0
	assert_eq(Fishing.result(g), "lost", "perdido")

func test_every_fish_is_a_real_item_and_rarest_is_worth_most() -> void:
	var best := 0
	for id in Fishing.FISH:
		assert_true(GameData.items().has(id), "item %s" % id)
		best = maxi(best, GameData.items()[id]["sell_price"])
	assert_eq(GameData.items()[Fishing.choose(0.9999)]["sell_price"], best, "el raro vale mas")
	assert_true(Fishing.FISH.has(Fishing.choose(0.0)), "pez comun valido")

func test_wait_time_is_between_bounds() -> void:
	assert_true(Fishing.wait_time(0.0) >= 1.0, "minimo")
	assert_true(Fishing.wait_time(1.0) <= 6.0, "maximo")
