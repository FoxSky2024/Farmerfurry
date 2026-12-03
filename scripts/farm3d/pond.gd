extends Node3D
## Estanque de la granja: orilla de barro, agua con ondas, nenufares, juncos y piedras. Aqui se pesca.

const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")

## Rectangulo del estanque (x, z en metros); se fija antes de `build`.
var rect := Rect2(12.4, 1.4, 5.6, 3.4)

var _t := 0.0
var _next_jump := 6.0

func center() -> Vector2:
	return rect.get_center()

## Cerca del agua (x, z): dentro del rectangulo ampliado `margin` metros.
func near(p: Vector2, margin: float) -> bool:
	return rect.grow(margin).has_point(p)

func build(floor_top: float, wall: Callable) -> void:
	var c := rect.get_center()
	position = Vector3(c.x, floor_top, c.y)
	var sx := rect.size.x / 2.0
	var sz := rect.size.y / 2.0
	# Orilla de barro (un poco mas grande y por debajo del agua).
	var bank := CylinderMesh.new()
	bank.top_radius = 1.0
	bank.bottom_radius = 1.0
	bank.height = 0.02
	bank.radial_segments = 16
	bank.material = Ps1Material.make(Ps1Textures.white(Color.WHITE), Color("4a3b2a"))
	var bm := MeshInstance3D.new()
	bm.mesh = bank
	bm.scale = Vector3(sx + 0.45, 1.0, sz + 0.45)
	bm.position.y = 0.03
	bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bm)
	# Agua.
	var water := CylinderMesh.new()
	water.top_radius = 1.0
	water.bottom_radius = 1.0
	water.height = 0.02
	water.radial_segments = 20
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/water.gdshader")
	water.material = mat
	var wm := MeshInstance3D.new()
	wm.mesh = water
	wm.scale = Vector3(sx, 1.0, sz)
	wm.position.y = 0.09
	wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wm)
	# Nenufares.
	for p in [Vector2(-1.2, 0.3), Vector2(0.9, -0.5), Vector2(1.6, 0.7)]:
		var lp := LowPoly.new()
		lp.add_cylinder(0.3, 0.3, 0.03, 7, Vector3.ZERO, Color("4f9a34"))
		lp.add_box(Vector3(0.1, 0.04, 0.1), Vector3(0.06, 0.02, 0.0), Color("e87aa8"))
		var mi := Models.node(lp, "white")
		mi.position = Vector3(p.x, 0.11, p.y)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	# Piedras y juncos alrededor.
	for i in 12:
		var a := TAU * i / 12.0 + 0.3
		var r := Vector3(cos(a) * (sx + 0.7), 0.0, sin(a) * (sz + 0.7))
		var rock := Models.node(Models.prop("rock" if i % 3 == 0 else "grass_tall"), "white")
		rock.position = r
		rock.rotation.y = i * 1.7
		rock.scale = Vector3.ONE * (0.35 if i % 3 == 0 else 1.1)
		add_child(rock)
	# El agua no se pisa (se pesca desde la orilla).
	wall.call(Vector3(c.x, floor_top, c.y), Vector3(rect.size.x - 0.6, 1.0, rect.size.y - 0.6))

func _process(delta: float) -> void:
	_t += delta
	_next_jump -= delta
	if _next_jump <= 0.0:
		_next_jump = randf_range(7.0, 14.0)
		var c := Vector3(randf_range(-rect.size.x * 0.3, rect.size.x * 0.3), 0.2, randf_range(-rect.size.y * 0.25, rect.size.y * 0.25))
		Fx3D.burst(self, c, "water", 1.0)
