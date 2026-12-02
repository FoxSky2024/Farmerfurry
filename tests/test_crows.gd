extends "res://tests/test_base.gd"

const Crows = preload("res://scripts/farm/crows.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 4
	return r

func test_no_target_when_nothing_is_ripe() -> void:
	assert_eq(Crows.pick_target(SaveGame.default_state()["plots"], _rng()), -1, "sin cultivo maduro no vienen")

func test_a_crow_picks_a_ripe_plot() -> void:
	var s := SaveGame.default_state()
	s["plots"][30] = {"state": "ready", "crop": "wheat", "age": 3.0, "watered": false}
	s["plots"][31] = {"state": "planted", "crop": "wheat", "age": 1.0, "watered": false}
	assert_eq(Crows.pick_target(s["plots"], _rng()), 30, "solo el maduro")

func test_eating_ruins_the_crop_but_keeps_the_soil() -> void:
	var s := SaveGame.default_state()
	s["plots"][30] = {"state": "ready", "crop": "wheat", "age": 3.0, "watered": false}
	var after := Crows.eat(s, 30)
	assert_eq(after["plots"][30]["state"], "tilled", "se queda la tierra labrada")
	assert_eq(Crows.eat(after, 30), after, "no hay nada mas que comer")

func test_delay_between_visits_is_bounded() -> void:
	for i in 20:
		var d := Crows.next_delay(_rng())
		assert_true(d >= Crows.MIN_DELAY and d <= Crows.MAX_DELAY, "retraso razonable (%.0f)" % d)
