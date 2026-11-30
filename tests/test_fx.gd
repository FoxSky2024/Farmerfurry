extends "res://tests/test_base.gd"

const ScreenShake = preload("res://scripts/fx/screen_shake.gd")
const HitFlash = preload("res://scripts/fx/hit_flash.gd")

func test_shake_is_zero_after_duration() -> void:
	assert_eq(ScreenShake.offset(0.5, 4.0, 0.5), Vector2.ZERO, "termino")
	assert_eq(ScreenShake.offset(2.0, 4.0, 0.5), Vector2.ZERO, "mucho despues")

func test_shake_magnitude_bounded_by_intensity() -> void:
	for i in 100:
		var t := i * 0.004
		assert_true(ScreenShake.offset(t, 4.0, 0.5).length() <= 4.0 + 0.0001, "dentro del limite")

func test_shake_decays() -> void:
	var early := ScreenShake.offset(0.01, 4.0, 0.5).length()
	var late := ScreenShake.offset(0.45, 4.0, 0.5).length()
	assert_true(late < early, "se apaga con el tiempo")

func test_shake_with_zero_duration_is_zero() -> void:
	assert_eq(ScreenShake.offset(0.0, 4.0, 0.0), Vector2.ZERO, "sin duracion")

func test_flash_is_white_when_finished() -> void:
	assert_eq(HitFlash.modulate_for(0.0, 0.2), Color.WHITE, "sin parpadeo")

func test_flash_is_brighter_than_white_at_start() -> void:
	assert_true(HitFlash.modulate_for(0.2, 0.2).r > 1.0, "destello")

func test_flash_fades_monotonically() -> void:
	assert_true(HitFlash.modulate_for(0.15, 0.2).r > HitFlash.modulate_for(0.05, 0.2).r, "se apaga")
