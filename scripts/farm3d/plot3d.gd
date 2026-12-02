extends Node3D
## Una parcela de 2 x 2 m: cama con marco, surcos y el cultivo que tenga plantado.

const Models = preload("res://scripts/gfx/models.gd")
const CropLogic = preload("res://scripts/farm/crop_logic.gd")

const SOIL_TOP := 0.2           # altura de la cama sobre el suelo de la granja

static var _meshes := {}

var index := 0
var _bed: MeshInstance3D
var _crop: MeshInstance3D
var _shown := ""
var _marker: MeshInstance3D

## Marca discreta de "esta baldosa se puede comprar": cuatro esquinas.
func set_buyable(on: bool) -> void:
	if on and _marker == null:
		_marker = _mesh("buyable", func() -> RefCounted:
			var b := Models.plot_corners()
			return b)
		_marker.position.y = 0.02
		add_child(_marker)
	if _marker != null:
		_marker.visible = on

static func _mesh(key: String, builder: Callable) -> MeshInstance3D:
	if not _meshes.has(key):
		_meshes[key] = Models.node(builder.call())
	var src: MeshInstance3D = _meshes[key]
	var mi := MeshInstance3D.new()
	mi.mesh = src.mesh
	return mi

func refresh(plot: Dictionary) -> void:
	var stage := CropLogic.stage(plot)
	var tilled: bool = plot["state"] != "empty"
	if not tilled:   # tierra sin labrar: no hay parcela, solo suelo
		if _bed != null:
			_bed.queue_free()
			_bed = null
		if _crop != null:
			_crop.queue_free()
			_crop = null
		_shown = "none"
		return
	var watered: bool = plot["watered"] and tilled
	var key := "%s|%s|%d|%s" % [tilled, watered, stage, plot.get("crop", "")]
	if key == _shown:
		return
	_shown = key
	if _bed != null:
		_bed.queue_free()
	if _crop != null:
		_crop.queue_free()
		_crop = null
	_bed = _mesh("bed|%s|%s" % [tilled, watered], func() -> RefCounted: return Models.plot_bed(watered, tilled))
	add_child(_bed)
	if stage >= 0:
		var id: String = plot["crop"]
		_crop = _mesh("field|%s|%d" % [id, stage], func() -> RefCounted: return Models.crop_field(id, stage))
		_crop.position.y = SOIL_TOP - 0.04
		add_child(_crop)
