extends RefCounted
## Tirar objetos de la mochila al suelo, colocar panales y volver a recogerlos. Logica pura.

const GameData = preload("res://scripts/core/game_data.gd")

## Objetos de la mochila en orden estable.
static func item_list(inv: Dictionary) -> Array:
	var ids := inv.keys()
	ids.sort()
	return ids

## Las herramientas no se tiran ni se venden.
static func droppable(item: String) -> bool:
	return not item in ["hoe", "sickle", "pickaxe", "axe", "rod"]

## Nombre del icono de pixel de un objeto.
static func icon_for(item: String) -> String:
	if GameData.crops().has(item):
		return item
	return item if item in ["herb", "stone", "wood", "hive", "honey", "hoe", "sickle", "pickaxe", "axe", "rod"] else ("fish" if item in ["carp", "trout", "catfish", "golden_fish"] else "seed")

static func _remove(inv: Dictionary, item: String, qty: int) -> bool:
	if inv.get(item, 0) < qty:
		return false
	inv[item] -= qty
	if inv[item] <= 0:
		inv.erase(item)
	return true

## Tira `qty` de `item` en `pos` (x, z). Los panales se colocan en vez de quedar sueltos.
static func drop(state: Dictionary, item: String, qty: int, pos: Vector2) -> Dictionary:
	var s := state.duplicate(true)
	if qty <= 0 or not _remove(s["inventory"], item, qty):
		return state
	if item == "hive":
		for i in qty:
			s["hives"].append([snappedf(pos.x, 0.1), snappedf(pos.y, 0.1), 0.0])
	else:
		s["next_id"] = int(s.get("next_id", 0)) + 1
		s["drops"].append({"id": s["next_id"], "item": item, "qty": qty, "x": snappedf(pos.x, 0.1), "z": snappedf(pos.y, 0.1)})
	return s

static func pickup_drop(state: Dictionary, id: int) -> Dictionary:
	var s := state.duplicate(true)
	for i in s["drops"].size():
		var d: Dictionary = s["drops"][i]
		if d["id"] == id:
			s["inventory"][d["item"]] = s["inventory"].get(d["item"], 0) + d["qty"]
			s["drops"].remove_at(i)
			return s
	return state

static func pickup_hive(state: Dictionary, index: int) -> Dictionary:
	var s := state.duplicate(true)
	if index < 0 or index >= s["hives"].size():
		return state
	s["hives"].remove_at(index)
	s["inventory"]["hive"] = s["inventory"].get("hive", 0) + 1
	return s

const NAMES := {"herb": "Hierba", "stone": "Piedra", "wood": "Madera", "hive": "Panal", "honey": "Miel"}

## Lista de huecos: objetos de la mochila y despues las semillas.
static func entries(state: Dictionary) -> Array:
	var out: Array = []
	for id in item_list(state["inventory"]):
		out.append({"item": id, "seed": "", "count": state["inventory"][id]})
	var seeds: Dictionary = state.get("seeds", {})
	var ids := seeds.keys()
	ids.sort()
	for id in ids:
		if seeds[id] > 0:
			out.append({"item": "", "seed": id, "count": seeds[id]})
	return out

static func label_for(e: Dictionary) -> String:
	if e["seed"] != "":
		return "Semillas de " + String(GameData.get_crop(e["seed"]).get("name", e["seed"]))
	var id: String = e["item"]
	return NAMES.get(id, String(GameData.get_crop(id).get("name", GameData.items().get(id, {}).get("name", id))))

