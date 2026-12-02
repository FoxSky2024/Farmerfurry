extends RefCounted
## Tirar objetos de la mochila al suelo, colocar panales y volver a recogerlos. Logica pura.

const GameData = preload("res://scripts/core/game_data.gd")

## Objetos de la mochila en orden estable.
static func item_list(inv: Dictionary) -> Array:
	var ids := inv.keys()
	ids.sort()
	return ids

## Nombre del icono de pixel de un objeto.
static func icon_for(item: String) -> String:
	if GameData.crops().has(item):
		return item
	return item if item in ["herb", "stone", "wood", "hive"] else "seed"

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
			s["hives"].append([snappedf(pos.x, 0.1), snappedf(pos.y, 0.1)])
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
