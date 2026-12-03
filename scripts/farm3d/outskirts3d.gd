extends Node
## El mundo abierto alrededor de la granja: arboles, rocas y cesped que se recolectan con herramientas,
## estanques para pescar, slimes y un manto de cesped corto. Todo sale de OutskirtsGen (misma semilla,
## mismo mundo). Los recursos cortados no vuelven hasta la siguiente partida.

const Gen = preload("res://scripts/world/outskirts_gen.gd")
const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const Tools = preload("res://scripts/farm/tools.gd")
const Pond = preload("res://scripts/farm3d/pond.gd")
const Enemy3D = preload("res://scripts/combat/enemy3d.gd")

const CHUNK := 16.0
const CELL := 4.0

var ponds: Array = []
var enemies: Array = []
var data: Dictionary
var _world: Node3D
var _solids: StaticBody3D
var _cells := {}        # Vector2i -> Array de entradas cosechables
var _rng := RandomNumberGenerator.new()

func build(world: Node3D, seed_value: int, floor_top: float, wall: Callable, player: Node3D) -> void:
	_world = world
	_rng.seed = seed_value + 99
	data = Gen.generate(seed_value)
	_solids = StaticBody3D.new()
	world.add_child(_solids)
	_resource_multi("tree", data["trees"], "tree", true, 0.5)
	_resource_multi("rock", data["rocks"], "rock", true, 0.85)
	_resource_multi("grass_tall", data["tufts"], "grass", false, 0.0)
	_decor_multi("bush", data["bushes"], true, 0.0)
	_decor_multi("log", data["logs"], true, 0.6)
	_decor_multi("stump", data["stumps"], true, 0.4)
	_border_trees()
	_short_grass()
	for r in data["ponds"]:
		var p := Pond.new()
		p.rect = r
		world.add_child(p)
		p.build(0.0, wall)
		ponds.append(p)
	_world_walls()
	_spawn_slimes(player)

func _xform(e: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, e["yaw"]).scaled(Vector3.ONE * e["s"]), Vector3(e["x"], 0, e["z"]))

func _mm(model: String, count: int, shadow: bool, sway: float) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Models.prop(model).build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"sway": sway} if sway > 0.0 else {}))
	mm.instance_count = count
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(mi)
	return mm

