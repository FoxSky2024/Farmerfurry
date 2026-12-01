extends "res://tests/test_base.gd"

const Enemy3D = preload("res://scripts/combat/enemy3d.gd")

var _deaths := 0

func _count(_pos: Vector3, _drop: String) -> void:
	_deaths += 1

func test_overkill_pellets_kill_and_drop_only_once() -> void:
	var e := Enemy3D.new()
	e.setup("slime")
	e.died.connect(_count)
	_deaths = 0
	for i in 6:
		e.take_damage(1, Vector3(-3, 0, 0))
	assert_eq(_deaths, 1, "una sola muerte aunque lleguen 6 perdigones")
	e.free()
