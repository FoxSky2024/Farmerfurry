extends CanvasLayer
## Interfaz tactil: joystick, botones de accion y datos de la partida.

const VirtualJoystick = preload("res://scripts/ui/virtual_joystick.gd")
const ActionButton = preload("res://scripts/ui/action_button.gd")

signal seed_cycle_pressed

var _seed_button: Button
## Corazones de vida en pixel art.
class Hearts extends Control:
	var hp := 5
	var max_hp := 5
	const HEART := ["01100110", "11111111", "11111111", "11111111", "01111110", "00111100", "00011000"]

	func _draw() -> void:
		for i in max_hp:
			var full := i < hp
			for y in HEART.size():
				for x in 8:
					if HEART[y][x] == "1":
						var c := Color("c0392b") if full else Color(0.2, 0.18, 0.2, 0.8)
						draw_rect(Rect2(i * 34 + x * 3, y * 3, 3, 3), c)

var _hearts: Hearts
var _backpack: Label
var _stats: Label
var _prompt: Label
var _toast: Label
var _toast_time := 0.0
var _shoot: Control
var _ammo: Label
var _place: Control

func _ready() -> void:
	layer = 10
	add_child(VirtualJoystick.new())
	add_child(_button("interact", "Usar", Vector2(1010, 620), 46.0))
	_shoot = _button("shoot", "Fuego", Vector2(1150, 570), 62.0)
	add_child(_shoot)
	add_child(_button("lamp", "Lámpara", Vector2(890, 640), 42.0))
	_place = _button("place_light", "Poner luz", Vector2(780, 650), 38.0)
	add_child(_place)

	_stats = _label(Vector2(20, 14), 24)
	_hearts = Hearts.new()
	_hearts.position = Vector2(22, 54)
	_hearts.visible = false
	add_child(_hearts)
	_backpack = _label(Vector2(20, 82), 20)
	_ammo = _label(Vector2(760, 40), 24)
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
	set_combat_visible(false)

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

## El juego no muestra el dia: el paso del tiempo se ve en el cielo.
func set_stats(_day: int, money: int) -> void:
	_stats.text = "$%d" % money

## Cargador de dos cartuchos; mientras recarga muestra los segundos que faltan.
func set_ammo(loaded: int, reload_left: float) -> void:
	var pips := ""
	for i in 2:
		pips += "● " if i < loaded else "○ "
	_ammo.text = pips + ("  recargando %.1f" % reload_left if reload_left > 0.0 else "")

func set_seed_label(text: String) -> void:
	_seed_button.text = text

func set_hearts(hp: int, max_hp: int) -> void:
	_hearts.hp = hp
	_hearts.max_hp = max_hp
	_hearts.visible = true
	_hearts.queue_redraw()

func set_backpack(text: String) -> void:
	_backpack.text = text

func set_prompt(text: String) -> void:
	_prompt.text = text

func set_combat_visible(on: bool) -> void:
	_shoot.visible = on
	_place.visible = not on
	_ammo.visible = on
	_seed_button.visible = not on

func toast(text: String, seconds: float = 2.0) -> void:
	_toast.text = text
	_toast_time = seconds

func _process(delta: float) -> void:
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.0:
			_toast.text = ""
