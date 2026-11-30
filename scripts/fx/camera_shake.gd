extends Camera2D
## Camara que se sacude con kick(intensidad, duracion).

const ScreenShake = preload("res://scripts/fx/screen_shake.gd")

var _t := 99.0
var _intensity := 0.0
var _duration := 0.0

func kick(intensity: float, duration: float) -> void:
	if intensity >= _intensity * (1.0 - _t / maxf(_duration, 0.001)) or _t >= _duration:
		_t = 0.0
		_intensity = intensity
		_duration = duration

func _process(delta: float) -> void:
	_t += delta
	offset = ScreenShake.offset(_t, _intensity, _duration)
