extends "res://tests/test_base.gd"

const GameData = preload("res://scripts/core/game_data.gd")

func test_only_the_slime_exists_for_now() -> void:
	assert_eq(GameData.enemies().keys(), ["slime"], "solo el slime")

func test_slime_hops_with_a_warning_and_a_rest() -> void:
	var e: Dictionary = GameData.enemies()["slime"]
	assert_true(e["windup"] >= 0.4, "avisa antes de saltar (para poder esquivar)")
	assert_true(e["rest"] >= 0.3, "descansa entre saltos")
	assert_true(e["hop_range"] >= 3.0 and e["hop_range"] <= 7.0, "salto de alcance razonable")
	assert_true(e["hp"] >= 1 and e["damage"] >= 1, "tiene vida y hace dano")
