extends Control
## Pantalla de titulo de MicroFarmer.

const GameView = preload("res://scripts/gfx/game_view.gd")
const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

var _cat: Node3D
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var view := GameView.new()
	add_child(view)
	view.set_fog(Color("9fb0aa"), 5.0, 22.0)
	var g := LowPoly.new()
	g.add_box(Vector3(120, 0.3, 120), Vector3(0, -0.3, 0), Color.WHITE)
	var gm := MeshInstance3D.new()
	gm.mesh = g.build(Ps1Material.make(Ps1Textures.ground(Color.WHITE), Color("86ad5e"), {"world_uv": 1.0}))
	view.world.add_child(gm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 14:
		var m := Models.node(Models.prop("tree" if i % 3 else "rock"), "white")
		var a := rng.randf() * TAU
		var r := rng.randf_range(5.0, 16.0)
		m.position = Vector3(cos(a) * r, 0, sin(a) * r - 3.0)
		view.world.add_child(m)
	_cat = Models.node(Models.cat(), "white", Color.WHITE)
	_cat.scale = Vector3.ONE * 1.15
	view.world.add_child(_cat)
	var cam := Camera3D.new()
	cam.fov = 45.0
	cam.position = Vector3(0, 2.4, 6.5)
	cam.rotation_degrees = Vector3(-12, 0, 0)
	view.world.add_child(cam)
	cam.current = true

	var title := Label.new()
	title.text = "MicroFarmer"
	Ui.style(title, 66, Color("ecece4"), 0)
	title.add_theme_color_override("font_shadow_color", Color("c0392b"))
	title.add_theme_constant_override("shadow_offset_x", 6)
	title.add_theme_constant_override("shadow_offset_y", 6)
	title.position = Vector2(0, 30)
	title.size = Vector2(1280, 110)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var sub := Label.new()
	sub.text = "cultiva de día, sobrevive de campo en campo"
	Ui.style(sub, 22)
	sub.position = Vector2(0, 150)
	sub.size = Vector2(1280, 40)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sub)

	var box := VBoxContainer.new()
	box.position = Vector2(480, 560)
	box.custom_minimum_size = Vector2(320, 0)
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	if GameState.has_save():
		box.add_child(_button("play", _continue))
	box.add_child(_button("new", _new_game))
	var crt_btn := Button.new()
	crt_btn.icon = _crt_icon()
	crt_btn.position = Vector2(1180, 24)
	crt_btn.custom_minimum_size = Vector2(72, 60)
	Ui.style(crt_btn, 22)
	crt_btn.pressed.connect(_toggle_crt.bind(crt_btn))
	add_child(crt_btn)

func _crt_icon() -> Texture2D:
	return Ui.icon("tv" if Crt.enabled else "tv_off", 4)

func _toggle_crt(b: Button) -> void:
	Crt.set_and_save(not Crt.enabled)
	b.icon = _crt_icon()

func _button(icon_name: String, action: Callable) -> Button:
	var b := Button.new()
	b.icon = Ui.icon(icon_name, 5)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(320, 56)
	Ui.style(b, 22)
	b.pressed.connect(action)
	return b

func _continue() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _new_game() -> void:
	GameState.new_game()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _process(delta: float) -> void:
	_t += delta
	_cat.rotation.y = sin(_t * 0.8) * 0.5
	_cat.position.y = sin(_t * 2.0) * 0.04