func _shape(radius: float, pos: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = radius
	sh.height = 2.4
	cs.shape = sh
	cs.position = pos + Vector3(0, 1.2, 0)
	_solids.add_child(cs)
	return cs

func _resource_multi(model: String, list: Array, kind: String, shadow: bool, body_r: float) -> void:
	if list.is_empty():
		return
	var mm := _mm(model, list.size(), shadow, 1.0 if kind == "grass" else 0.0)
	for i in list.size():
		var e: Dictionary = list[i]
		mm.set_instance_transform(i, _xform(e))
		var pos := Vector3(e["x"], 0, e["z"])
		var entry := {"id": "%s:%d" % [kind, i], "kind": kind, "pos": pos, "hits": 0, "mm": mm, "idx": i, "shape": null, "xf": _xform(e)}
		if body_r > 0.0:
			entry["shape"] = _shape(body_r * e["s"], pos)
		var key := Vector2i(int(floor(pos.x / CELL)), int(floor(pos.z / CELL)))
		if not _cells.has(key):
			_cells[key] = []
		_cells[key].append(entry)

func _decor_multi(model: String, list: Array, shadow: bool, body_r: float) -> void:
	if list.is_empty():
		return
	var mm := _mm(model, list.size(), shadow, 0.0)
	for i in list.size():
		mm.set_instance_transform(i, _xform(list[i]))
		if body_r > 0.0:
			_shape(body_r * list[i]["s"], Vector3(list[i]["x"], 0, list[i]["z"]))

## Cinturon de arboles en el borde del mundo (no se cortan).
func _border_trees() -> void:
	var list: Array = []
	var b := Gen.BOUNDS.grow(2.0)
	var x := b.position.x
	while x <= b.end.x:
		for z in [b.position.y, b.end.y]:
			list.append({"x": x + _rng.randf_range(-0.5, 0.5), "z": z + _rng.randf_range(-0.5, 0.5), "s": _rng.randf_range(1.1, 1.5), "yaw": _rng.randf() * TAU})
		x += 2.4
	var z2 := b.position.y
	while z2 <= b.end.y:
		for xx in [b.position.x, b.end.x]:
			list.append({"x": xx + _rng.randf_range(-0.5, 0.5), "z": z2 + _rng.randf_range(-0.5, 0.5), "s": _rng.randf_range(1.3, 1.9), "yaw": _rng.randf() * TAU})
		z2 += 2.4
	_decor_multi("tree", list, true, 0.0)

func _world_walls() -> void:
	var b := Gen.BOUNDS
	for r in [Rect2(b.position.x - 1.0, b.position.y - 1.0, b.size.x + 2.0, 1.0), Rect2(b.position.x - 1.0, b.end.y, b.size.x + 2.0, 1.0),
			Rect2(b.position.x - 1.0, b.position.y, 1.0, b.size.y), Rect2(b.end.x, b.position.y, 1.0, b.size.y)]:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(r.size.x, 3.0, r.size.y)
		cs.shape = sh
		cs.position = Vector3(r.get_center().x, 1.5, r.get_center().y)
		_solids.add_child(cs)

## Cesped corto en cuadros de 16 m; cada cuadro se oculta solo cuando esta lejos.
func _short_grass() -> void:
	var b := Gen.BOUNDS
	var cx := int(ceil(b.size.x / CHUNK))
	var cz := int(ceil(b.size.y / CHUNK))
	for i in cx:
		for j in cz:
			var origin := Vector2(b.position.x + i * CHUNK, b.position.y + j * CHUNK)
			var xs: Array[Transform3D] = []
			for n in 220:
				var p := origin + Vector2(_rng.randf() * CHUNK, _rng.randf() * CHUNK)
				if not b.has_point(p) or Gen.FARM.has_point(p):
					continue
				var inside_pond := false
				for r in data["ponds"]:
					if r.grow(0.6).has_point(p):
						inside_pond = true
				if inside_pond:
					continue
				xs.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(1.0, 1.8)), Vector3(p.x, 0, p.y)))
			if xs.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = Models.prop("grass_short").build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"sway": 1.0}))
			mm.instance_count = xs.size()
			for k in xs.size():
				mm.set_instance_transform(k, xs[k])
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 38.0
			_world.add_child(mi)

func _spawn_slimes(player: Node3D) -> void:
	for p in data["slimes"]:
		var en: CharacterBody3D = Enemy3D.new()
		en.setup("slime")
		en.target = player
		_world.add_child(en)
		en.position = Vector3(p.x, 0, p.y)
		enemies.append(en)

## El recurso cosechable que sirve a `tool` mas cercano a `probe` (x, z) dentro de `radius`.
func nearest(probe: Vector3, tool: String, radius: float) -> Dictionary:
	var best := {}
	var best_d := radius
	var c := Vector2i(int(floor(probe.x / CELL)), int(floor(probe.z / CELL)))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for e in _cells.get(Vector2i(c.x + dx, c.y + dz), []):
				if not Tools.works_on(tool, e["kind"]):
					continue
				var d := Vector2(probe.x, probe.z).distance_to(Vector2(e["pos"].x, e["pos"].z))
				if d < best_d:
					best_d = d
					best = e
	return best

## Un golpe. Devuelve true si el recurso se acabo (desaparece junto con su colision).
func hit(e: Dictionary) -> bool:
	e["hits"] += 1
	if e["hits"] >= Tools.hits_needed(e["kind"]):
		var key := Vector2i(int(floor(e["pos"].x / CELL)), int(floor(e["pos"].z / CELL)))
		_cells[key].erase(e)
		(e["mm"] as MultiMesh).set_instance_transform(e["idx"], Transform3D(Basis.from_scale(Vector3.ZERO), e["pos"]))
		if e["shape"] != null:
			(e["shape"] as Node).queue_free()
		return true
	# Sacudida: el recurso se encoge un instante.
	var mm: MultiMesh = e["mm"]
	var t: Transform3D = e["xf"]
	mm.set_instance_transform(e["idx"], Transform3D(t.basis.scaled(Vector3(1.12, 0.88, 1.12)), t.origin))
	get_tree().create_timer(0.1).timeout.connect(func() -> void:
		if e["hits"] < Tools.hits_needed(e["kind"]):
			mm.set_instance_transform(e["idx"], t))
	return false
