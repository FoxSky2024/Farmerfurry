extends CanvasLayer
## Interfaz tactil: joystick, botones de accion y datos de la partida.

const VirtualJoystick = preload("res://scripts/ui/virtual_joystick.gd")
const ActionButton = preload("res://scripts/ui/action_button.gd")

signal seed_cycle_pressed

var _seed_button: Button
var _stats: Label
var _prompt: Label
var _toast: Label
var _toast_time := 0.0
var _shoot: Control
var _reload: Control

func _ready() -> void:
	layer = 10
	add_child(VirtualJoystick.new())
	add_child(_button("interact", "Usar", Vector2(1010, 620), 46.0))
	_shoot = _button("shoot", "Fuego", Vector2(1150, 570), 62.0)
	_reload = _button("reload", "Cargar", Vector2(1170, 430), 40.0)
	add_child(_shoot)
	add_child(_reload)
	set_combat_visible(false)

	_stats = _label(Vector2(20, 14), 24)
	_prompt = _label(Vector2(0, 640), 22)
	_prompt.size = Vector2(1280, 40)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_seed_button = Button.new()
	_seed_button.position = Vector2(1000, 12)
	_seed_button.custom_minimum_size = Vector2(260, 52)
	_seed_button.add_theme_font_size_override("font_size", 20)
	_seed_button.pressed.connect(func() -> void: seed_cycle_pressed.emit())
	add_child(_seed_button)

	_toast = _label(Vector2(0, 90), 26)
	_toast.size = Vector2(1280, 40)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _button(action: String, text: String, c: Vector2, r: float) -> Control:
	var b: Control = ActionButton.new()
	b.action = action
	b.label = text
	b.center = c
	b.radius = r
	return b

func _label(pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color(0.09, 0.09, 0.11))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func set_stats(day: int, money: int, shells: int = -1) -> void:
	var text := "Día %d    $%d" % [day, money]
	if shells >= 0:
		text += "    Cartuchos: %d" % shells
	_stats.text = text

func set_seed_label(text: String) -> void:
	_seed_button.text = text

func set_prompt(text: String) -> void:
	_prompt.text = text

func set_combat_visible(on: bool) -> void:
	_shoot.visible = on
	_reload.visible = on

func toast(text: String, seconds: float = 2.0) -> void:
	_toast.text = text
	_toast_time = seconds

func _process(delta: float) -> void:
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.0:
			_toast.text = ""
