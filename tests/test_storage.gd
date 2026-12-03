extends "res://tests/test_base.gd"

const Storage = preload("res://scripts/farm/storage.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _state() -> Dictionary:
	var s := SaveGame.default_state()
	s["inventory"] = {"wood": 5, "stone": 2, "hoe": 1, "carrot": 3}
	return s

func test_default_state_has_empty_storage() -> void:
	assert_eq(SaveGame.default_state()["storage"], {}, "granero vacio")
	assert_eq(SaveGame.parse('{"day": 2}')["storage"], {}, "guardados viejos reciben granero")

func test_deposit_moves_items_out_of_the_backpack() -> void:
	var s := Storage.deposit(_state(), "wood", 3)
	assert_eq(s["inventory"]["wood"], 2, "quedan 2 en la mochila")
	assert_eq(s["storage"]["wood"], 3, "3 en el granero")

func test_deposit_all_of_one_item_removes_the_slot() -> void:
	var s := Storage.deposit(_state(), "stone", 99)
	assert_true(not s["inventory"].has("stone"), "sin hueco vacio")
	assert_eq(s["storage"]["stone"], 2, "solo guarda lo que habia")

func test_tools_never_go_to_storage() -> void:
	var s := Storage.deposit(_state(), "hoe", 1)
	assert_eq(s["inventory"]["hoe"], 1, "la azada se queda")
	assert_true(not s["storage"].has("hoe"), "no se guarda")

func test_deposit_everything_keeps_tools() -> void:
	var s := Storage.deposit_all(_state())
	assert_eq(s["storage"], {"wood": 5, "stone": 2, "carrot": 3}, "todo menos herramientas")
	assert_eq(s["inventory"], {"hoe": 1}, "solo quedan las herramientas")

func test_withdraw_returns_items_to_the_backpack() -> void:
	var s := Storage.deposit(_state(), "wood", 5)
	s = Storage.withdraw(s, "wood", 2)
	assert_eq(s["inventory"]["wood"], 2, "mochila")
	assert_eq(s["storage"]["wood"], 3, "granero")
	s = Storage.withdraw(s, "wood", 50)
	assert_true(not s["storage"].has("wood"), "granero sin hueco vacio")
