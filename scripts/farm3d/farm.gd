extends Node
## La granja en 3D: terreno de 28 x 20 m con valla, granero, pozo y recursos para recoger con herramientas.

const InputSetup = preload("res://scripts/core/input_setup.gd")
const Economy = preload("res://scripts/farm/economy.gd")
const FarmInteraction = preload("res://scripts/farm/farm_interaction.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const ShopScene = preload("res://scripts/ui/shop.gd")
const GameView = preload("res://scripts/gfx/game_view.gd")
const CameraRig = preload("res://scripts/gfx/camera_rig.gd")
const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const Plot3D = preload("res://scripts/farm3d/plot3d.gd")
const Player3D = preload("res://scripts/player/player3d.gd")
const HudScene = preload("res://scenes/ui/hud.tscn")
const Tools = preload("res://scripts/farm/tools.gd")
const Resources3D = preload("res://scripts/farm3d/resources3d.gd")
const BarnMenu = preload("res://scripts/ui/barn.gd")
const Pellet3D = preload("res://scripts/combat/pellet3d.gd")
const FarmDetails = preload("res://scripts/farm3d/farm_details.gd")
const Parry = preload("res://scripts/player/parry.gd")
const Pond = preload("res://scripts/farm3d/pond.gd")
const Outskirts3D = preload("res://scripts/farm3d/outskirts3d.gd")
const Pickup3D = preload("res://scripts/farm3d/pickup3d.gd")
const Trip = preload("res://scripts/farm/trip.gd")
const OutskirtsGen = preload("res://scripts/world/outskirts_gen.gd")
const FishingSession = preload("res://scripts/farm3d/fishing_session.gd")
const Weather = preload("res://scripts/world/weather.gd")
const Growth = preload("res://scripts/farm/growth.gd")
const Placement = preload("res://scripts/farm/placement.gd")
const Rain3D = preload("res://scripts/farm3d/rain3d.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const Bees3D = preload("res://scripts/farm3d/bees3d.gd")
const Honey = preload("res://scripts/farm/honey.gd")
const Butterflies3D = preload("res://scripts/farm3d/butterflies3d.gd")
const PlotGrid = preload("res://scripts/farm/plot_grid.gd")
const Crow3D = preload("res://scripts/farm3d/crow3d.gd")
const Fireflies3D = preload("res://scripts/farm3d/fireflies3d.gd")
const InventoryUI = preload("res://scripts/ui/inventory.gd")

const FLOOR_TOP := 0.06
const PATH_TOP := 0.05

const TILE := 2.0
const FARM_W := 14
const FARM_H := 10
const FOG := Color("a9b7b2")

var preview := false       # true: solo el escenario, para el fondo del titulo (sin gato ni interfaz)
var view: Control
var world: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var plot_nodes: Array = []
var _solids: Array[Rect2] = []
var _centers: Array = []
var resources: Resources3D
var selected_seed := "carrot"
var _target: Dictionary = {}
var _highlight: MeshInstance3D
var _interactables: Array = []   # {kind, node, radius}
var _shop_open := false
var _t := 0.0
var weather: Weather
var _rain: Node3D
var _flash := 0.0
var _growth_acc := 0.0
var _preview_cam: Camera3D
var _flies: Node3D
var _inventory: Node
var _flower_spots: Array = []
var _butterflies: Node3D
var _ponds: Array = []
var outskirts: Outskirts3D
var _cam: Node3D
var _dead := false
var _hive_nodes: Array = []   # {node, index}

func _ready() -> void:
	InputSetup.ensure()
	view = GameView.new()
	add_child(view)
	world = view.world
	view.set_fog(FOG, 16.0, 28.0)
	_centers.resize(PlotGrid.COLS * PlotGrid.ROWS)
	_centers.fill(Vector2(-99, -99))
	_build_ground()
	_build_fence()
	_build_props()
	_build_details()
	_build_plots()
	resources = Resources3D.new()
	resources.build(world, GameState.state["removed"], FLOOR_TOP)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	weather = Weather.new(rng)
	_rain = Rain3D.new()
	world.add_child(_rain)
	_load_placed()
	var flies := Fireflies3D.new()
	world.add_child(flies)
	_flies = flies

	if preview:
		_setup_preview()
		return
	player = Player3D.new()
	player.position = Vector3(17, 0, 17)
	world.add_child(player)
	var cam := CameraRig.new()
	cam.target = player
	cam.bounds = Rect2(7, 5, 14, 10)
	world.add_child(cam)
	cam.snap()
	_cam = cam
	_rain.follow = player
	_build_crows()
	_flies.follow = player
	_butterflies = Butterflies3D.new()
	world.add_child(_butterflies)
	_butterflies.follow = player

	var hl := LowPoly.new()
	for s in [[Vector3(2.0, 0.05, 0.1), Vector3(0, 0, 0.95)], [Vector3(2.0, 0.05, 0.1), Vector3(0, 0, -0.95)],
			[Vector3(0.1, 0.05, 2.0), Vector3(0.95, 0, 0)], [Vector3(0.1, 0.05, 2.0), Vector3(-0.95, 0, 0)]]:
		hl.add_box(s[0], s[1], Color("fff2a8"))
	_highlight = MeshInstance3D.new()
	_highlight.mesh = hl.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"emission": 1.0}))
	_highlight.visible = false
	world.add_child(_highlight)

	hud = HudScene.instantiate()
	add_child(hud)
	hud.seed_cycle_pressed.connect(_cycle_seed)
	hud.tool_cycle_pressed.connect(_cycle_tool)
	# La escopeta sigue disponible (sin monstruos por ahora): se saca con su boton.
	hud.set_combat_visible(true)
	player.enable_combat(GameState.state["shotgun_level"])
	outskirts = Outskirts3D.new()
	add_child(outskirts)
	outskirts.build(world, _world_seed(), FLOOR_TOP, _wall, player)
	_ponds.append_array(outskirts.ponds)
	for en in outskirts.enemies:
		en.died.connect(_on_enemy_died)
	player.enemy_positions = func() -> Array[Vector2]:
		var out: Array[Vector2] = []
		for e in get_tree().get_nodes_in_group("enemies"):
			out.append(Vector2(e.global_position.x, e.global_position.z))
		return out
	player.hurt.connect(func(hp: int) -> void:
		hud.set_hearts(hp, player.MAX_HP)
		_cam.shake(1.0))
	player.died.connect(_on_player_died)
	player.blue_changed.connect(func(n: int) -> void: hud.set_blue(n))
	player.parried.connect(_on_parried)
	hud.set_hearts(player.hp, player.MAX_HP)
	player.ammo_changed.connect(func(loaded: int, left: float) -> void: hud.set_ammo(loaded, left))
	player.message.connect(func(t: String) -> void: hud.toast(t, 1.2))
	player.shot.connect(_on_player_shot)
	hud.set_ammo(player.ammo, 0.0)
	_fix_selected_seed()
	refresh_all()

