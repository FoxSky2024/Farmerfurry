extends "res://tests/test_base.gd"

const Resources3D = preload("res://scripts/farm3d/resources3d.gd")

func test_farm_spawns_grass_rocks_and_trees() -> void:
	var world := Node3D.new()
	var r := Resources3D.new()
	r.build(world, [], 0.06)
	var kinds := {}
	for e in r.entries:
		kinds[e["kind"]] = kinds.get(e["kind"], 0) + 1
	assert_true(kinds.get("grass", 0) > 20 and kinds.get("rock", 0) > 4 and kinds.get("tree", 0) > 3, "hay de todo: %s" % str(kinds))
	world.free()

func test_removed_resources_do_not_come_back() -> void:
	var world := Node3D.new()
	var r := Resources3D.new()
	r.build(world, ["tree:0", "rock:1"], 0.06)
	for e in r.entries:
		assert_true(e["id"] != "tree:0" and e["id"] != "rock:1", "no reaparece " + e["id"])
	world.free()

func test_nearest_only_finds_what_the_tool_works_on() -> void:
	var world := Node3D.new()
	var r := Resources3D.new()
	r.build(world, [], 0.06)
	var tree: Dictionary = {}
	for e in r.entries:
		if e["kind"] == "tree":
			tree = e
			break
	var at: Vector3 = tree["node"].position
	assert_eq(r.nearest(at, "axe", 1.0)["id"], tree["id"], "el hacha encuentra el arbol")
	assert_true(r.nearest(at, "pickaxe", 0.3).is_empty(), "el pico no ve el arbol")
	world.free()
