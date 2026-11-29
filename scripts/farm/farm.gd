extends Node2D
## La granja: terreno cuadrado con valla de madera, puerta a la derecha y camino hacia las expediciones.

const Sprites = preload("res://scripts/core/sprites.gd")
const InputSetup = preload("res://scripts/core/input_setup.gd")
const Shadow = preload("res://scripts/fx/shadow.gd")
const Economy = preload("res://scripts/farm/economy.gd")
const FarmInteraction = preload("res://scripts/farm/farm_interaction.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const ShopScene = preload("res://scripts/ui/shop.gd")
const PlotScript = preload("res://scripts/farm/plot.gd")
const PlayerScene = preload("res://scenes/player/player.tscn")
const HudScene = preload("res://scenes/ui/hud.tscn")

signal expedition_requested

const TILE := 32
const FARM_W := 14
const FARM_H := 10
const GATE_ROW := 5
const PATH_END := 27
const PLOT_COLS := 6
const PLOT_ROWS := 4
const PLOT_ORIGIN := Vector2i(4, 3)

var world: Node2D
var player: CharacterBody2D
var hud: CanvasLayer
var plot_nodes: Array = []
var selected_seed := "carrot"
var _target: Dictionary = {}
var _highlight: Node2D
var _shop_open := false

## Terreno plano (pasto y camino); queda detras de todo lo demas.
class Ground extends Node2D:
	func _init() -> void:
		z_index = -20

	func _draw() -> void:
		var grass := Sprites.tex("tile_grass")
		for x in range(-3, PATH_END + 4):
			for y in range(-3, FARM_H + 4):
				var h := hash(Vector2i(x, y))
				var fx := -1.0 if h & 1 else 1.0
				var fy := -1.0 if h & 2 else 1.0
				draw_set_transform(Vector2(x * TILE + (TILE if fx < 0 else 0), y * TILE + (TILE if fy < 0 else 0)), 0.0, Vector2(fx, fy))
				draw_texture(grass, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var path := Sprites.tex("tile_path")
		for x in range(FARM_W - 1, PATH_END + 1):
			draw_texture(path, Vector2(x * TILE, GATE_ROW * TILE))

func _ready() -> void:
	InputSetup.ensure()
	add_child(Ground.new())
	world = Node2D.new()
	world.y_sort_enabled = true
	add_child(world)
	_build_fence()
	_build_props()
	_build_plots()
	_build_corridor()
	_build_exit()

	player = PlayerScene.instantiate()
	player.position = Vector2(8.5 * TILE, 8 * TILE)
	world.add_child(player)
	var cam := Camera2D.new()
	cam.zoom = Vector2(2, 2)
	cam.position_smoothing_enabled = true
	cam.limit_left = -3 * TILE
	cam.limit_top = -3 * TILE
	cam.limit_right = (PATH_END + 3) * TILE
	cam.limit_bottom = (FARM_H + 3) * TILE
	player.add_child(cam)

	_highlight = Highlight.new()
	world.add_child(_highlight)

	hud = HudScene.instantiate()
	add_child(hud)
	hud.seed_cycle_pressed.connect(_cycle_seed)
	_fix_selected_seed()
	refresh_all()

## Marco que senala con que se va a interactuar.
class Highlight extends Node2D:
	var box := Rect2()

	func _init() -> void:
		z_index = 50
		visible = false

	func _draw() -> void:
		draw_rect(box, Color(1, 1, 1, 0.9), false, 1.5)

func tile_to_world(tx: int, ty: int) -> Vector2:
	return Vector2(tx * TILE + TILE / 2.0, (ty + 1) * TILE)

func _sprite_at(sprite_name: String, pos: Vector2, offset: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Sprites.tex(sprite_name)
	s.centered = false
	s.offset = offset
	s.position = pos
	world.add_child(s)
	return s

func _wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	body.position = rect.position + rect.size / 2.0
	body.add_child(col)
	add_child(body)

func _build_fence() -> void:
	for x in FARM_W:
		for y in [0, FARM_H - 1]:
			_sprite_at("tile_fence_h", Vector2(x * TILE, (y + 1) * TILE), Vector2(0, -TILE))
	for y in range(1, FARM_H - 1):
		_sprite_at("tile_fence_v", Vector2(0, (y + 1) * TILE), Vector2(0, -TILE))
		if y != GATE_ROW:
			_sprite_at("tile_fence_v", Vector2((FARM_W - 1) * TILE, (y + 1) * TILE), Vector2(0, -TILE))
	_sprite_at("tile_gate", Vector2((FARM_W - 1) * TILE, (GATE_ROW + 1) * TILE), Vector2(0, -TILE))
	# colisiones de la valla (con hueco en la puerta)
	_wall(Rect2(0, 0.55 * TILE, FARM_W * TILE, 0.4 * TILE))
	_wall(Rect2(0, (FARM_H - 0.45) * TILE, FARM_W * TILE, 0.4 * TILE))
	_wall(Rect2(0.35 * TILE, 0, 0.3 * TILE, FARM_H * TILE))
	_wall(Rect2((FARM_W - 0.65) * TILE, 0, 0.3 * TILE, GATE_ROW * TILE))
	_wall(Rect2((FARM_W - 0.65) * TILE, (GATE_ROW + 1) * TILE, 0.3 * TILE, (FARM_H - GATE_ROW - 1) * TILE))

func _prop(sprite_name: String, tile: Vector2i, size: Vector2, solid: Rect2) -> Node2D:
	var pos := tile_to_world(tile.x, tile.y)
	var node := Node2D.new()
	node.position = pos
	var sh := Shadow.new()
	sh.radius = size.x * 0.32
	node.add_child(sh)
	var s := Sprite2D.new()
	s.texture = Sprites.tex(sprite_name)
	s.centered = false
	s.position = Vector2(-size.x / 2.0, -size.y)
	node.add_child(s)
	world.add_child(node)
	var body := StaticBody2D.new()
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = solid.size
	col.shape = shape
	col.position = solid.position + solid.size / 2.0
	body.add_child(col)
	node.add_child(body)
	return node

func _build_props() -> void:
	_prop("prop_house", Vector2i(2, 2), Vector2(64, 64), Rect2(-28, -22, 56, 22))
	var box := _prop("prop_box", Vector2i(11, 3), Vector2(32, 32), Rect2(-12, -12, 24, 12))
	box.add_to_group("shipping_box")
	var chest := _prop("prop_chest", Vector2i(11, 7), Vector2(32, 32), Rect2(-12, -12, 24, 12))
	chest.add_to_group("chest")

func _build_plots() -> void:
	for i in PLOT_COLS * PLOT_ROWS:
		var node: Node2D = PlotScript.new()
		node.index = i
		node.position = tile_to_world(PLOT_ORIGIN.x + i % PLOT_COLS, PLOT_ORIGIN.y + i / PLOT_COLS)
		world.add_child(node)
		plot_nodes.append(node)

func _build_corridor() -> void:
	var x0 := FARM_W * TILE
	var w := (PATH_END - FARM_W + 3) * TILE
	_wall(Rect2(x0, 3.2 * TILE, w, 0.6 * TILE))
	_wall(Rect2(x0, 7.2 * TILE, w, 0.6 * TILE))

func _build_exit() -> void:
	var area := Area2D.new()
	area.position = Vector2(PATH_END * TILE + TILE / 2.0, (GATE_ROW + 0.5) * TILE)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(TILE, 3 * TILE)
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(func(body: Node) -> void:
		if body.is_in_group("player"):
			expedition_requested.emit())
	add_child(area)

func refresh_all() -> void:
	var plots: Array = GameState.state["plots"]
	for node in plot_nodes:
		node.refresh(plots[node.index])
	hud.set_stats(GameState.state["day"], GameState.state["money"])
	_update_seed_label()

# ---------------------------------------------------------------- interaccion
func _process(_delta: float) -> void:
	if _shop_open:
		return
	_target = _find_target()
	if _target.is_empty():
		_highlight.visible = false
		hud.set_prompt("")
	else:
		_highlight.visible = true
		_highlight.position = _target["pos"]
		_highlight.box = _target["box"]
		_highlight.queue_redraw()
		hud.set_prompt(_target["label"])
	if Input.is_action_just_pressed("interact") and not _target.is_empty():
		_interact(_target)

func _find_target() -> Dictionary:
	var probe: Vector2 = player.position + player.facing * 14.0 + Vector2(0, -8)
	var best := {}
	var best_d := 1e9
	for node in plot_nodes:
		var center: Vector2 = node.position + Vector2(0, -16)
		var d := probe.distance_to(center)
		if d < 20.0 and d < best_d:
			best_d = d
			best = {"kind": "plot", "index": node.index, "pos": node.position, "box": Rect2(-16, -32, 32, 32),
				"label": _plot_label(GameState.state["plots"][node.index])}
	for node in get_tree().get_nodes_in_group("shipping_box"):
		var d := probe.distance_to(node.position + Vector2(0, -12))
		if d < 26.0 and d < best_d:
			best_d = d
			best = {"kind": "box", "pos": node.position, "box": Rect2(-16, -32, 32, 32), "label": "Vender todo"}
	for node in get_tree().get_nodes_in_group("chest"):
		var d := probe.distance_to(node.position + Vector2(0, -12))
		if d < 26.0 and d < best_d:
			best_d = d
			best = {"kind": "chest", "pos": node.position, "box": Rect2(-16, -32, 32, 32), "label": "Abrir el cofre"}
	return best

func _plot_label(plot: Dictionary) -> String:
	match plot["state"]:
		"empty":
			return "Labrar"
		"tilled":
			return "Sembrar %s" % GameData.get_crop(selected_seed).get("name", selected_seed)
		"planted":
			return "Ya está regada" if plot["watered"] else "Regar"
		"ready":
			return "Cosechar"
	return ""

func _interact(target: Dictionary) -> void:
	match target["kind"]:
		"plot":
			var r := FarmInteraction.act(GameState.state, target["index"], selected_seed)
			GameState.state = r["state"]
			if r["message"] != "":
				hud.toast(r["message"], 1.2)
			_save_and_refresh()
		"box":
			var before: int = GameState.state["money"]
			GameState.state = Economy.sell_all(GameState.state)
			var gained: int = GameState.state["money"] - before
			hud.toast("Vendiste todo por $%d" % gained if gained > 0 else "No tienes nada que vender", 1.6)
			_save_and_refresh()
		"chest":
			_open_shop()

func _open_shop() -> void:
	_shop_open = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	var shop = ShopScene.new()
	add_child(shop)
	shop.closed.connect(func() -> void:
		_shop_open = false
		player.set_physics_process(true)
		_fix_selected_seed()
		_save_and_refresh())

func _save_and_refresh() -> void:
	GameState.save_game()
	refresh_all()

func _owned_seeds() -> Array:
	var out: Array = []
	for id in GameData.crops():
		if GameState.state["seeds"].get(id, 0) > 0:
			out.append(id)
	return out

func _fix_selected_seed() -> void:
	var owned := _owned_seeds()
	if not owned.is_empty() and not (selected_seed in owned):
		selected_seed = owned[0]
	_update_seed_label()

func _cycle_seed() -> void:
	var owned := _owned_seeds()
	if owned.is_empty():
		hud.toast("No tienes semillas: compra en el cofre", 1.6)
		return
	var i := owned.find(selected_seed)
	selected_seed = owned[(i + 1) % owned.size()]
	_update_seed_label()

func _update_seed_label() -> void:
	var n: int = GameState.state["seeds"].get(selected_seed, 0)
	hud.set_seed_label("Semilla: %s ×%d" % [GameData.get_crop(selected_seed).get("name", selected_seed), n])
