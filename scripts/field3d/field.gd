extends Node
## Un campo de expedicion en 3D, generado al azar: entrada a la izquierda, salida a la derecha.

const InputSetup = preload("res://scripts/core/input_setup.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const FieldGen = preload("res://scripts/world/field_gen.gd")
const Expedition = preload("res://scripts/run/expedition.gd")
const Backpack = preload("res://scripts/run/backpack.gd")
const BiomeTheme = preload("res://scripts/world/biome_theme.gd")
const GameView = preload("res://scripts/gfx/game_view.gd")
const CameraRig = preload("res://scripts/gfx/camera_rig.gd")
const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const Player3D = preload("res://scripts/player/player3d.gd")
const Enemy3D = preload("res://scripts/combat/enemy3d.gd")
const Pellet3D = preload("res://scripts/combat/pellet3d.gd")
const Pickup3D = preload("res://scripts/field3d/pickup3d.gd")
const WeatherScript = preload("res://scripts/fx/weather.gd")
const HudScene = preload("res://scenes/ui/hud.tscn")

signal cleared
signal player_died

const TILE := 2.0

var data: Dictionary
var view: Control
var world: Node3D
var player: CharacterBody3D
var cam: Camera3D
var hud: CanvasLayer
var biome_tint := Color.WHITE
var _finished := false
var _full_cd := 0.0
var _cells: Array
var _arrow: MeshInstance3D
var _t := 0.0

func _ready() -> void:
	InputSetup.ensure()
	var st: Dictionary = GameState.state
	var biome: String = Expedition.current_biome(st)
	data = FieldGen.generate(Expedition.field_seed(st), biome)
	_cells = data["cells"]
	var theme := BiomeTheme.for_biome(data["biome"])
	biome_tint = theme["tint"]

	view = GameView.new()
	add_child(view)
	world = view.world
	var fog_color := biome_tint.lerp(Color(0.78, 0.8, 0.82), 0.62)
	view.set_fog(fog_color, 7.0, 30.0)

	_build_ground()
	_build_obstacles()
	_build_boundaries()
	_spawn_player()
	_spawn_enemies()
	_spawn_pickups()
	_build_exit_marker()

	var weather := WeatherScript.new()
	weather.biome_id = data["biome"]
	add_child(weather)

	hud = HudScene.instantiate()
	add_child(hud)
	hud.set_combat_visible(true)
	player.hurt.connect(func(hp: int) -> void:
		hud.set_hearts(hp, player.MAX_HP)
		cam.shake(1.0))
	player.ammo_changed.connect(func(loaded: int, left: float) -> void: hud.set_ammo(loaded, left))
	player.message.connect(func(t: String) -> void: hud.toast(t, 1.2))
	player.shot.connect(_on_player_shot)
	player.died.connect(func() -> void: player_died.emit())
	hud.set_hearts(player.hp, player.MAX_HP)
	hud.set_ammo(player.ammo, 0.0)
	_refresh_hud()
	var ex: Dictionary = st["expedition"]
	hud.toast("Campo %d de %d — %s" % [ex["field"] + 1, Expedition.FIELDS, theme["name"]], 2.5)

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
	var kind := "dirt" if data["biome"] in ["desert", "volcano"] else "ground"
	var mi := MeshInstance3D.new()
	mi.mesh = g.build(Ps1Material.make(Ps1Textures.by_name(kind, Color.WHITE), biome_tint, {"world_uv": 1.0}))
	mi.position = Vector3(size.x * TILE / 2.0, -0.3, size.y * TILE / 2.0)
	world.add_child(mi)

func _build_obstacles() -> void:
	var size: Vector2i = data["size"]
	var tree := Models.prop("tree")
	var rock := Models.prop("rock")
	for y in size.y:
		for x in size.x:
			if _cells[y][x] == 0:
				continue
			var border := y == 0 or y == size.y - 1
			var h := hash(Vector2i(x, y))
			var m := Models.node(tree if (border or h % 3 == 0) else rock, "white", biome_tint)
			m.position = tile_center(Vector2i(x, y))
			m.rotation.y = float(h % 628) / 100.0
			m.scale = Vector3.ONE * (1.1 + float(h % 5) * 0.08)
			world.add_child(m)
			if not border:
				_wall(m.position, Vector3(1.5, 2, 1.5))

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
	player.position = tile_center(Vector2i(1, data["entrance"].y))
	world.add_child(player)
	player.enable_combat(GameState.state["shotgun_level"])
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
	var p := tile_center(Vector2i(data["size"].x - 2, data["exit"].y))
	_arrow.position = p + Vector3(0, 0.8, 0)
	world.add_child(_arrow)

func _on_enemy_died(pos: Vector3, drop: String) -> void:
	if drop != "":
		_add_pickup(drop, pos)

func _on_player_shot(origin: Vector3, dirs: Array) -> void:
	cam.shake(0.5)
	for d in dirs:
		var pellet: Node3D = Pellet3D.new()
		pellet.position = origin
		pellet.dir = d
		pellet.is_blocked = is_blocked
		world.add_child(pellet)

func _refresh_hud() -> void:
	var st: Dictionary = GameState.state
	var pack: RefCounted = Backpack.from_dict(st["expedition"]["backpack"])
	hud.set_stats(st["day"], st["money"])
	hud.set_backpack("Mochila %d/%d" % [pack.total(), pack.capacity])

func _process(delta: float) -> void:
	if _finished or not is_instance_valid(player):
		return
	_t += delta
	_full_cd = maxf(_full_cd - delta, 0.0)
	_arrow.position.x += sin(_t * 4.0) * delta * 1.2
	for p in get_tree().get_nodes_in_group("pickups"):
		if player.global_position.distance_to(p.global_position) < 1.5:
			var r := Expedition.collect(GameState.state, p.item, 1)
			if r["overflow"] > 0:
				if _full_cd <= 0.0:
					hud.toast("Mochila llena", 1.0)
					_full_cd = 1.2
			else:
				GameState.state = r["state"]
				hud.toast("+1 %s" % GameData.items().get(p.item, {}).get("name", p.item), 0.8)
				p.queue_free()
				_refresh_hud()
	if player.global_position.x >= (data["size"].x - 1) * TILE + 1.0:
		_finished = true
		cleared.emit()
