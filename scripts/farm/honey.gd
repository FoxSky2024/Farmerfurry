extends RefCounted
## La miel de los panales. Cada panal es [x, z, relleno]; el relleno va de 0 a 1.
## (Los panales de partidas viejas sin tercer valor empiezan vacios.)

const SECONDS_PER_JAR := 90.0
const RAIN_FACTOR := 0.5

static func fill_of(hive: Array) -> float:
	return clampf(float(hive[2]), 0.0, 1.0) if hive.size() > 2 else 0.0

static func tick(state: Dictionary, delta: float, raining: bool) -> Dictionary:
	var s := state.duplicate(true)
	var rate := delta / SECONDS_PER_JAR * (RAIN_FACTOR if raining else 1.0)
	for h in s["hives"]:
		var f := minf(fill_of(h) + rate, 1.0)
		if h.size() > 2:
			h[2] = f
		else:
			h.append(f)
	return s

static func ready(state: Dictionary, index: int) -> bool:
	return index >= 0 and index < state["hives"].size() and fill_of(state["hives"][index]) >= 1.0

## Un frasco de miel a la mochila; solo si el panal esta lleno.
static func collect(state: Dictionary, index: int) -> Dictionary:
	if not ready(state, index):
		return state
	var s := state.duplicate(true)
	s["hives"][index][2] = 0.0
	s["inventory"]["honey"] = s["inventory"].get("honey", 0) + 1
	return s
