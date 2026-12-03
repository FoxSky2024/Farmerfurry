extends CanvasLayer
## Autoload: shader de television de tubo sobre TODO el juego (mundo e interfaz).
## F2 lo enciende o apaga; los valores vienen del autoload Settings.

var enabled: bool :
	get: return Settings.data["crt"]
var _rect: ColorRect
var _mat: ShaderMaterial

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/crt.gdshader")
	_rect.material = _mat
	add_child(_rect)
	Settings.changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	var d: Dictionary = Settings.data
	_rect.visible = d["crt"]
	_mat.set_shader_parameter("curvature", d["crt_curvature"])
	_mat.set_shader_parameter("scan_strength", d["crt_scanlines"])
	_mat.set_shader_parameter("mask_strength", d["crt_mask"])
	_mat.set_shader_parameter("noise_amount", d["crt_noise"])
	_mat.set_shader_parameter("aberration", d["crt_aberration"])
	_mat.set_shader_parameter("vignette", d["crt_vignette"])

func set_and_save(v: bool) -> void:
	var d: Dictionary = Settings.data.duplicate(true)
	d["crt"] = v
	Settings.apply(d)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F2:
		set_and_save(not enabled)
