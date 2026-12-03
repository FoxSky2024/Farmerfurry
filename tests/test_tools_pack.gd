extends "res://tests/test_base.gd"

const Tools = preload("res://scripts/farm/tools.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")
const Economy = preload("res://scripts/farm/economy.gd")
const Placement = preload("res://scripts/farm/placement.gd")
const Trip = preload("res://scripts/farm/trip.gd")

func test_new_game_carries_every_tool_in_the_backpack() -> void:
	var s := SaveGame.default_state()
	for t in Tools.ALL:
		assert_eq(s["inventory"].get(t, 0), 1, "lleva %s" % t)

func test_old_saves_get_tools_added() -> void:
	var s := SaveGame.default_state()
	s["inventory"] = {"wood": 2}
	s = Tools.ensure_owned(s)
	assert_eq(s["inventory"]["wood"], 2, "conserva lo demas")
	assert_eq(s["inventory"]["rod"], 1, "cana")

func test_tools_are_not_sold_or_dropped() -> void:
	var s := SaveGame.default_state()
	s = Economy.sell_all(s)
	assert_eq(s["inventory"].get("axe", 0), 1, "no se venden")
	assert_true(not Placement.droppable("axe"), "no se tiran")
	assert_true(Placement.droppable("wood"), "lo demas si")

func test_dying_in_the_forest_keeps_tools() -> void:
	var s := Trip.begin(SaveGame.default_state())
	s = Trip.die(s)
	assert_eq(s["inventory"].get("pickaxe", 0), 1, "la mochila conserva herramientas")

func test_cycle_goes_through_owned_tools_only() -> void:
	var s := SaveGame.default_state()
	s["tool"] = "hoe"
	assert_eq(Tools.cycle(s, 1), "sickle", "siguiente")
	assert_eq(Tools.cycle(s, -1), "rod", "anterior da la vuelta")
	s["inventory"].erase("sickle")
	assert_eq(Tools.cycle(s, 1), "pickaxe", "salta las que no tienes")

func test_forest_resources_use_same_rules() -> void:
	var s := Trip.begin(SaveGame.default_state())
	s = Tools.harvest_trip(s, "tree")
	assert_eq(s["inventory"]["wood"], 2, "madera")
	assert_eq(s["trip"]["wood"], 2, "queda apuntada en la salida")
