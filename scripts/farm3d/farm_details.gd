extends RefCounted
## Decoracion de la granja: pasto, flores, rocas, troncos, mojones y objetos de campo repartidos
## con una semilla fija. Lo repetitivo va en MultiMesh (una sola llamada de dibujo por tipo).

const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

const SEED := 20261201

## Rectangulos (x, z en metros) donde NO se reparte nada dentro de la granja.
const KEEP_CLEAR: Array[Rect2] = [
	Rect2(2.0, 1.6, 6.0, 5.6),     # casa y puerta
	Rect2(7.4, 5.4, 13.2, 9.2),    # parcelas
	Rect2(21.6, 5.6, 2.8, 2.8),    # caja de venta
	Rect2(21.6, 13.6, 2.8, 2.8),   # cofre
	Rect2(4.6, 7.0, 3.0, 9.4),     # sendero de piedras
]
const FARM := Rect2(0.8, 0.8, 26.4, 18.4)
## Estanque de la granja (se reparte nada encima).
const POND := Rect2(12.4, 1.4, 5.6, 3.4)

var _world: Node3D
var _wall: Callable
var _floor_top := 0.06
var _rng := RandomNumberGenerator.new()
var flower_spots: Array = []   # posiciones del mundo de las flores (las abejas van hacia ellas)

func build(world: Node3D, wall: Callable, floor_top: float) -> void:
	_world = world
	_wall = wall
	_floor_top = floor_top
	_rng.seed = SEED
	_stones()
	_objects()
	_scatter_inside()
	_scatter_outside()

func _clear(p: Vector2, pad: float = 0.0) -> bool:
	if POND.grow(pad + 0.8).has_point(p):
		return false
	for r in KEEP_CLEAR:
		if r.grow(pad).has_point(p):
			return false
	return true

func _place(name: String, pos: Vector2, yaw: float = 0.0, scale: float = 1.0, solid: Vector3 = Vector3.ZERO, kind: String = "white") -> Node3D:
	var m := Models.node(Models.prop(name), kind)
	m.position = Vector3(pos.x, _floor_top, pos.y)
	m.rotation.y = deg_to_rad(yaw)
	m.scale = Vector3.ONE * scale
	_world.add_child(m)
	if solid != Vector3.ZERO:
		_wall.call(m.position, solid)
	return m

func _stones() -> void:
	var pts: Array[Vector2] = [Vector2(5.6, 7.7), Vector2(5.9, 9.0), Vector2(6.5, 10.2), Vector2(6.7, 11.5),
		Vector2(6.4, 12.8), Vector2(5.9, 14.0), Vector2(5.1, 15.1)]
	for p in pts:
		_place("stepping_stone", p, _rng.randf() * 360.0, _rng.randf_range(0.85, 1.2))

func _objects() -> void:
	_place("scarecrow", Vector2(6.6, 8.6), 15.0, 1.0, Vector3(0.5, 2, 0.5))
	_place("well", Vector2(3.4, 15.4), 0.0, 1.0, Vector3(1.9, 2, 1.9))
	_place("hay", Vector2(25.6, 2.6), 8.0, 1.0, Vector3(1.1, 1, 0.8))
	_place("hay", Vector2(26.7, 3.3), -12.0, 1.0, Vector3(1.1, 1, 0.8))
	var top := _place("hay", Vector2(26.0, 2.8), 30.0, 0.9)
	top.position.y += 0.75
	_place("barrel", Vector2(8.7, 2.2), 0.0, 1.0, Vector3(0.8, 1, 0.8))
	_place("barrel", Vector2(9.6, 2.7), 0.0, 1.0, Vector3(0.8, 1, 0.8))
	_place("barrel", Vector2(9.0, 3.3), 0.0, 0.8)
	_place("bench", Vector2(3.2, 9.6), 90.0, 1.0, Vector3(0.6, 1, 1.6))
	_place("log", Vector2(3.6, 18.0), 14.0, 1.0, Vector3(2.2, 1, 0.7))
	_place("log", Vector2(24.6, 18.1), -18.0, 1.1, Vector3(2.4, 1, 0.8))
	_place("log", Vector2(1.6, 6.5), 80.0, 0.8, Vector3(0.6, 1, 1.8))
	_place("stump", Vector2(2.2, 12.6), 0.0, 1.0, Vector3(0.8, 1, 0.8))
	_place("stump", Vector2(18.4, 18.4), 0.0, 1.1, Vector3(0.9, 1, 0.9))
	_place("stump", Vector2(26.3, 15.4), 0.0, 0.9, Vector3(0.7, 1, 0.7))
	_place("rock", Vector2(10.5, 19.0), 30.0, 0.8, Vector3(1.0, 1, 0.8))
	_place("rock", Vector2(22.0, 19.2), 110.0, 0.7, Vector3(0.9, 1, 0.8))
	for p in [Vector2(13.0, 17.4), Vector2(25.4, 11.9), Vector2(2.4, 3.8), Vector2(26.8, 6.2)]:
		_place("bush", p, _rng.randf() * 360.0, _rng.randf_range(0.9, 1.3))

func _scatter_inside() -> void:
	var avoid := func(p: Vector2) -> bool: return FARM.has_point(p) and _clear(p, 0.3)
	_multi(Models.prop("grass"), 420, FARM, avoid, 0.7, 1.5, false, false, 1.0)
	for c in [Color("f2c744"), Color("f4f0e6"), Color("e4739a"), Color("8a7be0")]:
		_multi(Models.flower(c), 16, FARM, avoid, 0.9, 1.4, false, true, 0.8)
	_multi(Models.prop("pebbles"), 24, FARM, avoid, 0.8, 1.5, false)

func _scatter_outside() -> void:
	var region := Rect2(-18.0, -16.0, 66.0, 54.0)
	var avoid := func(p: Vector2) -> bool:
		return not Rect2(-1.2, -1.2, 30.4, 22.4).has_point(p)
	_multi(Models.prop("grass"), 700, region, avoid, 1.2, 2.2, false, false, 1.0)
	for c in [Color("f2c744"), Color("f4f0e6"), Color("e4739a")]:
		_multi(Models.flower(c), 22, region, avoid, 1.0, 1.6, false, true, 0.8)
	_multi(Models.prop("bush"), 40, region, avoid, 0.8, 1.6, true)
	_multi(Models.prop("rock"), 26, region, avoid, 0.8, 1.7, true)
	_multi(Models.prop("tree"), 60, region, avoid, 1.0, 1.7, true)
	_multi(Models.prop("log"), 8, region, avoid, 0.9, 1.3, true)
	_multi(Models.prop("stump"), 8, region, avoid, 0.9, 1.4, true)

func _multi(lp: LowPoly, count: int, region: Rect2, ok: Callable, smin: float, smax: float, shadow: bool, record := false, sway := 0.0) -> void:
	var xforms: Array[Transform3D] = []
	var tries := 0
	while xforms.size() < count and tries < count * 12:
		tries += 1
		var p := Vector2(_rng.randf_range(region.position.x, region.end.x), _rng.randf_range(region.position.y, region.end.y))
		if not ok.call(p):
			continue
		var s := _rng.randf_range(smin, smax)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s)
		xforms.append(Transform3D(basis, Vector3(p.x, _floor_top if FARM.has_point(p) else 0.0, p.y)))
		if record:
			flower_spots.append(xforms[-1].origin)
	if xforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = lp.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"sway": sway} if sway > 0.0 else {}))
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(mi)
