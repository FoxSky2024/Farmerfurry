extends "res://tests/test_base.gd"

func test_runner_works() -> void:
	assert_eq(1 + 1, 2, "suma")
