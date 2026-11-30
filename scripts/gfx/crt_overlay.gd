extends CanvasLayer
## Autoload: shader de television de tubo sobre TODO el juego (mundo e interfaz).
## F2 lo enciende o apaga (depuracion); el ajuste se guarda en user://settings.cfg.

const SETTINGS_PATH := "user://settings.cfg"

var enabled := true : set = _set_enabled
var _rect: ColorRect

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/crt.gdshader")
	_rect.material = mat
	add_child(_rect)
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(SETTINGS_PATH) and cfg.load(SETTINGS_PATH) == OK:
		enabled = cfg.get_value("video", "crt", true)

func _set_enabled(v: bool) -> void:
	enabled = v
	if _rect != null:
		_rect.visible = v

func set_and_save(v: bool) -> void:
	enabled = v
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(SETTINGS_PATH):
		cfg.load(SETTINGS_PATH)
	cfg.set_value("video", "crt", v)
	cfg.save(SETTINGS_PATH)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F2:
		set_and_save(not enabled)
