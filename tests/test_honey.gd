extends "res://tests/test_base.gd"

const Honey = preload("res://scripts/farm/honey.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _state_with_hive(fill = 0.0) -> Dictionary:
	var s := SaveGame.default_state()
	s["hives"] = [[10.0, 8.0, fill]]
	return s

func test_old_hives_without_honey_still_work() -> void:
	var s := SaveGame.default_state()
	s["hives"] = [[10.0, 8.0]]
	assert_eq(Honey.fill_of(s["hives"][0]), 0.0, "sin miel")
	s = Honey.tick(s, 10.0, false)
	assert_true(Honey.fill_of(s["hives"][0]) > 0.0, "empieza a llenarse")

func test_hive_fills_with_time_and_stops_at_full() -> void:
	var s := _state_with_hive()
	s = Honey.tick(s, Honey.SECONDS_PER_JAR / 2.0, false)
	assert_true(absf(Honey.fill_of(s["hives"][0]) - 0.5) < 0.01, "a la mitad")
	s = Honey.tick(s, Honey.SECONDS_PER_JAR * 5.0, false)
	assert_eq(Honey.fill_of(s["hives"][0]), 1.0, "tope en 1")
	assert_true(Honey.ready(s, 0), "listo")

func test_rain_slows_honey_down() -> void:
	var dry := Honey.tick(_state_with_hive(), 30.0, false)
	var wet := Honey.tick(_state_with_hive(), 30.0, true)
	assert_true(Honey.fill_of(wet["hives"][0]) < Honey.fill_of(dry["hives"][0]), "bajo la lluvia tarda mas")

func test_collect_gives_one_honey_and_empties_the_hive() -> void:
	var s := Honey.collect(_state_with_hive(1.0), 0)
	assert_eq(s["inventory"]["honey"], 1, "un frasco")
	assert_eq(Honey.fill_of(s["hives"][0]), 0.0, "vacio otra vez")

func test_cannot_collect_before_it_is_full() -> void:
	var s := _state_with_hive(0.6)
	assert_eq(Honey.collect(s, 0), s, "no cambia nada")
	assert_eq(Honey.collect(s, 5), s, "indice invalido")

func test_honey_can_be_sold() -> void:
	var Economy = load("res://scripts/farm/economy.gd")
	assert_true(Economy.price_of("honey") > 0, "la miel se vende")
