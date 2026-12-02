extends "res://tests/test_base.gd"

const ForestGen = preload("res://scripts/world/forest_gen.gd")

func test_same_seed_same_forest() -> void:
	assert_eq(ForestGen.generate(42), ForestGen.generate(42), "determinista")

func test_different_seeds_differ() -> void:
	assert_true(ForestGen.generate(1)["cells"] != ForestGen.generate(2)["cells"], "bosques distintos")

func test_exit_reachable_for_500_seeds() -> void:
	var bad := 0
	for i in 500:
		if not ForestGen.is_reachable(ForestGen.generate(i)):
			bad += 1
	assert_eq(bad, 0, "bosques sin camino")

func test_entrance_left_exit_right_and_free() -> void:
	var f := ForestGen.generate(7)
	assert_eq(f["entrance"].x, 0, "entrada a la izquierda")
	assert_eq(f["exit"].x, f["size"].x - 1, "salida a la derecha")
	assert_eq(f["cells"][f["entrance"].y][f["entrance"].x], 0, "entrada libre")
	assert_eq(f["cells"][f["exit"].y][f["exit"].x], 0, "salida libre")

func test_things_never_on_obstacles_or_each_other() -> void:
	for seed_value in 200:
		var f := ForestGen.generate(seed_value)
		var seen := {}
		for e in f["enemies"]:
			assert_eq(f["cells"][e["pos"].y][e["pos"].x], 0, "enemigo sobre obstaculo")
			assert_true(not seen.has(e["pos"]), "posicion repetida")
			seen[e["pos"]] = true
		for n in f["nodes"]:
			assert_eq(f["cells"][n["pos"].y][n["pos"].x], 0, "recurso sobre obstaculo")
			assert_true(not seen.has(n["pos"]), "posicion repetida")
			seen[n["pos"]] = true

func test_enemies_start_away_from_entrance_and_come_from_the_forest() -> void:
	for seed_value in 100:
		for e in ForestGen.generate(seed_value)["enemies"]:
			assert_true(e["pos"].x >= 8, "enemigo demasiado cerca de la entrada")
			assert_true(e["type"] in ["slime", "wolf", "mushroom"], "enemigo de bosque")

func test_enemy_count_and_resources() -> void:
	for seed_value in 100:
		var f := ForestGen.generate(seed_value)
		assert_true(f["enemies"].size() >= 8 and f["enemies"].size() <= 13, "enemigos fuera de rango")
		for n in f["nodes"]:
			assert_true(n["item"] in ["wood", "herb", "stone"], "recurso de bosque")

func test_grass_is_decoration_on_free_cells() -> void:
	var f := ForestGen.generate(9)
	assert_true(f["grass"].size() > 10, "hay cesped")
	for g in f["grass"]:
		assert_eq(f["cells"][g.y][g.x], 0, "cesped sobre obstaculo")
