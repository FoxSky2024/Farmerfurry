extends Node
## Una pesca: lanzar el sedal, esperar la picada, pulsar a tiempo y ganar el minijuego de la barra.
## Termina con la señal `finished(fish_id)` ("" si se escapo o se cancelo).

const Fishing = preload("res://scripts/farm/fishing.gd")
const FishingUI = preload("res://scripts/ui/fishing_ui.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

signal finished(fish_id: String)
signal message(text: String)

var world: Node3D
var player: Node3D
var spot := Vector3.ZERO      # donde cae el flotador
var _state := "cast"          # cast, wait, bite, reel
var _t := 0.0
var _wait := 2.0
var _fish := ""
var _g := {}
var _ui: CanvasLayer
var _bobber: MeshInstance3D
var _line: MeshInstance3D
var _rng := RandomNumberGenerator.new()

func start() -> void:
	_rng.randomize()
	_wait = Fishing.wait_time(_rng.randf())
	_fish = Fishing.choose(_rng.randf())
	var b := LowPoly.new()
	b.add_box(Vector3(0.14, 0.14, 0.14), Vector3(0, -0.02, 0), Color("d8402e"))
	b.add_box(Vector3(0.14, 0.06, 0.14), Vector3(0, 0.1, 0), Color("ecece4"))
	_bobber = MeshInstance3D.new()
	_bobber.mesh = b.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE))
	_bobber.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(_bobber)
	_bobber.global_position = player.global_position + Vector3(0, 1.2, 0)
	_line = MeshInstance3D.new()
	_line.mesh = ImmediateMesh.new()
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.albedo_color = Color(0.92, 0.92, 0.9, 0.9)
	_line.material_override = lm
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(_line)
	_ui = FishingUI.new()
	add_child(_ui)

func _rod_tip() -> Vector3:
	return player.global_position + Vector3(0, 1.3, 0) + Vector3(player.facing.x, 0, player.facing.y) * 0.9

func _process(delta: float) -> void:
	_t += delta
	match _state:
		"cast":
			var u := clampf(_t / 0.5, 0.0, 1.0)
			var from := _rod_tip()
			_bobber.global_position = from.lerp(spot, u) + Vector3(0, sin(u * PI) * 1.6, 0)
			if u >= 1.0:
				Fx3D.burst(world, spot, "water", 0.8)
				_state = "wait"
				_t = 0.0
		"wait":
			_bobber.global_position = spot + Vector3(0, sin(_t * 3.0) * 0.03, 0)
			if _t >= _wait:
				_state = "bite"
				_t = 0.0
				_ui.bite = true
				Fx3D.burst(world, spot, "water", 1.0)
			elif Input.is_action_just_pressed("interact"):
				_end("")
		"bite":
			_bobber.global_position = spot + Vector3(0, -0.12 + sin(_t * 30.0) * 0.05, 0)
			if Input.is_action_just_pressed("interact"):
				_ui.bite = false
				_g = Fishing.start(Fishing.FISH[_fish]["difficulty"])
				_ui.g = _g
				_ui.visible_bar = true
				_state = "reel"
				_t = 0.0
			elif _t > 1.0:
				message.emit("Se escapo")
				_end("")
		"reel":
			_g = Fishing.step(_g, delta, Input.is_action_pressed("interact"), _rng.randf())
			_ui.g = _g
			_bobber.global_position = spot + Vector3(sin(_t * 9.0) * 0.12, -0.05, cos(_t * 7.0) * 0.1)
			match Fishing.result(_g):
				"won":
					Fx3D.burst(world, spot + Vector3(0, 0.3, 0), "harvest", 1.4)
					_end(_fish)
				"lost":
					message.emit("Se escapo")
					_end("")
	_draw_line()

func _draw_line() -> void:
	if _line == null or _bobber == null:
		return
	var im: ImmediateMesh = _line.mesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	im.surface_add_vertex(_rod_tip())
	im.surface_add_vertex(_bobber.global_position)
	im.surface_end()

func _end(fish: String) -> void:
	_bobber.queue_free()
	_line.queue_free()
	_ui.queue_free()
	finished.emit(fish)
	queue_free()
