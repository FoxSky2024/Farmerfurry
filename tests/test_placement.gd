extends "res://tests/test_base.gd"

const Placement = preload("res://scripts/farm/placement.gd")
const Economy = preload("res://scripts/farm/economy.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _with(item: String, qty: int) -> Dictionary:
	var s := SaveGame.default_state()
	s["inventory"][item] = qty
	return s

func test_dropping_an_item_leaves_it_on_the_ground() -> void:
	var s := Placement.drop(_with("wood", 3), "wood", 1, Vector2(5, 6))
	assert_eq(s["inventory"]["wood"], 2, "una menos en la mochila")
	assert_eq(s["drops"].size(), 1, "un objeto en el suelo")
	assert_eq(s["drops"][0]["item"], "wood", "es madera")

func test_dropping_the_last_one_clears_the_slot() -> void:
	var s := Placement.drop(_with("wood", 1), "wood", 1, Vector2(5, 6))
	assert_true(not s["inventory"].has("wood"), "ya no hay hueco")

func test_cannot_drop_what_you_do_not_have() -> void:
	var s := _with("wood", 1)
	assert_eq(Placement.drop(s, "stone", 1, Vector2.ZERO), s, "nada que tirar")

func test_dropping_a_hive_places_it() -> void:
	var s := Placement.drop(_with("hive", 1), "hive", 1, Vector2(7, 8))
	assert_eq(s["hives"].size(), 1, "panal colocado")
	assert_eq(s["drops"].size(), 0, "no queda como objeto suelto")

func test_picking_up_returns_items_to_the_backpack() -> void:
	var s := Placement.drop(_with("stone", 1), "stone", 1, Vector2(2, 2))
	var back := Placement.pickup_drop(s, s["drops"][0]["id"])
	assert_eq(back["inventory"]["stone"], 1, "recogida")
	assert_eq(back["drops"].size(), 0, "ya no esta en el suelo")

func test_picking_up_a_hive() -> void:
	var s := Placement.drop(_with("hive", 1), "hive", 1, Vector2(7, 8))
	var back := Placement.pickup_hive(s, 0)
	assert_eq(back["inventory"]["hive"], 1, "panal de vuelta")
	assert_eq(back["hives"].size(), 0, "sin panal en el suelo")

func test_beehive_can_be_bought_and_is_not_sold_with_the_harvest() -> void:
	var s := SaveGame.default_state()
	s["money"] = 100
	var bought := Economy.buy_item(s, "hive")
	assert_eq(bought["inventory"]["hive"], 1, "panal comprado")
	assert_true(bought["money"] < 100, "costo dinero")
	assert_eq(Economy.sell_all(bought)["inventory"]["hive"], 1, "vender la cosecha no vende el panal")

func test_inventory_lists_items_in_a_stable_order_with_icons() -> void:
	assert_eq(Placement.item_list({"wood": 2, "carrot": 1, "hive": 1}), ["carrot", "hive", "wood"], "orden alfabetico")
	assert_eq(Placement.icon_for("carrot"), "carrot", "cultivo usa su icono")
	assert_eq(Placement.icon_for("hive"), "hive", "panal")
	assert_eq(Placement.icon_for("lo-que-sea"), "seed", "icono de reserva")
