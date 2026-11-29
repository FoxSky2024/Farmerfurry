extends "res://tests/test_base.gd"

const CropLogic = preload("res://scripts/farm/crop_logic.gd")

func _empty() -> Dictionary:
	return {"state": "empty", "crop": "", "age": 0, "watered": false}

func _planted(crop: String = "carrot") -> Dictionary:
	var p := CropLogic.plant(CropLogic.till(_empty()), crop)
	return p

func test_plant_requires_tilled() -> void:
	var p := CropLogic.plant(_empty(), "carrot")
	assert_eq(p["state"], "empty", "no siembra en tierra sin labrar")

func test_till_then_plant() -> void:
	var p := _planted()
	assert_eq(p["state"], "planted", "sembrado")
	assert_eq(p["crop"], "carrot", "cultivo")

func test_advance_grows_one_day() -> void:
	var p := CropLogic.advance_day(_planted("pumpkin"))
	assert_eq(p["age"], 1, "edad")
	assert_eq(p["state"], "planted", "sigue creciendo")

func test_watered_grows_double() -> void:
	var p := CropLogic.advance_day(CropLogic.water(_planted("pumpkin")))
	assert_eq(p["age"], 2, "edad doble")
	assert_eq(p["watered"], false, "el riego se gasta")

func test_ready_after_grow_days() -> void:
	var p := _planted("carrot")
	p = CropLogic.advance_day(p)
	p = CropLogic.advance_day(p)
	assert_eq(p["state"], "ready", "zanahoria lista a los 2 dias")

func test_harvest_resets_to_tilled() -> void:
	var p := _planted("carrot")
	p = CropLogic.advance_day(CropLogic.advance_day(p))
	var h := CropLogic.harvest(p)
	assert_eq(h["state"], "tilled", "vuelve a tierra labrada")
	assert_eq(h["crop"], "", "sin cultivo")

func test_harvest_not_ready_changes_nothing() -> void:
	var p := _planted("pumpkin")
	assert_eq(CropLogic.harvest(p), p, "no cosecha verde")

func test_advance_day_on_empty_does_nothing() -> void:
	assert_eq(CropLogic.advance_day(_empty()), _empty(), "parcela vacia")

func test_sell_value_multiplies_price() -> void:
	assert_eq(CropLogic.sell_value("carrot", 3), 36, "3 zanahorias a 12")

func test_sell_value_unknown_crop_is_zero() -> void:
	assert_eq(CropLogic.sell_value("banana", 5), 0, "cultivo desconocido")

func test_stage_of_empty_and_tilled_is_minus_one() -> void:
	assert_eq(CropLogic.stage(_empty()), -1, "vacia")
	assert_eq(CropLogic.stage(CropLogic.till(_empty())), -1, "labrada")

func test_stage_grows_with_age() -> void:
	var p := _planted("pumpkin")
	assert_eq(CropLogic.stage(p), 0, "recien sembrada")
	p = CropLogic.advance_day(CropLogic.advance_day(p))
	assert_eq(CropLogic.stage(p), 1, "2 de 5 dias")
	p = CropLogic.advance_day(CropLogic.advance_day(p))
	assert_eq(CropLogic.stage(p), 2, "4 de 5 dias")

func test_stage_ready_is_three() -> void:
	var p := _planted("carrot")
	p = CropLogic.advance_day(CropLogic.advance_day(p))
	assert_eq(CropLogic.stage(p), 3, "lista")