## Vista de plano para el titulo: camara casi cenital sobre toda la granja, sin personaje.
func _setup_preview() -> void:
	_preview_cam = Camera3D.new()
	_preview_cam.fov = 38.0
	_preview_cam.near = 2.0
	_preview_cam.far = 120.0
	world.add_child(_preview_cam)
	_preview_cam.current = true
	view.set_fog(FOG, 16.0, 110.0)   # desde arriba la niebla no debe tapar la granja
	_flies.position = Vector3(14, 0.9, 10)
	_flies.follow = null
	_rain.follow = null
	_update_preview_cam()

func _update_preview_cam() -> void:
	var sway := sin(_t * 0.25) * 2.0
	_preview_cam.position = Vector3(14.0 + sway, 36.0, 17.5)
	_preview_cam.look_at(Vector3(14.0 + sway * 0.3, 0.0, 9.5), Vector3.UP)

func tile_center(tx: int, ty: int) -> Vector3:
	return Vector3((tx + 0.5) * TILE, 0, (ty + 0.5) * TILE)

func _add(lp: LowPoly, kind: String, pos: Vector3, tint: Color = Color.WHITE, extra: Dictionary = {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = lp.build(Ps1Material.make(Ps1Textures.by_name(kind, tint), tint, extra))
	mi.position = pos
	world.add_child(mi)
	return mi

func _wall(center: Vector3, size: Vector3) -> void:
	_solids.append(Rect2(center.x - size.x / 2.0, center.z - size.z / 2.0, size.x, size.z))
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.position = center + Vector3(0, size.y / 2.0, 0)
	body.add_child(col)
	world.add_child(body)

func _build_ground() -> void:
	var g := LowPoly.new()
	g.add_box(Vector3(200, 0.3, 160), Vector3(30, -0.3, 10), Color.WHITE)
	_add(g, "ground", Vector3.ZERO, Color("9bc46c"), {"world_uv": 1.0})
	var f := LowPoly.new()
	f.add_box(Vector3(FARM_W * TILE, FLOOR_TOP, FARM_H * TILE), Vector3.ZERO, Color.WHITE)
	_add(f, "ground", Vector3(FARM_W * TILE / 2.0, 0, FARM_H * TILE / 2.0), Color("9bc46c"), {"world_uv": 1.0})

## Huecos de la valla (puertas): lado -> casillas libres.
const GAPS := {"south": [2, 3], "north": [10, 11], "east": [5, 6], "west": [4, 5]}

func _build_fence() -> void:
	var seg := Models.prop("fence")
	for x in FARM_W:
		for side in ["north", "south"]:
			if x in GAPS[side]:
				continue
			var m := Models.node(seg, "wood")
			m.position = Vector3((x + 0.5) * TILE, FLOOR_TOP, (0 if side == "north" else FARM_H) * TILE)
			world.add_child(m)
	for y in FARM_H:
		for side in ["west", "east"]:
			if y in GAPS[side]:
				continue
			var m2 := Models.node(seg, "wood")
			m2.position = Vector3((0 if side == "west" else FARM_W) * TILE, FLOOR_TOP, (y + 0.5) * TILE)
			m2.rotation_degrees.y = 90
			world.add_child(m2)
	# Colisiones por tramos continuos, saltando las puertas.
	for side in ["north", "south"]:
		var z := (0 if side == "north" else FARM_H) * TILE
		for run in _runs(FARM_W, GAPS[side]):
			_wall(Vector3((run.x + run.y) * TILE / 2.0, 0, z), Vector3((run.y - run.x) * TILE, 2, 0.4))
	for side in ["west", "east"]:
		var x2 := (0 if side == "west" else FARM_W) * TILE
		for run in _runs(FARM_H, GAPS[side]):
			_wall(Vector3(x2, 0, (run.x + run.y) * TILE / 2.0), Vector3(0.4, 2, (run.y - run.x) * TILE))

## Tramos [inicio, fin) de 0..n que no son puertas.
func _runs(n: int, gaps: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var start := -1
	for i in n + 1:
		var open := i < n and not i in gaps
		if open and start < 0:
			start = i
		elif not open and start >= 0:
			out.append(Vector2(start, i))
			start = -1
	return out

func _prop(name: String, kind: String, pos: Vector3, solid: Vector3, group: String = "") -> Node3D:
	var m := Models.node(Models.prop(name), kind)
	m.position = pos
	world.add_child(m)
	_wall(pos, solid)
	if group != "":
		_interactables.append({"kind": group, "node": m, "radius": 2.2})
	return m

func _build_props() -> void:
	_prop("barn", "wood", Vector3(5, FLOOR_TOP, 4.3), Vector3(5.2, 4, 4.2))
	var door := Node3D.new()
	door.position = Vector3(5, FLOOR_TOP, 7.2)
	world.add_child(door)
	_interactables.append({"kind": "barn", "node": door, "radius": 1.8})
	_prop("box", "wood", Vector3(23, FLOOR_TOP, 7), Vector3(1.4, 1, 1.0), "box")
	_prop("chest", "wood", Vector3(23, FLOOR_TOP, 15), Vector3(1.2, 1, 0.8), "chest")

func _build_plots() -> void:
	for i in PlotGrid.core_indices():
		var c := PlotGrid.cell(i)
		var n: Node3D = Plot3D.new()
		n.index = i
		n.position = tile_center(c.x, c.y) + Vector3(0, FLOOR_TOP, 0)
		world.add_child(n)
		plot_nodes.append(n)
		_centers[i] = Vector2(n.position.x, n.position.z)

func _build_details() -> void:
	var details := FarmDetails.new()
	details.build(world, _wall, FLOOR_TOP)
	var pond := Pond.new()
	pond.rect = FarmDetails.POND
	world.add_child(pond)
	pond.build(FLOOR_TOP, _wall)
	_ponds.append(pond)
	_flower_spots = details.flower_spots

func refresh_all() -> void:
	var plots: Array = GameState.state["plots"]
	for node in plot_nodes:
		node.refresh(plots[node.index])
	hud.set_stats(GameState.state["day"], GameState.state["money"])
	hud.set_tool(_tool())
	_update_seed_label()

# ---------------------------------------------------------------- interaccion
func _process(delta: float) -> void:
	_t += delta
	if preview:
		_update_preview_cam()
		return
	_update_world(delta)
	if Input.is_action_just_pressed("inventory") and not _shop_open:
		if is_instance_valid(_inventory):
			_inventory.queue_free()
		else:
			_open_inventory()
	_update_outside()
	if _shop_open:
		return
	_target = _find_target()
	if _target.is_empty():
		_highlight.visible = false
		hud.set_prompt("")
	else:
		_highlight.visible = true
		_highlight.position = _target["pos"] + Vector3(0, 0.3, 0)
		hud.set_prompt(_target["label"])
	if Input.is_action_just_pressed("interact") and not _target.is_empty():
		_interact(_target)

func _find_target() -> Dictionary:
	var f: Vector2 = player.facing
	var probe: Vector3 = player.position + Vector3(f.x, 0, f.y) * 1.1
	var best := {}
	var best_d := 1e9
	for node in plot_nodes:
		var d := probe.distance_to(node.position)
		if d < 1.5 and d < best_d:
			best_d = d
			best = {"kind": "plot", "index": node.index, "pos": node.position,
				"label": _plot_label(GameState.state["plots"][node.index])}
	if not best.is_empty() and best["label"] == "":
		best = {}
		best_d = 1e9
	var tool := _tool()
	var res := resources.nearest(probe, tool, 1.7)
	if not res.is_empty() and 1.0 < best_d + 1.0:
		var rd := Vector2(probe.x, probe.z).distance_to(Vector2(res["node"].position.x, res["node"].position.z))
		if rd < best_d:
			best_d = rd
			best = {"kind": "resource", "entry": res, "pos": res["node"].position, "label": tool}
	var wild := outskirts.nearest(probe, tool, 1.7) if outskirts != null else {}
	if not wild.is_empty():
		var wd := Vector2(probe.x, probe.z).distance_to(Vector2(wild["pos"].x, wild["pos"].z))
		if wd < best_d:
			best_d = wd
			best = {"kind": "wild", "entry": wild, "pos": wild["pos"], "label": tool}
	if best.is_empty() and tool == "rod":
		for pd in _ponds:
			if pd.near(Vector2(probe.x, probe.z), 0.6):
				var c: Vector2 = pd.center()
				best = {"kind": "water", "pos": Vector3(c.x, FLOOR_TOP, c.y), "label": "rod", "pond": pd}
	for it in _interactables:
		var node: Node3D = it["node"]
		var d := probe.distance_to(node.position)
		if d < it["radius"] and d < best_d:
			best_d = d
			best = {"kind": it["kind"], "pos": node.position, "it": it,
				"label": {"box": "coin", "chest": "chest", "barn": "home"}.get(it["kind"], "hand")}
			if it["kind"] == "hive" and Honey.ready(GameState.state, it["index"]):
				best["label"] = "honey"
	return best

func _plot_label(plot: Dictionary) -> String:
	match plot["state"]:
		"empty":
			return "hoe" if _tool() == "hoe" else ""
		"tilled":
			return selected_seed
		"planted":
			return "" if plot["watered"] else "drop"
		"ready":
			return "hand"
	return ""

func _interact(target: Dictionary) -> void:
	match target["kind"]:
		"plot":
			var r := FarmInteraction.act(GameState.state, target["index"], selected_seed, _tool())
			if GameState.state["plots"][target["index"]]["state"] == "empty" and _tool() == "hoe":
				player.punch("hoe")
			GameState.state = r["state"]
			if r["message"] != "":
				hud.toast(r["message"], 1.2)
			_save_and_refresh()
		"box":
			var before: int = GameState.state["money"]
			GameState.state = Economy.sell_all(GameState.state)
			var gained: int = GameState.state["money"] - before
			hud.toast("Vendiste todo por %d monedas" % gained if gained > 0 else "No tienes nada que vender", 1.6)
			_save_and_refresh()
		"chest":
			_open_menu(ShopScene.new())
		"barn":
			_open_menu(BarnMenu.new())
		"drop":
			GameState.state = Placement.pickup_drop(GameState.state, target["it"]["id"])
			_remove_interactable(target["it"])
			hud.toast("Recogido", 0.8)
			_save_and_refresh()
		"hive":
			if Honey.ready(GameState.state, target["it"]["index"]):
				GameState.state = Honey.collect(GameState.state, target["it"]["index"])
				Fx3D.burst(world, target["pos"] + Vector3(0, 1.0, 0), "harvest", 1.2)
				hud.toast("+1 Miel", 1.2)
				_save_and_refresh()
				return
			GameState.state = Placement.pickup_hive(GameState.state, target["it"]["index"])
			_remove_interactable(target["it"])
			_rebuild_hives()
			hud.toast("Recogiste el panal", 1.0)
			_save_and_refresh()
		"water":
			_start_fishing(target["pond"])
		"wild":
			var w: Dictionary = target["entry"]
			player.punch(_tool())
			Fx3D.burst(world, w["pos"] + Vector3(0, 0.8, 0), {"tree": "wood", "rock": "stone", "grass": "leaf"}.get(w["kind"], "leaf"), 0.8)
			_cam.shake(0.4)
			if outskirts.hit(w):
				GameState.state = Tools.harvest_trip(GameState.state, w["kind"])
				var it: String = Tools.RESOURCES[w["kind"]]["item"]
				hud.toast("+%d %s" % [Tools.RESOURCES[w["kind"]]["qty"], GameData.items().get(it, {}).get("name", it)], 1.0)
				_save_and_refresh()
		"resource":
			var e: Dictionary = target["entry"]
			player.punch(_tool())
			if resources.hit(e):
				GameState.state = Tools.harvest(GameState.state, e["id"], e["kind"])
				var item: String = Tools.RESOURCES[e["kind"]]["item"]
				hud.toast("+%d %s" % [Tools.RESOURCES[e["kind"]]["qty"], GameData.items().get(item, {}).get("name", item)], 1.2)
				_save_and_refresh()

func _on_player_shot(origin: Vector3, dirs: Array) -> void:
	for d in dirs:
		var pellet: Node3D = Pellet3D.new()
		pellet.position = origin
		pellet.dir = d
		pellet.blue = player.last_shot_blue
		pellet.damage = Parry.damage_for(player.last_shot_blue)
		pellet.is_blocked = func(_p) -> bool: return false
		world.add_child(pellet)

## Pesca: lanza al punto del agua mas cercano a donde miras; el jugador se queda quieto hasta terminar.
func _start_fishing(pd: Node) -> void:
	var f: Vector2 = player.facing
	var spot := Vector2(player.position.x, player.position.z) + f * 2.4
	var r: Rect2 = pd.rect.grow(-0.7)
	spot = Vector2(clampf(spot.x, r.position.x, r.end.x), clampf(spot.y, r.position.y, r.end.y))
	var s := FishingSession.new()
	s.world = world
	s.player = player
	s.spot = Vector3(spot.x, FLOOR_TOP + 0.12, spot.y)
	_shop_open = true
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	player.punch("rod")
	add_child(s)
	s.message.connect(func(t: String) -> void: hud.toast(t, 1.2))
	s.finished.connect(func(fish: String) -> void:
		_shop_open = false
		player.set_physics_process(true)
		if fish != "":
			var inv: Dictionary = GameState.state["inventory"]
			if _is_outside():
				GameState.state = Trip.collect(GameState.state, fish, 1)
			else:
				inv[fish] = inv.get(fish, 0) + 1
			hud.toast("Pescaste: %s" % GameData.items().get(fish, {}).get("name", fish), 1.8)
		_save_and_refresh())
	s.start()

## Parry perfecto: parada de tiempo breve, texto y sacudida; la bala azul ya esta en la mochila.
func _on_parried() -> void:
	hud.popup("PARRY")
	_cam.shake(1.6)
	Engine.time_scale = 0.2
	await get_tree().create_timer(0.12, true, false, true).timeout
	Engine.time_scale = 1.0

func _world_seed() -> int:
	return int(GameState.state.get("world_seed", 20241203))

func _is_outside() -> bool:
	var p := Vector2(player.position.x, player.position.z)
	return not Rect2(0.0, 0.0, 28.0, 20.0).has_point(p)

## Volver a la granja con lo recogido fuera lo deja a salvo; la camara se suelta fuera de la valla.
func _update_outside() -> void:
	if player == null or _dead:
		return
	var outside := _is_outside()
	if outside:
		_cam.bounds = OutskirtsGen.BOUNDS
	else:
		_cam.bounds = Rect2(7, 5, 14, 10)
		if not GameState.state["trip"].is_empty():
			GameState.state = Trip.finish(GameState.state)
			GameState.save_game()
	for p in get_tree().get_nodes_in_group("pickups"):
		if player.global_position.distance_to(p.global_position) < 1.5:
			GameState.state = Trip.collect(GameState.state, p.item, 1)
			hud.toast("+1 %s" % GameData.items().get(p.item, {}).get("name", p.item), 0.8)
			Fx3D.burst(world, p.global_position + Vector3(0, 0.3, 0), "harvest", 0.7)
			p.queue_free()

func _on_enemy_died(pos: Vector3, drop: String) -> void:
	if drop != "":
		var p: Node3D = Pickup3D.new()
		p.item = drop
		p.position = pos
		world.add_child(p)

## Si te derriban fuera pierdes lo de la salida y despiertas junto a la puerta de la granja.
func _on_player_died() -> void:
	if _dead:
		return
	_dead = true
	GameState.state = Trip.die(GameState.state)
	GameState.save_game()
	hud.toast("Te derribaron: pierdes lo de esta salida", 2.2)
	await get_tree().create_timer(2.2).timeout
	player.revive(Vector3(6.1, 0, 17.0))
	hud.set_hearts(player.hp, player.MAX_HP)
	_cam.snap()
	_dead = false

func _equip(tool: String) -> void:
	if not Tools.owns(GameState.state, tool):
		return
	GameState.state["tool"] = tool
	hud.set_tool(tool)
	GameState.save_game()

func _cycle_tool() -> void:
	_equip(Tools.cycle(GameState.state, 1))

func _tool() -> String:
	return GameState.state.get("tool", "hoe")

func _open_menu(menu: Node) -> void:
	_shop_open = true
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	add_child(menu)
	menu.closed.connect(func() -> void:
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
	hud.set_seed(selected_seed, n)

# ---------------------------------------------------------------- tiempo, clima, panales y objetos
func _plot_centers() -> Array:
	return _centers

func _hive_positions() -> Array:
	var out: Array = []
	for h in GameState.state["hives"]:
		out.append(Vector2(h[0], h[1]))
	return out

func _update_world(delta: float) -> void:
	weather.step(delta)
	_rain.set_amount(weather.rain_amount())
	_butterflies.hidden_in_rain = weather.rain_amount() > 0.3
	if weather.take_lightning():
		_flash = 1.0
	_flash = maxf(_flash - delta * 5.0, 0.0)
	view.set_weather(weather.rain_amount(), _flash)
	_growth_acc += delta
	if _growth_acc >= 0.5:
		GameState.state = Growth.tick(GameState.state, _growth_acc, weather.is_raining(), _hive_positions(), _plot_centers())
		GameState.state = Honey.tick(GameState.state, _growth_acc, weather.is_raining())
		for i in _hive_nodes.size():
			_hive_nodes[i]["bees"].honey_ready = Honey.ready(GameState.state, i)
		_growth_acc = 0.0
		var plots: Array = GameState.state["plots"]
		for node in plot_nodes:
			node.refresh(plots[node.index])

func _remove_interactable(it: Dictionary) -> void:
	_interactables.erase(it)
	if is_instance_valid(it["node"]):
		it["node"].queue_free()

func _load_placed() -> void:
	for d in GameState.state["drops"]:
		_spawn_drop(d)
	_rebuild_hives()

func _spawn_drop(d: Dictionary) -> void:
	var m := Models.node(Models.pickup(d["item"]), "white")
	m.position = Vector3(d["x"], FLOOR_TOP, d["z"])
	world.add_child(m)
	_interactables.append({"kind": "drop", "node": m, "radius": 1.3, "id": d["id"]})

func _rebuild_hives() -> void:
	for h in _hive_nodes:
		_interactables.erase(h["it"])
		if is_instance_valid(h["node"]):
			h["node"].queue_free()
	_hive_nodes.clear()
	var hives: Array = GameState.state["hives"]
	for i in hives.size():
		var root := Node3D.new()
		root.position = Vector3(hives[i][0], FLOOR_TOP, hives[i][1])
		root.add_child(Models.node(Models.prop("hive"), "white"))
		var bees := Bees3D.new()
		bees.flowers = _flower_spots
		root.add_child(bees)
		world.add_child(root)
		var it := {"kind": "hive", "node": root, "radius": 1.5, "index": i}
		_interactables.append(it)
		_hive_nodes.append({"node": root, "it": it, "bees": bees})

func _open_inventory() -> void:
	_inventory = InventoryUI.new()
	add_child(_inventory)
	_inventory.dropped.connect(_on_item_dropped)
	_inventory.equipped.connect(func(t: String) -> void:
		_equip(t)
		_inventory.refresh())
	_inventory.closed.connect(func() -> void: _inventory = null)

func _on_item_dropped(item: String) -> void:
	var f: Vector2 = player.facing
	var at := Vector2(player.position.x, player.position.z) + f * 1.6
	var before: Dictionary = GameState.state
	GameState.state = Placement.drop(GameState.state, item, 1, at)
	if GameState.state == before:
		return
	if item == "hive":
		_rebuild_hives()
		hud.toast("Panal colocado", 1.0)
	else:
		_spawn_drop(GameState.state["drops"][-1])
		hud.toast("Tiraste el objeto", 0.8)
	_save_and_refresh()

# ---------------------------------------------------------------- cuervos decorativos
## Sitios donde se posan los cuervos (x, altura, z): espantapajaros, troncos, tocones, heno, barriles, banco y rocas.
const PERCHES := [
	Vector3(6.6, 2.45, 8.6), Vector3(7.23, 1.32, 8.43),
	Vector3(3.6, 0.6, 18.0), Vector3(24.6, 0.66, 18.1),
	Vector3(2.2, 0.52, 12.6), Vector3(18.4, 0.57, 18.4), Vector3(26.3, 0.47, 15.4),
	Vector3(26.0, 1.45, 2.8), Vector3(8.7, 0.9, 2.2), Vector3(9.6, 0.9, 2.7),
	Vector3(3.2, 0.95, 9.6), Vector3(10.5, 0.72, 19.0), Vector3(22.0, 0.63, 19.2),
]

func _build_crows() -> void:
	var spots: Array = []
	for p in PERCHES:
		spots.append(Vector3(p.x, FLOOR_TOP + p.y, p.z))
	for i in 2:
		var crow := Crow3D.new()
		crow.setup(spots, i, 6.0 + i * 12.0)
		world.add_child(crow)
