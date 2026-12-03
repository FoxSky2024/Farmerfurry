extends CanvasLayer
## Autoload: tres shaders opcionales (resplandor, miniatura, contorno) justo debajo del CRT.

const KEYS := {"bloom": "res://shaders/bloom.gdshader", "tilt_shift": "res://shaders/tilt_shift.gdshader", "outline": "res://shaders/outline.gdshader"}
var _rects := {}

func _ready() -> void:
	layer = 99
	process_mode = Node.PROCESS_MODE_ALWAYS
	for k in KEYS:
		var r := ColorRect.new()
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load(KEYS[k])
		r.material = m
		r.visible = false
		add_child(r)
		_rects[k] = r
	Settings.changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	for k in _rects:
		var r: ColorRect = _rects[k]
		r.visible = Settings.data[k]
		(r.material as ShaderMaterial).set_shader_parameter("strength", Settings.data["fx_strength"])
