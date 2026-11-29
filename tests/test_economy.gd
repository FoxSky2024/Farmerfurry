extends "res://tests/test_base.gd"

const Economy = preload("res://scripts/farm/economy.gd")
const SaveGame = preload("res://scripts/core/save_game.gd")

func _state(money: int) -> Dictionary:
	var s := SaveGame.default_state()
	s["money"] = money
	return s

func test_buy_seed_deducts_money() -> void:
	var s := Economy.buy_seed(_state(20), "carrot")
	assert_eq(s["money"], 16, "zanahoria cuesta 4")
	assert_eq(s["seeds"]["carrot"], 4, "3 iniciales + 1")

func test_buy_seed_without_money_changes_nothing() -> void:
	var before := _state(3)
	assert_eq(Economy.buy_seed(before, "carrot"), before, "sin dinero")

func test_buy_unknown_seed_changes_nothing() -> void:
	var before := _state(500)
	assert_eq(Economy.buy_seed(before, "banana"), before, "semilla desconocida")

func test_sell_all_adds_money_and_empties_inventory() -> void:
	var s := _state(0)
	s["inventory"] = {"carrot": 2, "wood": 3}
	var out := Economy.sell_all(s)
	assert_eq(out["money"], 2 * 12 + 3 * 3, "2 zanahorias y 3 maderas")
	assert_eq(out["inventory"], {}, "inventario vacio")

func test_sell_all_keeps_unsellable_items() -> void:
	var s := _state(0)
	s["inventory"] = {"shell": 4, "herb": 1}
	var out := Economy.sell_all(s)
	assert_eq(out["money"], 5, "solo la hierba")
	assert_eq(out["inventory"], {"shell": 4}, "los cartuchos se quedan")

func test_sell_all_on_empty_inventory_changes_nothing() -> void:
	var s := _state(9)
	assert_eq(Economy.sell_all(s), s, "nada que vender")

func test_buy_shells_adds_five_for_ten() -> void:
	var s := Economy.buy_shells(_state(25))
	assert_eq(s["money"], 15, "10 monedas")
	assert_eq(s["shells"], SaveGame.default_state()["shells"] + 5, "5 cartuchos")

func test_buy_shells_without_money_changes_nothing() -> void:
	var before := _state(9)
	assert_eq(Economy.buy_shells(before), before, "sin dinero")

func test_upgrade_shotgun_costs_80_times_level() -> void:
	var s := Economy.upgrade_shotgun(_state(200))
	assert_eq(s["shotgun_level"], 2, "nivel 2")
	assert_eq(s["money"], 120, "costo 80")
	assert_eq(Economy.upgrade_cost(2), 160, "nivel 2 cuesta 160")

func test_upgrade_shotgun_without_money_changes_nothing() -> void:
	var before := _state(79)
	assert_eq(Economy.upgrade_shotgun(before), before, "sin dinero")
