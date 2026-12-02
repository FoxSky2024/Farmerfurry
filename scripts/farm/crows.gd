extends RefCounted
## Los cuervos: de vez en cuando bajan a comerse un cultivo ya crecido. Logica pura.

const MIN_DELAY := 60.0
const MAX_DELAY := 130.0

static func next_delay(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(MIN_DELAY, MAX_DELAY)

## Indice de una parcela madura al azar, o -1 si no hay ninguna.
static func pick_target(plots: Array, rng: RandomNumberGenerator) -> int:
	var ripe: Array = []
	for i in plots.size():
		if plots[i]["state"] == "ready":
			ripe.append(i)
	return -1 if ripe.is_empty() else ripe[rng.randi() % ripe.size()]

## El cuervo se come el cultivo: la tierra queda labrada y se pierde la cosecha.
static func eat(state: Dictionary, index: int) -> Dictionary:
	if state["plots"][index]["state"] != "ready":
		return state
	var s := state.duplicate(true)
	s["plots"][index] = {"state": "tilled", "crop": "", "age": 0.0, "watered": false}
	return s
