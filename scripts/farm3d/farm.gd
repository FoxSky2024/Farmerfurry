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
const DayCycle = preload("res://scripts/world/day_cycle.gd")
const MAX_LAMPS := 10
const FLOOR_TOP := 0.06
const PATH_TOP := 0.05

const TILE := 2.0
const FARM_W := 14
const FARM_H := 10
const PLOT_COLS := 6
const PLOT_ROWS := 4
const PLOT_ORIGIN := Vector2i(4, 3)
const FOG := Color("a9b7b2")

var view: Control
var world: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var plot_nodes: Array = []
var resources: Resources3D
var selected_seed := "carrot"
var _target: Dictionary = {}
var _highlight: MeshInstance3D
var _interactables: Array = []   # {kind, node, radius}
var _shop_open := false
var _lamp_nodes: Array = []   # {root, light, flame}
var _t := 0.0

func _ready() -> void:
	InputSetup.ensure()
	view = GameView.new()
	add_child(view)
	world = view.world
	view.set_fog(FOG, 16.0, 44.0)
	_build_ground()
	_build_fence()
	_build_props()
	_build_plots()
	_build_details()
	resources = Resources3D.new()
	resources.build(world, GameState.state["removed"], FLOOR_TOP)
	_load_lamps()

	player = Player3D.new()
	player.position = Vector3(17, 0, 17)
	world.add_child(player)
	var cam := CameraRig.new()
	cam.target = player
	cam.bounds = Rect2(7, 5, 14, 10)
	world.add_child(cam)
	cam.snap()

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
	# La escopeta sigue disponible (sin monstruos por ahora): se saca con su boton.
	hud.set_combat_visible(true)
	player.enable_combat(GameState.state["shotgun_level"])
	player.enemy_positions = func() -> Array[Vector2]: return []
	player.ammo_changed.connect(func(loaded: int, left: float) -> void: hud.set_ammo(loaded, left))
	player.message.connect(func(t: String) -> void: hud.toast(t, 1.2))
	player.shot.connect(_on_player_shot)
	hud.set_ammo(player.ammo, 0.0)
	_fix_selected_seed()
	refresh_all()

func tile_center(tx: int, ty: int) -> Vector3:
	return Vector3((tx + 0.5) * TILE, 0, (ty + 0.5) * TILE)

