extends Node
## Director del juego: la granja y el bosque, con un fundido a negro entre las dos.

const InputSetup = preload("res://scripts/core/input_setup.gd")
const FarmScene = preload("res://scripts/farm3d/farm.gd")
const ForestScene = preload("res://scripts/farm3d/forest.gd")

var _current: Node
var _fade: ColorRect

func _ready() -> void:
	InputSetup.ensure()
	var layer := CanvasLayer.new()
	layer.layer = 100
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	add_child(layer)
	_show_farm(false)

func _swap(next: Node) -> void:
	if is_instance_valid(_current):
		_current.queue_free()
		await _current.tree_exited
	_current = next
	add_child(next)

func _fade_to(a: float) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", a, 0.35)
	await tw.finished

func _show_farm(from_forest: bool) -> void:
	var farm: Node = FarmScene.new()
	farm.from_forest = from_forest
	farm.to_forest.connect(_go_forest)
	await _swap(farm)
	await _fade_to(0.0)

func _go_forest() -> void:
	await _fade_to(1.0)
	var forest: Node = ForestScene.new()
	forest.left.connect(_leave_forest)
	await _swap(forest)
	await _fade_to(0.0)

func _leave_forest(_survived: bool) -> void:
	await _fade_to(1.0)
	_show_farm(true)
