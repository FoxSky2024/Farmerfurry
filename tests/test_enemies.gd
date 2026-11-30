extends "res://tests/test_base.gd"

const GameData = preload("res://scripts/core/game_data.gd")

func test_every_enemy_is_aggressive() -> void:
	for id in GameData.enemies():
		var e: Dictionary = GameData.enemies()[id]
		assert_true(e["speed"] >= 2.5, "%s es muy lento" % id)
		assert_true(e["attack_cooldown"] <= 0.8, "%s ataca poco" % id)
		assert_true(e["lunge_cooldown"] <= 3.0, "%s salta poco" % id)
		assert_true(e["damage"] >= 1, "%s no hace dano" % id)

func test_wolf_is_nearly_as_fast_as_the_cat() -> void:
	assert_true(GameData.enemies()["wolf"]["speed"] >= 5.5 * 0.95, "el lobo casi alcanza al gato")

func test_no_enemy_outruns_the_cat_by_much() -> void:
	for id in GameData.enemies():
		assert_true(GameData.enemies()[id]["speed"] <= 5.5 * 1.15, "%s es injusto" % id)
