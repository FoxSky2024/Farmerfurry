extends CanvasLayer
## Interfaz tactil: joystick, botones de accion y datos de la partida.

const VirtualJoystick = preload("res://scripts/ui/virtual_joystick.gd")
const Tools = preload("res://scripts/farm/tools.gd")
const ActionButton = preload("res://scripts/ui/action_button.gd")
const SettingsData = preload("res://scripts/core/settings_data.gd")
const SettingsMenu = preload("res://scripts/ui/settings_menu.gd")

signal seed_cycle_pressed
signal tool_cycle_pressed

var _seed_button: Button
## Corazones de vida con iconos de pixel.
class Hearts extends Control:
	var hp := 5
	var max_hp := 5

	func _draw() -> void:
		for i in max_hp:
			draw_texture(Ui.icon("heart" if i < hp else "heart_empty", 4), Vector2(i * 38, 0))

var _hearts: Hearts
var _backpack: Label
var _stats: Label
var _pips: Array[TextureRect] = []
var _reload: Label
var _prompt_icon: TextureRect
var _toast: Label
var _toast_time := 0.0
var _shoot: Control
var _ammo: Control
var _tool_icon: TextureRect
var _tool_name: Label
var _equip: Control
var _blue_pips: Array[TextureRect] = []
var _action_buttons := {}

func _ready() -> void:
	layer = 10
	add_child(VirtualJoystick.new())
	# Botones abajo a la derecha (posicion y tamano vienen de los ajustes).
	for n in SettingsData.BUTTONS:
		var spec: Array = SettingsData.BUTTONS[n]
		var b := _button(n, spec[2], spec[0], spec[1])
		_action_buttons[n] = b
		add_child(b)
	_shoot = _action_buttons["shoot"]
	_equip = _action_buttons["equip"]
	Settings.changed.connect(_apply_layout)
	_apply_layout()
	var gear := Button.new()
	gear.icon = Ui.icon("gear", 4)
	gear.position = Vector2(20, 132)
	gear.custom_minimum_size = Vector2(60, 52)
	Ui.style(gear, 22)
	gear.pressed.connect(func() -> void: add_child(SettingsMenu.new()))
	add_child(gear)

	var coin := Ui.icon_rect("coin", 4)
	coin.position = Vector2(20, 12)
	add_child(coin)
	_stats = _label(Vector2(60, 4), 33)
	_hearts = Hearts.new()
	_hearts.position = Vector2(22, 54)
	_hearts.visible = false
	add_child(_hearts)
	var bag := Ui.icon_rect("backpack", 4)
	bag.position = Vector2(20, 92)
	add_child(bag)
	_backpack = _label(Vector2(60, 88), 22)
	_ammo = Control.new()
	_ammo.position = Vector2(700, 24)
	add_child(_ammo)
	for i in 2:
		var pip := Ui.icon_rect("shell", 5)
		pip.position = Vector2(i * 48, 0)
		_ammo.add_child(pip)
		_pips.append(pip)
	for i in 2:
		var bp := Ui.icon_rect("shell", 4, true, Color("5aa8ff"))
		bp.position = Vector2(i * 38, 52)
		bp.visible = false
		_ammo.add_child(bp)
		_blue_pips.append(bp)
	_reload = Label.new()
	_reload.position = Vector2(110, 6)
	Ui.style(_reload, 22, Color("f2c94c"), 6)
	_ammo.add_child(_reload)
	_prompt_icon = Ui.icon_rect("hand", 5)
	_prompt_icon.position = Vector2(560, 626)
	_prompt_icon.visible = false
	add_child(_prompt_icon)
	_seed_button = Button.new()
	_seed_button.position = Vector2(1056, 36)
	_seed_button.custom_minimum_size = Vector2(184, 52)
	_seed_button.flat = true
	_seed_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for st in ["normal", "hover", "pressed", "focus"]:
		_seed_button.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_seed_button.icon = Ui.icon("seed", 4, true)
	Ui.style(_seed_button, 22)
	_seed_button.pressed.connect(func() -> void: seed_cycle_pressed.emit())
	add_child(_seed_button)
	_tool_icon = Ui.icon_rect_mono("hoe", 4)
	_tool_icon.position = Vector2(1066, 100)
	add_child(_tool_icon)
	_tool_name = _label(Vector2(1112, 98), 22)
	var tool_btn := Button.new()
	tool_btn.flat = true
	tool_btn.position = Vector2(1056, 92)
	tool_btn.custom_minimum_size = Vector2(184, 48)
	for st in ["normal", "hover", "pressed", "focus"]:
		tool_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	tool_btn.pressed.connect(func() -> void: tool_cycle_pressed.emit())
	add_child(tool_btn)

	_toast = _label(Vector2(0, 90), 26)
	_toast.size = Vector2(1280, 40)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	set_combat_visible(false)

