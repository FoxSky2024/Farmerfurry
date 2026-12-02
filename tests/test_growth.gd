extends "res://tests/test_base.gd"

const Growth = preload("res://scripts/farm/growth.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _state() -> Dictionary:
	var s := SaveGame.default_state()
	s["plots"][0] = {"state": "planted", "crop": "pumpkin", "age": 0.0, "watered": false}
	s["plots"][1] = {"state": "planted", "crop": "pumpkin", "age": 0.0, "watered": false}
	return s

func _centers() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in 24:
		out.append(Vector2(10.0 + (i % 6) * 2.0, 8.0 + (i / 6) * 2.0))
	return out

func test_time_passes_for_every_planted_plot() -> void:
	var s := Growth.tick(_state(), 10.0, false, [], _centers())
	assert_true(s["plots"][0]["age"] > 0.0 and s["plots"][1]["age"] > 0.0, "ambas crecen")
	assert_eq(s["plots"][5]["state"], "empty", "las vacias no")

func test_rain_waters_and_speeds_growth() -> void:
	var dry := Growth.tick(_state(), 10.0, false, [], _centers())
	var wet := Growth.tick(_state(), 10.0, true, [], _centers())
	assert_true(wet["plots"][0]["age"] > dry["plots"][0]["age"] * 1.5, "bajo la lluvia crece mas rapido")

func test_a_nearby_hive_speeds_up_only_close_plots() -> void:
	var s := _state()
	s["plots"][23] = {"state": "planted", "crop": "pumpkin", "age": 0.0, "watered": false}
	var with_hive := Growth.tick(s, 10.0, false, [Vector2(10.5, 8.0)], _centers())
	var none := Growth.tick(s, 10.0, false, [], _centers())
	assert_true(with_hive["plots"][0]["age"] > none["plots"][0]["age"], "la parcela cercana crece mas")
	assert_eq(with_hive["plots"][23]["age"], none["plots"][23]["age"], "la lejana igual")

func test_hive_bonus_is_capped() -> void:
	var hives: Array = []
	for i in 10:
		hives.append(Vector2(10.5, 8.0))
	assert_true(Growth.bee_speed(Vector2(10.0, 8.0), hives) <= Growth.MAX_BEE_SPEED, "tope de velocidad")
