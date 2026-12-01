extends "res://tests/test_base.gd"

const DayCycle = preload("res://scripts/world/day_cycle.gd")

func _lum(c: Color) -> float:
	return c.r * 0.3 + c.g * 0.59 + c.b * 0.11

func test_clock_wraps_after_a_full_day() -> void:
	var t := DayCycle.advance(0.9, DayCycle.DAY_SECONDS * 0.25)
	assert_true(absf(t - 0.15) < 0.0001, "da la vuelta: %f" % t)

func test_noon_is_bright_and_midnight_is_dark() -> void:
	assert_true(DayCycle.daylight(0.5) > 0.99, "mediodia")
	assert_true(DayCycle.daylight(0.0) < 0.01, "medianoche")

func test_night_flag() -> void:
	assert_true(DayCycle.is_night(0.0), "medianoche es noche")
	assert_true(DayCycle.is_night(0.95), "casi amanecer sigue siendo noche")
	assert_true(not DayCycle.is_night(0.5), "mediodia no es noche")

func test_ambient_and_fog_get_darker_at_night() -> void:
	assert_true(_lum(DayCycle.ambient(0.0)) < _lum(DayCycle.ambient(0.5)), "ambiente")
	var base := Color(0.7, 0.75, 0.78)
	assert_true(_lum(DayCycle.fog_color(0.0, base)) < _lum(DayCycle.fog_color(0.5, base)) * 0.3, "niebla")

func test_sun_travels_east_to_west_and_is_highest_at_noon() -> void:
	var morning := DayCycle.sun_angles(0.32)
	var noon := DayCycle.sun_angles(0.5)
	var evening := DayCycle.sun_angles(0.68)
	assert_true(noon.x < morning.x and noon.x < evening.x, "mas inclinado hacia abajo a mediodia")
	assert_true(morning.y != evening.y, "cambia de lado")

func test_light_energy_never_zero_so_moon_still_lights() -> void:
	assert_true(DayCycle.sun_energy(0.0) > 0.0, "luna")
	assert_true(DayCycle.sun_energy(0.5) > DayCycle.sun_energy(0.0), "dia mas fuerte")
