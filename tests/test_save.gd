extends "res://tests/test_base.gd"

const SaveGame = preload("res://scripts/core/save_game.gd")

func test_roundtrip_preserves_state() -> void:
	var s := SaveGame.default_state()
	s["day"] = 5
	s["money"] = 120
	s["seeds"] = {"carrot": 2, "corn": 7}
	var back := SaveGame.parse(SaveGame.serialize(s))
	assert_eq(back, s, "ida y vuelta")

func test_corrupt_text_gives_default() -> void:
	assert_eq(SaveGame.parse("{no json"), SaveGame.default_state(), "json roto")

func test_empty_text_gives_default() -> void:
	assert_eq(SaveGame.parse(""), SaveGame.default_state(), "vacio")

func test_non_dictionary_json_gives_default() -> void:
	assert_eq(SaveGame.parse("[1, 2, 3]"), SaveGame.default_state(), "arreglo")

func test_default_has_day_1_and_money_0() -> void:
	var s := SaveGame.default_state()
	assert_eq(s["day"], 1, "dia")
	assert_eq(s["money"], 0, "dinero")

func test_default_farm_starts_without_any_field() -> void:
	var s := SaveGame.default_state()
	assert_eq(s["plots"].size(), 140, "huecos de parcela")
	for p in s["plots"]:
		assert_eq(p["state"], "empty", "sin labrar")
	assert_eq(s["tool"], "hoe", "empieza con la azada")
	assert_eq(s["removed"], [], "nada talado ni cortado todavia")

func test_clock_follows_saved_time_and_starts_at_morning() -> void:
	var DayCycle = load("res://scripts/world/day_cycle.gd")
	assert_eq(SaveGame.default_state()["time"], 0, "empieza de dia")
	var old := SaveGame.parse('{"clock": 0.5, "time": 300.0, "expedition": {"field": 1}}')
	assert_eq(old["clock"], DayCycle.clock_at(300.0), "el reloj sale del tiempo guardado")
	assert_eq(DayCycle.phase(old["time"]), "dusk", "300 s es atardecer")
	assert_true(not old.has("expedition"), "sin expediciones")

func test_missing_keys_are_filled_from_default() -> void:
	var back := SaveGame.parse('{"day": 9}')
	assert_eq(back["day"], 9, "dia conservado")
	assert_eq(back["money"], 0, "dinero por defecto")
	assert_eq(back["plots"].size(), 140, "parcelas por defecto")

func test_file_roundtrip_uses_atomic_write() -> void:
	var path := "user://test_save.json"
	var s := SaveGame.default_state()
	s["money"] = 77
	assert_true(SaveGame.write_file(path, s), "escritura ok")
	assert_eq(SaveGame.read_file(path), s, "lectura igual")
	assert_true(not FileAccess.file_exists(path + ".tmp"), "no queda archivo temporal")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func test_missing_file_gives_default() -> void:
	assert_eq(SaveGame.read_file("user://no_existe_jamas.json"), SaveGame.default_state(), "sin archivo")

func test_default_state_has_no_shells() -> void:
	assert_true(not SaveGame.default_state().has("shells"), "sin cartuchos")

func test_v1_save_with_shells_loads_without_the_old_key() -> void:
	var back := SaveGame.parse('{"day": 3, "shells": 9}')
	assert_eq(back["day"], 3, "dia conservado")
	assert_true(not back.has("shells"), "clave vieja descartada")
