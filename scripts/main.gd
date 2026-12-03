extends Node
## Director del juego: muestra la granja con su mundo abierto (ya no hay pantalla de bosque aparte).

const InputSetup = preload("res://scripts/core/input_setup.gd")
const FarmScene = preload("res://scripts/farm3d/farm.gd")

func _ready() -> void:
	InputSetup.ensure()
	add_child(FarmScene.new())
