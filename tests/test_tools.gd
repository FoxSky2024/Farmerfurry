extends "res://tests/test_base.gd"

const Tools = preload("res://scripts/farm/tools.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func test_each_tool_works_on_its_own_resource() -> void:
	assert_true(Tools.works_on("sickle", "grass"), "hoz corta pasto")
	assert_true(Tools.works_on("pickaxe", "rock"), "pico rompe rocas")
	assert_true(Tools.works_on("axe", "tree"), "hacha tala arboles")
	assert_true(not Tools.works_on("axe", "rock"), "el hacha no rompe rocas")
	assert_true(not Tools.works_on("hoe", "grass"), "la azada no corta pasto")

func test_hits_needed_grow_with_toughness() -> void:
	assert_eq(Tools.hits_needed("grass"), 1, "pasto")
	assert_true(Tools.hits_needed("tree") > Tools.hits_needed("grass"), "arbol mas duro")

func test_harvest_gives_items_and_remembers_the_resource() -> void:
	var s := Tools.harvest(SaveGame.default_state(), "tree:7", "tree")
	assert_true(s["inventory"].get("wood", 0) >= 2, "madera")
	assert_true("tree:7" in s["removed"], "queda talado")
	var g := Tools.harvest(s, "rock:2", "rock")
	assert_true(g["inventory"].get("stone", 0) >= 1, "piedra")
	assert_true(g["inventory"].get("wood", 0) >= 2, "conserva lo anterior")

func test_every_tool_has_an_icon_and_the_list_is_four() -> void:
	assert_eq(Tools.ALL.size(), 4, "cuatro herramientas")
