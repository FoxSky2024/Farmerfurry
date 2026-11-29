extends Node2D
## Una parcela de cultivo: tierra plana bajo el jugador y la planta que se ordena por profundidad.

const Sprites = preload("res://scripts/core/sprites.gd")
const CropLogic = preload("res://scripts/farm/crop_logic.gd")

## Borde fino para distinguir cada parcela de sus vecinas.
class Border extends Node2D:
	func _init() -> void:
		z_index = -4

	func _draw() -> void:
		draw_rect(Rect2(-15.5, -31.5, 31, 31), Color(0.22, 0.14, 0.08, 0.85), false, 1.0)

var index := 0
var _soil: Sprite2D
var _crop: Sprite2D

func _ready() -> void:
	_soil = Sprite2D.new()
	_soil.centered = false
	_soil.position = Vector2(-16, -32)
	_soil.z_index = -5
	add_child(_soil)
	add_child(Border.new())
	_crop = Sprite2D.new()
	_crop.centered = false
	_crop.position = Vector2(-16, -32)
	add_child(_crop)
	add_to_group("plots")

func refresh(plot: Dictionary) -> void:
	_soil.texture = Sprites.tex("tile_dirt" if plot["state"] == "empty" else "tile_tilled")
	var stage := CropLogic.stage(plot)
	if stage < 0:
		_crop.texture = null
	else:
		_crop.texture = Sprites.tex("crop_%s_%d" % [plot["crop"], stage])
