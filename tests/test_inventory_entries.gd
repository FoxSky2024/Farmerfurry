extends "res://tests/test_base.gd"

const Inv = preload("res://scripts/farm/placement.gd")

func test_entries_list_items_and_seeds() -> void:
	var s := {"inventory": {"wood": 2, "hive": 1}, "seeds": {"carrot": 3, "wheat": 0}}
	var e := Inv.entries(s)
	assert_eq(e.size(), 3, "dos objetos y una semilla (las de 0 no salen)")
	assert_eq(e[0]["item"], "hive")
	assert_eq(e[2]["seed"], "carrot")
	assert_eq(e[2]["count"], 3)

func test_labels() -> void:
	assert_eq(Inv.label_for({"item": "hive", "seed": "", "count": 1}), "Panal")
	assert_eq(Inv.label_for({"item": "", "seed": "carrot", "count": 1}), "Semillas de Zanahoria")
