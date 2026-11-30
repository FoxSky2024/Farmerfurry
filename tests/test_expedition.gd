extends "res://tests/test_base.gd"

const Expedition = preload("res://scripts/run/expedition.gd")
const Backpack = preload("res://scripts/run/backpack.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _started(seed_value: int = 11) -> Dictionary:
	var s := SaveGame.default_state()
	s["money"] = 50
	s["plots"][0] = {"state": "planted", "crop": "carrot", "age": 0, "watered": false}
	return Expedition.begin(s, seed_value)

func test_backpack_full_returns_overflow() -> void:
	var b := Backpack.new()
	assert_eq(b.add("wood", 10), 0, "cabe")
	assert_eq(b.add("stone", 5), 3, "solo caben 2 mas")
	assert_eq(b.total(), 12, "mochila llena")

func test_backpack_clear() -> void:
	var b := Backpack.new()
	b.add("wood", 4)
	b.clear()
	assert_eq(b.total(), 0, "vacia")

func test_backpack_dict_roundtrip() -> void:
	var b := Backpack.new()
	b.add("herb", 3)
	assert_eq(Backpack.from_dict(b.to_dict()).items, {"herb": 3}, "ida y vuelta")

func test_begin_moves_shells_into_expedition() -> void:
	var s := _started()
	assert_true(Expedition.is_active(s), "activa")
	assert_eq(s["shells"], 0, "los 12 cartuchos salen de casa")
	assert_eq(s["expedition"]["shells"], 12, "los lleva encima")

func test_begin_carries_at_most_max_shells() -> void:
	var s := SaveGame.default_state()
	s["shells"] = 40
	var out := Expedition.begin(s, 1)
	assert_eq(out["expedition"]["shells"], Expedition.MAX_SHELLS, "tope")
	assert_eq(out["shells"], 40 - Expedition.MAX_SHELLS, "resto en casa")

func test_three_fields_per_expedition() -> void:
	var s := _started()
	var seen := 1
	var done := false
	while not done:
		var r := Expedition.advance_field(s)
		s = r["state"]
		done = r["done"]
		if not done:
			seen += 1
	assert_eq(seen, 3, "tres campos")

func test_each_field_has_a_known_biome_and_own_seed() -> void:
	var s := _started(99)
	var seeds := {}
	for i in 3:
		assert_true(Expedition.current_biome(s) in ["meadow", "swamp", "desert", "snow", "volcano"], "bioma")
		seeds[Expedition.field_seed(s)] = true
		s = Expedition.advance_field(s)["state"]
	assert_eq(seeds.size(), 3, "semillas distintas")

func test_survive_moves_items_to_farm_and_returns_shells() -> void:
	var s := _started()
	s = Expedition.collect(s, "wood", 3)["state"]
	s = Expedition.set_shells(s, 7)
	var out := Expedition.finish_survived(s)
	assert_eq(out["inventory"]["wood"], 3, "madera a la granja")
	assert_eq(out["shells"], 7, "cartuchos sobrantes vuelven")
	assert_true(not Expedition.is_active(out), "expedicion cerrada")

func test_collect_overflow_is_reported() -> void:
	var s := _started()
	var r := Expedition.collect(s, "stone", 20)
	assert_eq(r["overflow"], 8, "caben 12")

func test_death_clears_backpack_keeps_money_and_plots() -> void:
	var s := _started()
	s = Expedition.collect(s, "crystal", 4)["state"]
	var out := Expedition.finish_dead(s)
	assert_eq(out["money"], 50, "dinero intacto")
	assert_eq(out["inventory"], {}, "no gana botin")
	assert_eq(out["plots"][0]["crop"], "carrot", "cultivo sigue ahi")
	assert_true(not Expedition.is_active(out), "expedicion cerrada")

func test_death_never_leaves_player_without_shells() -> void:
	var s := SaveGame.default_state()
	s["shells"] = 0
	var out := Expedition.finish_dead(Expedition.begin(s, 3))
	assert_true(out["shells"] >= Expedition.MIN_SHELLS_AFTER_DEATH, "cartuchos minimos")

func test_day_advances_on_both_endings() -> void:
	var s := _started()
	assert_eq(Expedition.finish_survived(s)["day"], 2, "sobrevivir")
	assert_eq(Expedition.finish_dead(s)["day"], 2, "morir")

func test_crops_grow_on_both_endings() -> void:
	var s := _started()
	assert_eq(Expedition.finish_survived(s)["plots"][0]["age"], 1, "crece al sobrevivir")
	assert_eq(Expedition.finish_dead(s)["plots"][0]["age"], 1, "crece al morir")

func test_resume_after_pause_does_not_duplicate_backpack() -> void:
	var s := _started()
	s = Expedition.collect(s, "herb", 5)["state"]
	var resumed := SaveGame.parse(SaveGame.serialize(s))
	assert_eq(resumed["expedition"]["backpack"], {"herb": 5}, "misma mochila")
	assert_eq(resumed["shells"], 0, "los cartuchos no se duplican")
	var out := Expedition.finish_survived(resumed)
	assert_eq(out["inventory"]["herb"], 5, "se entrega una sola vez")
	assert_eq(out["shells"], 12, "cartuchos una sola vez")

func test_finish_without_active_expedition_changes_only_nothing() -> void:
	var s := SaveGame.default_state()
	assert_eq(Expedition.finish_survived(s), s, "sin expedicion no pasa nada")