func _add(lp: LowPoly, kind: String, pos: Vector3, tint: Color = Color.WHITE, extra: Dictionary = {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = lp.build(Ps1Material.make(Ps1Textures.by_name(kind, tint), tint, extra))
	mi.position = pos
	world.add_child(mi)
	return mi

func _wall(center: Vector3, size: Vector3) -> void:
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
	_add(g, "ground", Vector3.ZERO, Color("86ad5e"), {"world_uv": 1.0})
	var f := LowPoly.new()
	f.add_box(Vector3(FARM_W * TILE, FLOOR_TOP, FARM_H * TILE), Vector3.ZERO, Color.WHITE)
	_add(f, "ground", Vector3(FARM_W * TILE / 2.0, 0, FARM_H * TILE / 2.0), Color("9bc46c"), {"world_uv": 1.0})

func _build_fence() -> void:
	var seg := Models.prop("fence")
	for x in FARM_W:
		for z in [0, FARM_H]:
			var m := Models.node(seg, "wood")
			m.position = Vector3((x + 0.5) * TILE, FLOOR_TOP, z * TILE)
			world.add_child(m)
	for y in FARM_H:
		for x in [0, FARM_W]:
			var m2 := Models.node(seg, "wood")
			m2.position = Vector3(x * TILE, FLOOR_TOP, (y + 0.5) * TILE)
			m2.rotation_degrees.y = 90
			world.add_child(m2)
	var w := FARM_W * TILE
	var h := FARM_H * TILE
	_wall(Vector3(w / 2.0, 0, 0), Vector3(w, 2, 0.4))
	_wall(Vector3(w / 2.0, 0, h), Vector3(w, 2, 0.4))
	_wall(Vector3(0, 0, h / 2.0), Vector3(0.4, 2, h))
	_wall(Vector3(w, 0, h / 2.0), Vector3(0.4, 2, h))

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
	for i in PLOT_COLS * PLOT_ROWS:
		var n: Node3D = Plot3D.new()
		n.index = i
		n.position = tile_center(PLOT_ORIGIN.x + i % PLOT_COLS, PLOT_ORIGIN.y + i / PLOT_COLS) + Vector3(0, FLOOR_TOP, 0)
		world.add_child(n)
		plot_nodes.append(n)

func _build_details() -> void:
	FarmDetails.new().build(world, _wall, FLOOR_TOP)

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
	_update_lamps()
	if Input.is_action_just_pressed("place_light") and not _shop_open:
		_toggle_lamp_post()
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
	for it in _interactables:
		var node: Node3D = it["node"]
		var d := probe.distance_to(node.position)
		if d < it["radius"] and d < best_d:
			best_d = d
			best = {"kind": it["kind"], "pos": node.position,
				"label": {"box": "coin", "chest": "chest", "barn": "home"}.get(it["kind"], "hand")}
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
		"resource":
			var e: Dictionary = target["entry"]
			player.punch()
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
		pellet.is_blocked = func(_p) -> bool: return false
		world.add_child(pellet)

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

# ---------------------------------------------------------------- luces colocables
func _load_lamps() -> void:
	for p in GameState.state.get("lamps", []):
		_spawn_lamp(Vector2(p[0], p[1]))

func _spawn_lamp(p: Vector2) -> void:
	var root := Node3D.new()
	root.position = Vector3(p.x, FLOOR_TOP, p.y)
	var post := Models.node(Models.prop("lamp_post"), "white")
	root.add_child(post)
	var flame := Models.glow_node(Models.flame())
	flame.position = Vector3(0, 2.05, 0)
	root.add_child(flame)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.72, 0.4)
	light.omni_range = 8.0
	light.omni_attenuation = 1.6
	light.light_energy = 0.0
	light.position = Vector3(0, 2.3, 0)
	root.add_child(light)
	world.add_child(root)
	_wall(root.position, Vector3(0.3, 2, 0.3))
	_lamp_nodes.append({"root": root, "light": light, "flame": flame, "pos": p})

func _update_lamps() -> void:
	var night := DayCycle.is_night(float(GameState.state.get("clock", 0.5)))
	for l in _lamp_nodes:
		var on := night or DayCycle.daylight(float(GameState.state.get("clock", 0.5))) < 0.55
		l["flame"].visible = on
		l["light"].light_energy = (3.2 + sin(_t * 9.0 + l["pos"].x) * 0.2) if on else 0.0

func _toggle_lamp_post() -> void:
	var f: Vector2 = player.facing
	var probe := Vector2(player.position.x, player.position.z) + f * 1.4
	for l in _lamp_nodes:
		if l["pos"].distance_to(probe) < 1.6:
			hud.toast("Recogiste la luz", 1.0)
			GameState.state["lamps"] = _without(GameState.state["lamps"], l["pos"])
			l["root"].queue_free()
			_lamp_nodes.erase(l)
			GameState.save_game()
			return
	if _lamp_nodes.size() >= MAX_LAMPS:
		hud.toast("Ya no puedes poner más luces", 1.4)
		return
	if probe.x < 1.0 or probe.x > FARM_W * TILE - 1.0 or probe.y < 1.0 or probe.y > FARM_H * TILE - 1.0:
		hud.toast("Aquí no se puede poner una luz", 1.2)
		return
	var rounded := Vector2(snappedf(probe.x, 0.1), snappedf(probe.y, 0.1) + 0.03)
	GameState.state["lamps"].append([rounded.x, rounded.y])
	_spawn_lamp(rounded)
	hud.toast("Pusiste una luz", 1.0)
	GameState.save_game()

func _without(list: Array, p: Vector2) -> Array:
	var out: Array = []
	for e in list:
		if Vector2(e[0], e[1]).distance_to(p) > 0.05:
			out.append(e)
	return out
