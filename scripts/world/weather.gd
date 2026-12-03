extends RefCounted
## El tiempo atmosferico: despejado, lluvia y tormenta. Cambia solo y sin guardarse.

var kind := "clear"
var _left := 90.0
var _rain := 0.0
var _rng: RandomNumberGenerator
var _bolt_wait := 4.0
var _bolt := false

func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng
	_left = rng.randf_range(60.0, 120.0)

func set_kind(k: String) -> void:
	kind = k
	_left = _rng.randf_range(40.0, 80.0)

func target() -> float:
	return {"clear": 0.0, "rain": 0.55, "storm": 1.0}[kind]

const RAMP_SPEED := 0.03   # tarda ~20-35 s en llegar a lluvia o tormenta completas

## 0 (nada) a 1 (aguacero de tormenta). La rampa lineal se suaviza con una curva "smoothstep"
## para que la lluvia empiece como llovizna y termine apagandose, sin cambios bruscos.
func rain_amount() -> float:
	return _rain * _rain * (3.0 - 2.0 * _rain)

func is_raining() -> bool:
	return rain_amount() > 0.1

func step(delta: float) -> void:
	_rain = move_toward(_rain, target(), delta * RAMP_SPEED)
	_left -= delta
	if _left <= 0.0:
		_next()
	if kind == "storm":
		_bolt_wait -= delta
		if _bolt_wait <= 0.0:
			_bolt = true
			_bolt_wait = _rng.randf_range(3.0, 9.0)

func _next() -> void:
	match kind:
		"clear":
			set_kind("storm" if _rng.randf() < 0.25 else "rain")
		"rain":
			set_kind("storm" if _rng.randf() < 0.3 else "clear")
		_:
			set_kind("rain")
	if kind == "clear":
		_left = _rng.randf_range(60.0, 150.0)

## true una sola vez por cada rayo.
func take_lightning() -> bool:
	var b := _bolt
	_bolt = false
	return b
