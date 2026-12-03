extends "res://tests/test_base.gd"

const SettingsData = preload("res://scripts/core/settings_data.gd")

func test_defaults_exist_for_every_section() -> void:
	var d := SettingsData.defaults()
	for k in ["crt", "crt_curvature", "crt_scanlines", "crt_noise", "resolution_shrink", "shadows", "particles", "bloom", "tilt_shift", "outline"]:
		assert_true(d.has(k), "falta %s" % k)

func test_merge_ignores_unknown_keys_and_clamps_values() -> void:
	var s := SettingsData.merge({"crt_curvature": 99.0, "nonsense": 1, "resolution_shrink": 0})
	assert_true(not s.has("nonsense"), "sin claves raras")
	assert_eq(s["crt_curvature"], SettingsData.RANGES["crt_curvature"][1], "tope maximo")
	assert_eq(s["resolution_shrink"], SettingsData.RANGES["resolution_shrink"][0], "tope minimo")

func test_step_moves_a_value_by_its_step_and_stops_at_the_limits() -> void:
	var s := SettingsData.defaults()
	var before: float = s["crt_noise"]
	s = SettingsData.step(s, "crt_noise", 1)
	assert_true(s["crt_noise"] > before, "sube")
	for i in 100:
		s = SettingsData.step(s, "crt_noise", 1)
	assert_eq(s["crt_noise"], SettingsData.RANGES["crt_noise"][1], "no pasa del maximo")

func test_toggle_flips_booleans() -> void:
	var s := SettingsData.toggle(SettingsData.defaults(), "bloom")
	assert_true(s["bloom"] != SettingsData.defaults()["bloom"], "cambia")

func test_button_layout_defaults_and_moves() -> void:
	var s := SettingsData.defaults()
	assert_eq(SettingsData.button_center(s, "use", Vector2(100, 100)), Vector2(100, 100), "por defecto")
	s = SettingsData.move_button(s, "use", Vector2(300, 400))
	assert_eq(SettingsData.button_center(s, "use", Vector2(100, 100)), Vector2(300, 400), "movido")
	s = SettingsData.reset_buttons(s)
	assert_eq(SettingsData.button_center(s, "use", Vector2(100, 100)), Vector2(100, 100), "reiniciado")

func test_moved_buttons_stay_on_screen() -> void:
	var s := SettingsData.move_button(SettingsData.defaults(), "use", Vector2(-50, 9999))
	var c := SettingsData.button_center(s, "use", Vector2.ZERO)
	assert_true(c.x >= 0.0 and c.y <= 720.0, "dentro de la pantalla")

func test_scale_is_clamped() -> void:
	var s := SettingsData.set_button_scale(SettingsData.defaults(), "use", 9.0)
	assert_eq(SettingsData.button_scale(s, "use"), SettingsData.BUTTON_SCALE_MAX, "tope")
