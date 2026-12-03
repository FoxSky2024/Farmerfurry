extends Node
## El bosque: un campo generado al azar (arboles, rocas, cesped, monstruos y botin) con la misma
## estetica de la granja. Entras por la izquierda; llegar al final de la derecha o volver al
## principio te devuelve a la granja con lo que recogiste. Si te derriban pierdes lo de la salida.

const InputSetup = preload("res://scripts/core/input_setup.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const ForestGen = preload("res://scripts/world/forest_gen.gd")
const Trip = preload("res://scripts/farm/trip.gd")
const GameView = preload("res://scripts/gfx/game_view.gd")
const CameraRig = preload("res://scripts/gfx/camera_rig.gd")
const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const Player3D = preload("res://scripts/player/player3d.gd")
const Enemy3D = preload("res://scripts/combat/enemy3d.gd")
const Pellet3D = preload("res://scripts/combat/pellet3d.gd")
const Pickup3D = preload("res://scripts/farm3d/pickup3d.gd")
const Fireflies3D = preload("res://scripts/farm3d/fireflies3d.gd")
const Motes3D = preload("res://scripts/farm3d/motes3d.gd")
const HudScene = preload("res://scenes/ui/hud.tscn")

signal left(survived: bool)

const TILE := 2.0
const FOG := Color("a9b7b2")

var forest_seed := 0
var data: Dictionary
var view: Control
var world: Node3D
var player: CharacterBody3D
var cam: Camera3D
var hud: CanvasLayer
var _cells: Array
var _arrow: MeshInstance3D
var _finished := false
var _t := 0.0

func _ready() -> void:
	InputSetup.ensure()
	if forest_seed == 0:
		forest_seed = randi_range(1, 2000000000)
	GameState.state = Trip.begin(GameState.state)
	data = ForestGen.generate(forest_seed)
	_cells = data["cells"]
	view = GameView.new()
	add_child(view)
	world = view.world
	view.set_fog(FOG, 6.0, 24.0)
	_build_ground()
	_build_trees_and_rocks()
	_build_decoration()
	_build_boundaries()
	_spawn_player()
	_spawn_enemies()
	_spawn_pickups()
	_build_exit_marker()
	var flies := Fireflies3D.new()
	world.add_child(flies)
	flies.follow = player
	var motes := Motes3D.new()
	motes.leaves = true
	world.add_child(motes)
	motes.follow = player
	hud = HudScene.instantiate()
	add_child(hud)
	hud.set_combat_visible(true)
	player.hurt.connect(func(hp: int) -> void:
		hud.set_hearts(hp, player.MAX_HP)
		cam.shake(1.0))
	player.ammo_changed.connect(func(loaded: int, left_t: float) -> void: hud.set_ammo(loaded, left_t))
	player.message.connect(func(t: String) -> void: hud.toast(t, 1.2))
	player.shot.connect(_on_player_shot)
	player.died.connect(_on_player_died)
	hud.set_hearts(player.hp, player.MAX_HP)
	hud.set_ammo(player.ammo, 0.0)
	hud.set_stats(GameState.state["day"], GameState.state["money"])
	hud.set_tool(GameState.state.get("tool", "hoe"))
	hud.toast("El bosque", 2.0)

func tile_center(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * TILE, 0, (c.y + 0.5) * TILE)

func is_blocked(p: Vector2) -> bool:
	var cx := int(floor(p.x / TILE))
	var cy := int(floor(p.y / TILE))
	if cy < 0 or cy >= _cells.size() or cx < 0 or cx >= _cells[0].size():
		return true
	return _cells[cy][cx] != 0

func _wall(center: Vector3, size: Vector3) -> void:
	var b := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	b.position = center + Vector3(0, size.y / 2.0, 0)
	b.add_child(col)
	world.add_child(b)

func _build_ground() -> void:
	var size: Vector2i = data["size"]
	var g := LowPoly.new()
	g.add_box(Vector3(size.x * TILE + 120, 0.3, size.y * TILE + 120), Vector3.ZERO, Color.WHITE)
	var mi := MeshInstance3D.new()
	mi.mesh = g.build(Ps1Material.make(Ps1Textures.by_name("ground", Color.WHITE), Color("7fa656"), {"world_uv": 1.0}))
	mi.position = Vector3(size.x * TILE / 2.0, -0.3, size.y * TILE / 2.0)
	world.add_child(mi)

## Muchas copias de un mismo modelo en una sola llamada de dibujo.
func _multi(model: String, xforms: Array, shadow: bool, sway := 0.0) -> void:
	if xforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Models.prop(model).build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"sway": sway} if sway > 0.0 else {}))
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(mi)

func _xform(pos: Vector3, yaw: float, s: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), pos)

func _build_trees_and_rocks() -> void:
	var size: Vector2i = data["size"]
	var trees: Array = []
	var rocks: Array = []
	for y in size.y:
		for x in size.x:
			if _cells[y][x] == 0:
				continue
			var border := y == 0 or y == size.y - 1
			var h := absi(hash(Vector2i(x, y)))
			var pos := tile_center(Vector2i(x, y)) + Vector3(float(h % 7 - 3) * 0.08, 0, float(h % 5 - 2) * 0.08)
			var yaw := float(h % 628) / 100.0
			if border or h % 3 == 0:
				trees.append(_xform(pos, yaw, 1.1 + float(h % 5) * 0.1))
				_wall(pos, Vector3(1.2, 2, 1.2))
			else:
				rocks.append(_xform(pos, yaw, 1.0 + float(h % 4) * 0.12))
				_wall(pos, Vector3(1.5, 2, 1.5))
	_multi("tree", trees, true)
	_multi("rock", rocks, true)

