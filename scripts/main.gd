extends Node
## Director del juego: por ahora solo existe la granja.

const InputSetup = preload("res://scripts/core/input_setup.gd")
const FarmScene = preload("res://scripts/farm3d/farm.gd")

func _ready() -> void:
	InputSetup.ensure()
	add_child(FarmScene.new())
