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

func test_crops_grow_with_time() -> void:
	var p := CropLogic.grow(_planted("pumpkin"), CropLogic.SECONDS_PER_DAY)
	assert_true(absf(p["age"] - 1.0) < 0.001, "un dia de tiempo = 1 de edad (%.2f)" % p["age"])
	assert_eq(p["state"], "planted", "sigue creciendo")

func test_watered_grows_double_until_it_dries() -> void:
	var p := CropLogic.grow(CropLogic.water(_planted("pumpkin")), 10.0)
	var dry := CropLogic.grow(_planted("pumpkin"), 10.0)
	assert_true(absf(p["age"] - dry["age"] * 2.0) < 0.001, "regada crece el doble")
	var later := CropLogic.grow(p, CropLogic.WET_SECONDS + 5.0)
	assert_eq(later["watered"], false, "el riego se seca con el tiempo")

func test_speed_multiplier_from_bees() -> void:
	var fast := CropLogic.grow(_planted("pumpkin"), 10.0, 1.5)
	var slow := CropLogic.grow(_planted("pumpkin"), 10.0)
	assert_true(absf(fast["age"] - slow["age"] * 1.5) < 0.001, "abejas aceleran")

func test_ready_after_enough_time() -> void:
	var p := CropLogic.grow(_planted("carrot"), CropLogic.SECONDS_PER_DAY * 2.0 + 0.1)
	assert_eq(p["state"], "ready", "zanahoria lista a los 2 dias de tiempo")

func test_soak_waters_planted_crops_only() -> void:
	assert_eq(CropLogic.soak(_planted())["watered"], true, "la lluvia riega")
	assert_eq(CropLogic.soak(_empty()), _empty(), "tierra vacia no cambia")

func test_harvest_resets_to_tilled() -> void:
	var p := _planted("carrot")
	p = CropLogic.grow(p, 1000.0)
	var h := CropLogic.harvest(p)
	assert_eq(h["state"], "tilled", "vuelve a tierra labrada")
	assert_eq(h["crop"], "", "sin cultivo")

func test_harvest_not_ready_changes_nothing() -> void:
	var p := _planted("pumpkin")
	assert_eq(CropLogic.harvest(p), p, "no cosecha verde")

func test_grow_on_empty_does_nothing() -> void:
	assert_eq(CropLogic.grow(_empty(), 100.0), _empty(), "parcela vacia")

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
	p = CropLogic.grow(p, CropLogic.SECONDS_PER_DAY * 2.0)
	assert_eq(CropLogic.stage(p), 1, "2 de 5 dias")
	p = CropLogic.grow(p, CropLogic.SECONDS_PER_DAY * 2.0)
	assert_eq(CropLogic.stage(p), 2, "4 de 5 dias")

func test_stage_ready_is_three() -> void:
	var p := _planted("carrot")
	p = CropLogic.grow(p, 1000.0)
	assert_eq(CropLogic.stage(p), 3, "lista")