func _build_decoration() -> void:
	var tufts: Array = []
	var bushes: Array = []
	var logs: Array = []
	var stumps: Array = []
	for c in data["grass"]:
		var h := absi(hash(Vector2i(c.x * 7, c.y * 13)))
		var pos := tile_center(c) + Vector3(float(h % 9 - 4) * 0.12, 0, float((h / 9) % 9 - 4) * 0.12)
		var yaw := float(h % 628) / 100.0
		match h % 12:
			0: bushes.append(_xform(pos, yaw, 1.0 + float(h % 3) * 0.15))
			1: logs.append(_xform(pos, yaw, 1.0))
			2: stumps.append(_xform(pos, yaw, 1.0))
			_: tufts.append(_xform(pos, yaw, 0.9 + float(h % 4) * 0.12))
	_multi("grass_tall", tufts, false, 1.0)
	_multi("bush", bushes, true)
	_multi("log", logs, true)
	_multi("stump", stumps, true)

func _build_boundaries() -> void:
	var size: Vector2i = data["size"]
	var w := size.x * TILE
	var h := size.y * TILE
	_wall(Vector3(w / 2.0, 0, TILE / 2.0), Vector3(w, 2, TILE))
	_wall(Vector3(w / 2.0, 0, h - TILE / 2.0), Vector3(w, 2, TILE))
	_wall(Vector3(-TILE / 2.0, 0, h / 2.0), Vector3(TILE, 2, h))
	_wall(Vector3(w + TILE / 2.0, 0, h / 2.0), Vector3(TILE, 2, h))

func _spawn_player() -> void:
	player = Player3D.new()
	player.position = tile_center(Vector2i(2, data["entrance"].y))
	world.add_child(player)
	player.enable_combat(GameState.state["shotgun_level"])
	player.toggle_gun()   # en el bosque empiezas con la escopeta en la mano
	player.enemy_positions = func() -> Array[Vector2]:
		var out: Array[Vector2] = []
		for e in get_tree().get_nodes_in_group("enemies"):
			out.append(Vector2(e.global_position.x, e.global_position.z))
		return out
	cam = CameraRig.new()
	cam.target = player
	cam.bounds = Rect2(9.0, 7.0, data["size"].x * TILE - 18.0, data["size"].y * TILE - 14.0)
	world.add_child(cam)
	cam.snap()

func _spawn_enemies() -> void:
	for e in data["enemies"]:
		var en: CharacterBody3D = Enemy3D.new()
		en.setup(e["type"])
		en.target = player
		world.add_child(en)
		en.position = tile_center(e["pos"])
		en.died.connect(_on_enemy_died)

func _spawn_pickups() -> void:
	for n in data["nodes"]:
		_add_pickup(n["item"], tile_center(n["pos"]))

func _add_pickup(item: String, pos: Vector3) -> void:
	var p: Node3D = Pickup3D.new()
	p.item = item
	p.position = pos
	world.add_child(p)

func _build_exit_marker() -> void:
	var b := LowPoly.new()
	b.add_pyramid(Vector3(1.4, 1.2, 1.4), Vector3.ZERO, Color("f2cf5a"))
	_arrow = MeshInstance3D.new()
	_arrow.mesh = b.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"emission": 1.0}))
	_arrow.rotation_degrees = Vector3(0, 0, -90)
	_arrow.position = tile_center(Vector2i(data["size"].x - 2, data["exit"].y)) + Vector3(0, 0.8, 0)
	world.add_child(_arrow)

func _on_enemy_died(pos: Vector3, drop: String) -> void:
	if drop != "":
		_add_pickup(drop, pos)

func _on_player_shot(origin: Vector3, dirs: Array) -> void:
	cam.shake(1.2)
	for d in dirs:
		var pellet: Node3D = Pellet3D.new()
		pellet.position = origin
		pellet.dir = d
		pellet.is_blocked = is_blocked
		world.add_child(pellet)

func _on_player_died() -> void:
	if _finished:
		return
	_finished = true
	GameState.state = Trip.die(GameState.state)
	GameState.save_game()
	hud.toast("Te derribaron: pierdes lo de esta salida", 2.2)
	await get_tree().create_timer(2.2).timeout
	left.emit(false)

func _process(delta: float) -> void:
	if _finished or not is_instance_valid(player):
		return
	_t += delta
	_arrow.position.x += sin(_t * 4.0) * delta * 1.2
	for p in get_tree().get_nodes_in_group("pickups"):
		if player.global_position.distance_to(p.global_position) < 1.5:
			GameState.state = Trip.collect(GameState.state, p.item, 1)
			hud.toast("+1 %s" % GameData.items().get(p.item, {}).get("name", p.item), 0.8)
			Fx3D.burst(world, p.global_position + Vector3(0, 0.3, 0), "harvest", 0.7)
			p.queue_free()
	var x := player.global_position.x
	if x >= (data["size"].x - 1) * TILE + 1.0 or (_t > 1.0 and x < 1.4):
		_finished = true
		GameState.state = Trip.finish(GameState.state)
		GameState.save_game()
		left.emit(true)
