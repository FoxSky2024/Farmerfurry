extends Node2D
## Un campo de expedicion generado al azar: entrada a la izquierda, salida a la derecha.

const Sprites = preload("res://scripts/core/sprites.gd")
const InputSetup = preload("res://scripts/core/input_setup.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const FieldGen = preload("res://scripts/world/field_gen.gd")
const Expedition = preload("res://scripts/run/expedition.gd")
const Backpack = preload("res://scripts/run/backpack.gd")
const PlayerScene = preload("res://scenes/player/player.tscn")
const HudScene = preload("res://scenes/ui/hud.tscn")
const EnemyScript = preload("res://scripts/combat/enemy.gd")
const PelletScript = preload("res://scripts/combat/pellet.gd")
const CameraShake = preload("res://scripts/fx/camera_shake.gd")
const WeatherScript = preload("res://scripts/fx/weather.gd")
const BiomeTheme = preload("res://scripts/world/biome_theme.gd")
const PickupScript = preload("res://scripts/field/pickup.gd")

signal cleared
signal player_died

const TILE := 32

var data: Dictionary
var world: Node2D
var player: CharacterBody2D
var hud: CanvasLayer
var biome_tint := Color.WHITE
var _finished := false
var _full_cd := 0.0
var _cam: Camera2D
var _cells: Array

## Terreno plano del bioma, detras de todo.
class Ground extends Node2D:
	var field_data: Dictionary
	var base_tex: Texture2D
	var tint := Color.WHITE

	func _init() -> void:
		z_index = -20

	func _draw() -> void:
		var size: Vector2i = field_data["size"]
		for y in size.y:
			for x in size.x:
				var h := hash(Vector2i(x, y))
				var fx := -1.0 if h & 1 else 1.0
				var fy := -1.0 if h & 2 else 1.0
				draw_set_transform(Vector2(x * 32 + (32 if fx < 0 else 0), y * 32 + (32 if fy < 0 else 0)), 0.0, Vector2(fx, fy))
				draw_texture(base_tex, Vector2.ZERO, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var path: Vector2i = field_data["exit"]
		draw_rect(Rect2((size.x - 2) * 32, path.y * 32, 64, 64), Color(0.91, 0.76, 0.29, 0.18))

## Flecha pulsante que marca la salida.
class ExitMarker extends Node2D:
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var a := 0.55 + 0.35 * sin(t * 4.0)
		var c := Color(0.91, 0.76, 0.29, a)
		draw_colored_polygon(PackedVector2Array([Vector2(-8, -10), Vector2(8, 0), Vector2(-8, 10)]), c)
		draw_colored_polygon(PackedVector2Array([Vector2(-20, -10), Vector2(-4, 0), Vector2(-20, 10)]), c)

func _ready() -> void:
	InputSetup.ensure()
	RenderingServer.set_default_clear_color(Color("16161c"))
	var st: Dictionary = GameState.state
	var biome: String = Expedition.current_biome(st)
	data = FieldGen.generate(Expedition.field_seed(st), biome)
	_cells = data["cells"]
	var theme := BiomeTheme.for_biome(data["biome"])
	biome_tint = theme["tint"]

	var ground := Ground.new()
	ground.field_data = data
	ground.base_tex = Sprites.tex("tile_dirt" if data["biome"] in ["desert", "volcano"] else "tile_grass")
	ground.tint = biome_tint
	add_child(ground)

	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)
	_build_obstacles()
	_build_boundaries()
	_spawn_player()
	_spawn_enemies()
	_spawn_pickups()

	var marker := ExitMarker.new()
	marker.position = Vector2((data["size"].x - 1) * TILE + 16, (data["exit"].y + 1) * TILE)
	marker.z_index = -10
	add_child(marker)

	var weather := WeatherScript.new()
	weather.biome_id = data["biome"]
	add_child(weather)

	hud = HudScene.instantiate()
	add_child(hud)
	hud.set_combat_visible(true)
	player.hurt.connect(func(hp: int) -> void:
		hud.set_hearts(hp, player.MAX_HP)
		_cam.kick(5.0, 0.3))
	player.ammo_changed.connect(_on_ammo_changed)
	player.message.connect(func(t: String) -> void: hud.toast(t, 1.2))
	player.shot.connect(_on_player_shot)
	player.died.connect(func() -> void: player_died.emit())
	hud.set_hearts(player.hp, player.MAX_HP)
	_refresh_hud()
	var ex: Dictionary = st["expedition"]
	hud.toast("Campo %d de %d — %s" % [ex["field"] + 1, Expedition.FIELDS, theme["name"]], 2.5)

func tile_to_world(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, (c.y + 1) * TILE)

func is_blocked(p: Vector2) -> bool:
	var cx := int(floor(p.x / TILE))
	var cy := int(floor(p.y / TILE))
	if cy < 0 or cy >= _cells.size() or cx < 0 or cx >= _cells[0].size():
		return true
	return _cells[cy][cx] != 0

func _body(rect: Rect2) -> void:
	var b := StaticBody2D.new()
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	b.position = rect.position + rect.size / 2.0
	b.add_child(col)
	add_child(b)

func _build_obstacles() -> void:
	var size: Vector2i = data["size"]
	for y in size.y:
		for x in size.x:
			if _cells[y][x] == 0:
				continue
			var border := y == 0 or y == size.y - 1
			var h := hash(Vector2i(x, y))
			var tree := border or (h % 3 == 0)
			var s := Sprite2D.new()
			s.texture = Sprites.tex("obstacle_tree" if tree else "obstacle_rock")
			s.centered = false
			s.offset = Vector2(-16, -32)
			s.position = Vector2(x * TILE + 16, (y + 1) * TILE)
			s.modulate = biome_tint
			world.add_child(s)
			if not border:
				_body(Rect2(x * TILE + 4, y * TILE + 10, TILE - 8, TILE - 12))
	_body(Rect2(0, 0, size.x * TILE, TILE))
	_body(Rect2(0, (size.y - 1) * TILE, size.x * TILE, TILE))

func _build_boundaries() -> void:
	var size: Vector2i = data["size"]
	_body(Rect2(-TILE, 0, TILE, size.y * TILE))
	_body(Rect2(size.x * TILE + TILE, 0, TILE, size.y * TILE))

func _spawn_player() -> void:
	player = PlayerScene.instantiate()
	world.add_child(player)
	player.position = tile_to_world(Vector2i(1, data["entrance"].y))
	var st: Dictionary = GameState.state
	player.enable_combat(st["shotgun_level"], st["expedition"]["shells"])
	player.enemy_positions = func() -> Array[Vector2]:
		var out: Array[Vector2] = []
		for e in get_tree().get_nodes_in_group("enemies"):
			out.append(e.position + Vector2(0, -8))
		return out
	var cam: Camera2D = CameraShake.new()
	_cam = cam
	cam.zoom = Vector2(2, 2)
	cam.position_smoothing_enabled = true
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = data["size"].x * TILE
	cam.limit_bottom = data["size"].y * TILE
	player.add_child(cam)

func _spawn_enemies() -> void:
	for e in data["enemies"]:
		var en: CharacterBody2D = EnemyScript.new()
		en.setup(e["type"])
		en.target = player
		world.add_child(en)
		en.position = tile_to_world(e["pos"])
		en.died.connect(_on_enemy_died)

func _spawn_pickups() -> void:
	for n in data["nodes"]:
		_add_pickup(n["item"], tile_to_world(n["pos"]))

func _add_pickup(item: String, pos: Vector2) -> void:
	var p: Node2D = PickupScript.new()
	p.item = item
	p.position = pos
	world.add_child(p)

func _on_enemy_died(pos: Vector2, drop: String) -> void:
	if drop != "":
		_add_pickup(drop, pos)

func _on_player_shot(origin: Vector2, dirs: Array) -> void:
	_cam.kick(2.5, 0.14)
	for d in dirs:
		var pellet: Node2D = PelletScript.new()
		pellet.position = origin
		pellet.dir = d
		pellet.is_blocked = is_blocked
		world.add_child(pellet)

func _on_ammo_changed(loaded: int, reserve: int) -> void:
	GameState.state = Expedition.set_shells(GameState.state, loaded + reserve)
	_refresh_hud()

func _refresh_hud() -> void:
	var st: Dictionary = GameState.state
	var pack: RefCounted = Backpack.from_dict(st["expedition"]["backpack"])
	hud.set_stats(st["day"], st["money"], player.ammo)
	hud.set_backpack("Reserva %d  ·  Mochila %d/%d" % [player.reserve, pack.total(), pack.capacity])

func _process(delta: float) -> void:
	if _finished or not is_instance_valid(player):
		return
	_full_cd = maxf(_full_cd - delta, 0.0)
	for p in get_tree().get_nodes_in_group("pickups"):
		if player.position.distance_to(p.position) < 16.0:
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
	if player.position.x >= (data["size"].x - 1) * TILE + 8.0:
		_finished = true
		cleared.emit()
