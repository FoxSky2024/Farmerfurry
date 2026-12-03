extends "res://tests/test_base.gd"

const Gen = preload("res://scripts/world/outskirts_gen.gd")

func _pt(e) -> Vector2:
	return Vector2(e["x"], e["z"])

func test_same_seed_gives_same_world() -> void:
	var a := Gen.generate(42)
	var b := Gen.generate(42)
	assert_eq(a["trees"].size(), b["trees"].size(), "mismos arboles")
	assert_eq(a["trees"][0], b["trees"][0], "mismo primer arbol")
	assert_true(Gen.generate(43)["trees"][0] != a["trees"][0], "otra semilla, otro mundo")

func test_has_everything_the_player_can_gather_or_fight() -> void:
	var w := Gen.generate(7)
	for k in ["trees", "rocks", "tufts", "bushes", "ponds", "slimes"]:
		assert_true(w[k].size() > 3, "hay %s" % k)

func test_nothing_is_inside_the_farm_or_its_gates() -> void:
	var w := Gen.generate(7)
	for k in ["trees", "rocks", "bushes", "logs"]:
		for e in w[k]:
			assert_true(not Gen.FARM.grow(1.5).has_point(_pt(e)), "%s dentro de la granja" % k)
			for c in Gen.corridors():
				assert_true(not c.has_point(_pt(e)), "%s tapa una puerta" % k)

func test_ponds_are_separate_and_clear_of_solids() -> void:
	var w := Gen.generate(7)
	var ponds: Array = w["ponds"]
	for i in ponds.size():
		for j in range(i + 1, ponds.size()):
			assert_true(not ponds[i].grow(3.0).intersects(ponds[j]), "estanques separados")
		for k in ["trees", "rocks"]:
			for e in w[k]:
				assert_true(not ponds[i].grow(0.8).has_point(_pt(e)), "%s en el agua" % k)

func test_everything_stays_inside_the_world() -> void:
	var w := Gen.generate(7)
	for k in ["trees", "rocks", "tufts", "slimes"]:
		for e in w[k]:
			var p: Vector2 = e if e is Vector2 else _pt(e)
			assert_true(Gen.BOUNDS.has_point(p), "%s fuera del mundo" % k)

func test_slimes_start_away_from_the_farm() -> void:
	var w := Gen.generate(7)
	for s in w["slimes"]:
		assert_true(not Gen.FARM.grow(10.0).has_point(s), "slime lejos de la granja")
