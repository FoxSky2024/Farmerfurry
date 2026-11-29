extends Control
## Joystick virtual flotante: aparece donde se toca dentro de `zone`.
## Solo responde al dedo que lo toco primero. Alimenta las acciones move_*.

const InputSetup = preload("res://scripts/core/input_setup.gd")

signal moved(direction: Vector2)

var center := Vector2.ZERO
var radius := 70.0
var zone := Rect2(0, 0, 640, 720)
var direction := Vector2.ZERO
var _finger := -1

static func compute_vector(c: Vector2, touch: Vector2, r: float) -> Vector2:
	return ((touch - c) / r).limit_length(1.0)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func touch_down(index: int, pos: Vector2) -> void:
	if _finger != -1 or not zone.has_point(pos):
		return
	_finger = index
	center = pos
	_set_direction(Vector2.ZERO)

func touch_move(index: int, pos: Vector2) -> void:
	if index != _finger:
		return
	_set_direction(compute_vector(center, pos, radius))

func touch_up(index: int) -> void:
	if index != _finger:
		return
	_finger = -1
	_set_direction(Vector2.ZERO)

func _set_direction(d: Vector2) -> void:
	direction = d
	InputSetup.ensure()
	for pair in [["move_left", -d.x], ["move_right", d.x], ["move_up", -d.y], ["move_down", d.y]]:
		var s: float = maxf(pair[1], 0.0)
		if s > 0.0:
			Input.action_press(pair[0], s)
		else:
			Input.action_release(pair[0])
	moved.emit(d)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_down(event.index, event.position)
		else:
			touch_up(event.index)
	elif event is InputEventScreenDrag:
		touch_move(event.index, event.position)

func _draw() -> void:
	if _finger == -1:
		draw_arc(Vector2(170, 560), radius, 0.0, TAU, 40, Color(1, 1, 1, 0.18), 3.0)
		return
	draw_circle(center, radius, Color(1, 1, 1, 0.10))
	draw_arc(center, radius, 0.0, TAU, 40, Color(1, 1, 1, 0.35), 3.0)
	draw_circle(center + direction * radius, radius * 0.42, Color(1, 1, 1, 0.45))
