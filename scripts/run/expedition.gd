extends RefCounted
## Una expedicion = un dia = 3 campos. Todo vive dentro de state["expedition"], asi
## se guarda con la partida y sobrevive a pausar o cerrar la app.

const Backpack = preload("res://scripts/run/backpack.gd")
const CropLogic = preload("res://scripts/farm/crop_logic.gd")
const GameData = preload("res://scripts/core/game_data.gd")

const FIELDS := 3
const MAX_SHELLS := 12
const MIN_SHELLS_AFTER_DEATH := 6

static func plan_biomes(seed_value: int) -> Array:
	var ids: Array = GameData.biomes().keys()
	ids.sort()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in range(ids.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = ids[i]
		ids[i] = ids[j]
		ids[j] = tmp
	return ids.slice(0, FIELDS)

static func begin(state: Dictionary, seed_value: int) -> Dictionary:
	var s := state.duplicate(true)
	var carry := mini(s["shells"], MAX_SHELLS)
	s["shells"] -= carry
	s["expedition"] = {"active": true, "field": 0, "seed": seed_value,
		"biomes": plan_biomes(seed_value), "backpack": {}, "shells": carry}
	return s

static func is_active(state: Dictionary) -> bool:
	return state.get("expedition", {}).get("active", false)

static func current_biome(state: Dictionary) -> String:
	var e: Dictionary = state["expedition"]
	return e["biomes"][e["field"]]

static func field_seed(state: Dictionary) -> int:
	var e: Dictionary = state["expedition"]
	return e["seed"] * 31 + e["field"] * 7919 + 1

## done = true cuando ya se termino el ultimo campo (el llamador cierra con finish_survived).
static func advance_field(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	if s["expedition"]["field"] + 1 >= FIELDS:
		return {"state": s, "done": true}
	s["expedition"]["field"] += 1
	return {"state": s, "done": false}

static func collect(state: Dictionary, item: String, qty: int) -> Dictionary:
	var s := state.duplicate(true)
	var pack: RefCounted = Backpack.from_dict(s["expedition"]["backpack"])
	var overflow: int = pack.add(item, qty)
	s["expedition"]["backpack"] = pack.to_dict()
	return {"state": s, "overflow": overflow}

static func set_shells(state: Dictionary, n: int) -> Dictionary:
	var s := state.duplicate(true)
	s["expedition"]["shells"] = maxi(n, 0)
	return s

static func finish_survived(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	if not is_active(s):
		return s
	var e: Dictionary = s["expedition"]
	for id in e["backpack"]:
		s["inventory"][id] = s["inventory"].get(id, 0) + e["backpack"][id]
	s["shells"] += e["shells"]
	s["expedition"] = {}
	return _next_day(s)

## Morir: se pierde lo que se llevaba (mochila y cartuchos), no la granja ni el dinero.
static func finish_dead(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	if not is_active(s):
		return s
	s["expedition"] = {}
	s["shells"] = maxi(s["shells"], MIN_SHELLS_AFTER_DEATH)
	return _next_day(s)

static func _next_day(s: Dictionary) -> Dictionary:
	s["day"] += 1
	var plots: Array = s["plots"]
	for i in plots.size():
		plots[i] = CropLogic.advance_day(plots[i])
	return s
