extends "res://tests/test_base.gd"

const Roll = preload("res://scripts/player/roll.gd")

func test_cannot_roll_while_rolling_or_on_cooldown() -> void:
	assert_true(Roll.can_roll(0.0, 0.0), "libre")
	assert_true(not Roll.can_roll(0.0, 0.2), "ya rodando")
	assert_true(not Roll.can_roll(0.3, 0.0), "enfriando")

func test_invulnerable_only_during_the_first_part_of_the_roll() -> void:
	assert_true(Roll.invulnerable(0.1), "al inicio")
	assert_true(not Roll.invulnerable(Roll.DURATION - 0.01), "al final ya no")
	assert_true(not Roll.invulnerable(0.0), "no rodando")

func test_roll_speed_decays_but_stays_positive_until_the_end() -> void:
	assert_true(Roll.speed_at(0.02) > Roll.speed_at(Roll.DURATION - 0.05), "frena")
	assert_true(Roll.speed_at(Roll.DURATION - 0.05) > 0.0, "sigue avanzando")
	assert_eq(Roll.speed_at(0.0), 0.0, "sin rodar no hay velocidad")

func test_roll_goes_where_you_move_else_where_you_face() -> void:
	assert_eq(Roll.direction(Vector2(0, 1), Vector2(1, 0)), Vector2(0, 1), "hacia donde te mueves")
	assert_eq(Roll.direction(Vector2.ZERO, Vector2(1, 0)), Vector2(1, 0), "o hacia donde miras")
