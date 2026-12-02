extends "res://tests/test_base.gd"

const Trip = preload("res://scripts/farm/trip.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func test_loot_goes_to_the_inventory_and_is_remembered_for_the_trip() -> void:
	var s := Trip.begin(SaveGame.default_state())
	s = Trip.collect(s, "wood", 2)
	s = Trip.collect(s, "herb", 1)
	assert_eq(s["inventory"]["wood"], 2, "ya en la mochila")
	assert_eq(s["trip"]["wood"], 2, "apuntado en el viaje")

func test_finishing_keeps_the_loot() -> void:
	var s := Trip.collect(Trip.begin(SaveGame.default_state()), "stone", 3)
	s = Trip.finish(s)
	assert_eq(s["inventory"]["stone"], 3, "te lo quedas")
	assert_eq(s["trip"].size(), 0, "viaje cerrado")

func test_dying_loses_only_what_this_trip_brought() -> void:
	var s := SaveGame.default_state()
	s["inventory"]["wood"] = 5
	s = Trip.collect(Trip.begin(s), "wood", 2)
	s = Trip.collect(s, "herb", 4)
	s = Trip.die(s)
	assert_eq(s["inventory"]["wood"], 5, "lo que ya tenias se queda")
	assert_eq(s["inventory"].get("herb", 0), 0, "lo del viaje se pierde")
	assert_eq(s["trip"].size(), 0, "viaje cerrado")

func test_saves_reset_an_unfinished_trip() -> void:
	var d := SaveGame.default_state()
	assert_true(d.has("trip"), "campo trip")
	var s := SaveGame.parse(JSON.stringify({"trip": {"wood": 3}, "inventory": {"wood": 3}}))
	assert_eq(s["trip"].size(), 0, "al cargar no queda un viaje a medias")
