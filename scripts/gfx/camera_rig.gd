extends Camera3D
## Camara fija inclinada que sigue al objetivo con suavizado, limitada a un rectangulo (x, z) y con temblor.

var target: Node3D
var bounds := Rect2(-1000, -1000, 2000, 2000)
var offset := Vector3(0, 12.0, 9.5)
var _shake := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	fov = 52.0
	near = 2.0
	far = 110.0
	rotation_degrees = Vector3(-52.0, 0.0, 0.0)
	current = true
	_rng.randomize()

func snap() -> void:
	if target != null:
		global_position = _wanted()

func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)

func _wanted() -> Vector3:
	var p := target.global_position
	var x := clampf(p.x, bounds.position.x, bounds.end.x)
	var z := clampf(p.z, bounds.position.y, bounds.end.y)
	return Vector3(x, 0, z) + offset

func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	global_position = global_position.lerp(_wanted(), 1.0 - exp(-8.0 * delta))
	_shake = maxf(_shake - delta * 2.5, 0.0)
	if _shake > 0.0:
		h_offset = _rng.randf_range(-1.0, 1.0) * _shake * 0.35
		v_offset = _rng.randf_range(-1.0, 1.0) * _shake * 0.35
	else:
		h_offset = 0.0
		v_offset = 0.0
