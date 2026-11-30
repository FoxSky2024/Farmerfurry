extends Node3D
## Una parcela de 2 x 2 m: tierra y, encima, la planta segun su etapa.

const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const CropLogic = preload("res://scripts/farm/crop_logic.gd")

var index := 0
var _soil: MeshInstance3D
var _crop: MeshInstance3D
var _shown := ""

func refresh(plot: Dictionary) -> void:
	var kind := "dirt" if plot["state"] == "empty" else "dirt"
	var tint := Color("a48560") if plot["state"] == "empty" else Color("5e4128")
	if plot["watered"] and plot["state"] != "empty":
		tint = Color("3f2c1b")
	var stage := CropLogic.stage(plot)
	var key := "%s|%d|%s" % [tint.to_html(), stage, plot.get("crop", "")]
	if key == _shown:
		return
	_shown = key
	if _soil != null:
		_soil.queue_free()
	if _crop != null:
		_crop.queue_free()
		_crop = null
	var b := LowPoly.new()
	b.add_box(Vector3(1.8, 0.12, 1.8), Vector3.ZERO, Color.WHITE)
	_soil = Models.node(b, kind, tint)
	add_child(_soil)
	if stage >= 0:
		_crop = Models.node(Models.crop(plot["crop"], stage))
		_crop.position.y = 0.12
		_crop.scale = Vector3.ONE * 1.8
		add_child(_crop)
