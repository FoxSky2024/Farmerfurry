extends "res://tests/test_base.gd"

const VirtualJoystick = preload("res://scripts/ui/virtual_joystick.gd")

func _stick() -> Control:
	var j: Control = VirtualJoystick.new()
	j.center = Vector2(100, 100)
	j.radius = 60.0
	j.zone = Rect2(0, 0, 400, 400)
	return j

func test_vector_is_clamped_to_unit_length() -> void:
	assert_eq(VirtualJoystick.compute_vector(Vector2.ZERO, Vector2(300, 0), 60.0), Vector2(1, 0), "limite")

func test_vector_inside_radius_is_proportional() -> void:
	assert_eq(VirtualJoystick.compute_vector(Vector2.ZERO, Vector2(30, 0), 60.0), Vector2(0.5, 0), "mitad")

func test_ignores_second_finger() -> void:
	var j := _stick()
	j.touch_down(0, Vector2(100, 100))
	j.touch_move(1, Vector2(160, 100))
	assert_eq(j.direction, Vector2.ZERO, "el segundo dedo no mueve")
	j.touch_move(0, Vector2(160, 100))
	assert_eq(j.direction, Vector2(1, 0), "el primer dedo si")
	j.free()

func test_release_resets_direction() -> void:
	var j := _stick()
	j.touch_down(0, Vector2(100, 100))
	j.touch_move(0, Vector2(160, 100))
	j.touch_up(0)
	assert_eq(j.direction, Vector2.ZERO, "suelta")
	j.free()

func test_release_of_other_finger_keeps_direction() -> void:
	var j := _stick()
	j.touch_down(0, Vector2(100, 100))
	j.touch_move(0, Vector2(160, 100))
	j.touch_up(1)
	assert_eq(j.direction, Vector2(1, 0), "otro dedo suelta")
	j.free()

func test_touch_outside_zone_is_ignored() -> void:
	var j := _stick()
	j.touch_down(0, Vector2(900, 900))
	j.touch_move(0, Vector2(960, 900))
	assert_eq(j.direction, Vector2.ZERO, "fuera de la zona")
	j.free()
