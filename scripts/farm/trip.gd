extends RefCounted
## Una salida al bosque. Lo que recoges va directo a tu mochila y se apunta en state["trip"];
## si vuelves vivo te lo quedas, y si te derriban pierdes solo lo que traias de esta salida.

static func begin(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	s["trip"] = {}
	return s

static func collect(state: Dictionary, item: String, qty: int) -> Dictionary:
	var s := state.duplicate(true)
	s["inventory"][item] = s["inventory"].get(item, 0) + qty
	s["trip"][item] = s["trip"].get(item, 0) + qty
	return s

static func finish(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	s["trip"] = {}
	return s

static func die(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	for id in s["trip"]:
		var left: int = s["inventory"].get(id, 0) - s["trip"][id]
		if left > 0:
			s["inventory"][id] = left
		else:
			s["inventory"].erase(id)
	s["trip"] = {}
	return s