func _apply_layout() -> void:
	for n in _action_buttons:
		var spec: Array = SettingsData.BUTTONS[n]
		var b = _action_buttons[n]
		b.center = Settings.button_center(n, spec[0])
		b.radius = spec[1] * Settings.button_scale(n)
		b.queue_redraw()

func _button(action: String, text: String, c: Vector2, r: float) -> Control:
	var b: Control = ActionButton.new()
	b.action = action
	b.icon_name = text
	b.center = c
	b.radius = r
	return b

func _label(pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	Ui.style(l, font_size, Ui.INK, 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

## El juego no muestra el dia: el paso del tiempo se ve en el cielo.
func set_stats(_day: int, money: int) -> void:
	_stats.text = "%d" % money

## Cargador de dos cartuchos; mientras recarga muestra los segundos que faltan.
func set_ammo(loaded: int, reload_left: float) -> void:
	for i in _pips.size():
		_pips[i].texture = Ui.icon("shell" if i < loaded else "shell_empty", 5)
	_reload.text = "%.1f s" % reload_left if reload_left > 0.0 else ""

## Balas azules ganadas con el parry (se ven bajo el cargador).
func set_blue(count: int) -> void:
	for i in _blue_pips.size():
		_blue_pips[i].visible = i < count

## Texto grande que aparece en el centro y se desvanece (p. ej. PARRY).
func popup(text: String, color: Color = Color("5aa8ff")) -> void:
	var l := Label.new()
	l.text = text
	l.size = Vector2(1280, 90)
	l.position = Vector2(0, 230)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Ui.style(l, 66, color, 8)
	l.pivot_offset = Vector2(640, 45)
	l.scale = Vector2(0.4, 0.4)
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2(1.15, 1.15), 0.12)
	tw.tween_property(l, "scale", Vector2.ONE, 0.08)
	tw.tween_interval(0.45)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)

func set_seed(crop_id: String, count: int) -> void:
	_seed_button.icon = Ui.icon(crop_id, 4, true)
	_seed_button.text = "x%d" % count

func set_hearts(hp: int, max_hp: int) -> void:
	_hearts.hp = hp
	_hearts.max_hp = max_hp
	_hearts.visible = true
	_hearts.queue_redraw()

func set_backpack(text: String) -> void:
	_backpack.text = text

## Aviso de lo que hara el boton Usar: solo un icono, sin texto ("" lo oculta).
## Herramienta en mano: icono en un recuadro bajo la semilla.
func set_tool(tool: String) -> void:
	if _tool_icon == null:
		return
	_tool_icon.texture = Ui.icon(tool, 4, true)
	_tool_name.text = Tools.NAMES.get(tool, "")

func set_prompt(icon_name: String) -> void:
	_prompt_icon.visible = icon_name != ""
	if icon_name != "":
		_prompt_icon.texture = Ui.icon(icon_name, 5)

func set_combat_visible(on: bool) -> void:
	_shoot.visible = on
	_equip.visible = on
	_ammo.visible = on
	_seed_button.visible = true

func toast(text: String, seconds: float = 2.0) -> void:
	_toast.text = text
	_toast_time = seconds

func _process(delta: float) -> void:
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.0:
			_toast.text = ""
