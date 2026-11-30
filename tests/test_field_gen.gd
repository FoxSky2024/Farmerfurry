extends "res://tests/test_base.gd"

const FieldGen = preload("res://scripts/world/field_gen.gd")

const BIOMES := ["meadow", "swamp", "desert", "snow", "volcano"]

func test_same_seed_same_field() -> void:
	assert_eq(FieldGen.generate(42, "meadow"), FieldGen.generate(42, "meadow"), "determinista")

func test_different_seeds_differ() -> void:
	var a := FieldGen.generate(1, "meadow")
	var b := FieldGen.generate(2, "meadow")
	assert_true(a["cells"] != b["cells"], "campos distintos")

func test_exit_reachable_for_1000_seeds() -> void:
	var unreachable := 0
	for i in 1000:
		var f := FieldGen.generate(i, BIOMES[i % BIOMES.size()])
		if not FieldGen.is_reachable(f):
			unreachable += 1
	assert_eq(unreachable, 0, "campos sin camino")

func test_entrance_left_exit_right() -> void:
	var f := FieldGen.generate(7, "snow")
	assert_eq(f["entrance"].x, 0, "entrada a la izquierda")
	assert_eq(f["exit"].x, f["size"].x - 1, "salida a la derecha")
	assert_eq(f["cells"][f["entrance"].y][f["entrance"].x], 0, "entrada libre")
	assert_eq(f["cells"][f["exit"].y][f["exit"].x], 0, "salida libre")

func test_enemies_and_nodes_not_on_obstacles_or_each_other() -> void:
	for seed_value in 200:
		var f := FieldGen.generate(seed_value, "desert")
		var seen := {}
		for e in f["enemies"]:
			assert_eq(f["cells"][e["pos"].y][e["pos"].x], 0, "enemigo sobre obstaculo")
			assert_true(not seen.has(e["pos"]), "posicion repetida")
			seen[e["pos"]] = true
		for n in f["nodes"]:
			assert_eq(f["cells"][n["pos"].y][n["pos"].x], 0, "recurso sobre obstaculo")
			assert_true(not seen.has(n["pos"]), "posicion repetida")
			seen[n["pos"]] = true

func test_enemies_start_away_from_entrance() -> void:
	for seed_value in 100:
		var f := FieldGen.generate(seed_value, "volcano")
		for e in f["enemies"]:
			assert_true(e["pos"].x >= 8, "enemigo demasiado cerca de la entrada")

func test_enemy_and_resource_types_come_from_biome() -> void:
	var f := FieldGen.generate(5, "volcano")
	for e in f["enemies"]:
		assert_true(e["type"] in ["ember", "scorpion", "wolf"], "enemigo de volcan")
	for n in f["nodes"]:
		assert_true(n["item"] in ["stone", "crystal"], "recurso de volcan")

func test_unknown_biome_falls_back_to_meadow() -> void:
	var f := FieldGen.generate(3, "atlantis")
	assert_eq(f["biome"], "meadow", "plan b")

func test_custom_size_is_respected() -> void:
	var f := FieldGen.generate(3, "meadow", Vector2i(30, 16))
	assert_eq(f["size"], Vector2i(30, 16), "tamano")
	assert_eq(f["cells"].size(), 16, "filas")
	assert_eq(f["cells"][0].size(), 30, "columnas")

func test_enemy_count_between_8_and_13() -> void:
	for seed_value in 200:
		var n: int = FieldGen.generate(seed_value, "meadow")["enemies"].size()
		assert_true(n >= 8 and n <= 13, "enemigos fuera de rango: %d" % n)
