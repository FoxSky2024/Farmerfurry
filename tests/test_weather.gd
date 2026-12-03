extends "res://tests/test_base.gd"

const Weather = preload("res://scripts/world/weather.gd")

func _w(seed_value := 1) -> RefCounted:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return Weather.new(rng)

func test_starts_clear_without_rain() -> void:
	var w := _w()
	assert_eq(w.kind, "clear", "empieza despejado")
	assert_eq(w.rain_amount(), 0.0, "sin lluvia")

func test_rain_ramps_up_smoothly() -> void:
	var w := _w()
	w.set_kind("rain")
	w.step(0.5)
	var early: float = w.rain_amount()
	for i in 60:
		w.step(0.5)
	assert_true(early > 0.0 and early < w.rain_amount(), "sube poco a poco")
	assert_true(w.is_raining(), "llueve")

func test_storm_is_heavier_than_rain() -> void:
	var a := _w()
	var b := _w()
	a.set_kind("rain")
	b.set_kind("storm")
	for i in 80:
		a.step(0.5)
		b.step(0.5)
	assert_true(b.rain_amount() > a.rain_amount(), "la tormenta es mas fuerte")

func test_lightning_only_in_storms() -> void:
	var clear := _w()
	var storm := _w(3)
	storm.set_kind("storm")
	var strikes_clear := 0
	var strikes_storm := 0
	for i in 2000:
		clear.step(0.1)
		storm.set_kind("storm")
		storm.step(0.1)
		if clear.take_lightning():
			strikes_clear += 1
		if storm.take_lightning():
			strikes_storm += 1
	assert_eq(strikes_clear, 0, "sin rayos con buen tiempo")
	assert_true(strikes_storm > 3, "hay rayos en tormenta (%d)" % strikes_storm)

func test_weather_changes_by_itself_and_always_returns_to_clear() -> void:
	var w := _w(5)
	var seen := {}
	for i in 20000:
		w.step(0.5)
		seen[w.kind] = true
	assert_true(seen.has("rain") and seen.has("clear"), "alterna: %s" % str(seen.keys()))

func test_rain_starts_and_ends_gently() -> void:
	var w := _w()
	w.set_kind("rain")
	var prev: float = w.rain_amount()
	var worst := 0.0
	for i in 400:
		w.step(0.1)
		worst = maxf(worst, absf(w.rain_amount() - prev))
		prev = w.rain_amount()
	assert_true(worst < 0.006, "salto maximo por 0.1 s: %f" % worst)
	w.set_kind("clear")
	for i in 600:
		w.step(0.1)
		worst = maxf(worst, absf(w.rain_amount() - prev))
		prev = w.rain_amount()
	assert_true(worst < 0.006, "al terminar tambien es suave: %f" % worst)
	assert_true(w.rain_amount() < 0.01, "termina en cero")

func test_first_five_seconds_of_rain_are_just_a_drizzle() -> void:
	var w := _w()
	w.set_kind("rain")
	for i in 50:
		w.step(0.1)
	assert_true(w.rain_amount() < 0.08, "llovizna al inicio: %f" % w.rain_amount())
