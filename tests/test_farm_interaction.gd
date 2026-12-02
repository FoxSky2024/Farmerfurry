extends "res://tests/test_base.gd"

const FarmInteraction = preload("res://scripts/farm/farm_interaction.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _state() -> Dictionary:
	return SaveGame.default_state()

func test_empty_plot_gets_tilled() -> void:
	var r := FarmInteraction.act(_state(), 0, "carrot")
	assert_eq(r["state"]["plots"][0]["state"], "tilled", "labrada")

func test_tilled_plot_gets_planted_and_uses_a_seed() -> void:
	var s := _state()
	s["plots"][0]["state"] = "tilled"
	var r := FarmInteraction.act(s, 0, "carrot")
	assert_eq(r["state"]["plots"][0]["state"], "planted", "sembrada")
	assert_eq(r["state"]["seeds"]["carrot"], 2, "una semilla menos")

func test_planting_without_seeds_changes_nothing() -> void:
	var s := _state()
	s["plots"][0]["state"] = "tilled"
	s["seeds"] = {}
	var r := FarmInteraction.act(s, 0, "carrot")
	assert_eq(r["state"], s, "estado igual")
	assert_true(r["message"] != "", "avisa que faltan semillas")

func test_planted_plot_gets_watered_once() -> void:
	var s := _state()
	s["plots"][0] = {"state": "planted", "crop": "carrot", "age": 0, "watered": false}
	var r := FarmInteraction.act(s, 0, "carrot")
	assert_eq(r["state"]["plots"][0]["watered"], true, "regada")
	var again := FarmInteraction.act(r["state"], 0, "carrot")
	assert_eq(again["state"], r["state"], "regar dos veces no cambia nada")

func test_ready_plot_is_harvested_into_inventory() -> void:
	var s := _state()
	s["plots"][0] = {"state": "ready", "crop": "carrot", "age": 2, "watered": false}
	var r := FarmInteraction.act(s, 0, "carrot")
	assert_eq(r["state"]["plots"][0]["state"], "tilled", "vuelve a labrada")
	assert_eq(r["state"]["inventory"]["carrot"], 1, "una zanahoria")

func test_invalid_plot_index_changes_nothing() -> void:
	var s := _state()
	assert_eq(FarmInteraction.act(s, 999, "carrot")["state"], s, "indice fuera de rango")

func test_act_does_not_mutate_input_state() -> void:
	var s := _state()
	FarmInteraction.act(s, 0, "carrot")
	assert_eq(s, _state(), "original intacto")

func test_only_the_hoe_tills_the_ground() -> void:
	var r := FarmInteraction.act(_state(), 0, "carrot", "axe")
	assert_eq(r["state"]["plots"][0]["state"], "empty", "con el hacha no se labra")
	assert_true(r["message"] != "", "avisa que falta la azada")
	var ok := FarmInteraction.act(_state(), 0, "carrot", "hoe")
	assert_eq(ok["state"]["plots"][0]["state"], "tilled", "con la azada si")
