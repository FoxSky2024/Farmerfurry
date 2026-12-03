extends RefCounted

const Trip = preload("res://scripts/farm/trip.gd")
## Herramientas de la granja y lo que cada una puede hacer. Logica pura, sin escenas.

const ALL: Array[String] = ["hoe", "sickle", "pickaxe", "axe", "rod"]

const NAMES := {"hoe": "Azada", "sickle": "Hoz", "pickaxe": "Pico", "axe": "Hacha", "rod": "Cana"}

## Recurso -> {tool, hits, item, qty}
const RESOURCES := {
	"grass": {"tool": "sickle", "hits": 1, "item": "herb", "qty": 1},
	"rock": {"tool": "pickaxe", "hits": 3, "item": "stone", "qty": 1},
	"tree": {"tool": "axe", "hits": 4, "item": "wood", "qty": 2},
}

static func works_on(tool: String, kind: String) -> bool:
	return RESOURCES.has(kind) and RESOURCES[kind]["tool"] == tool

static func hits_needed(kind: String) -> int:
	return RESOURCES.get(kind, {}).get("hits", 1)

## Entrega el botin del recurso y recuerda que ya no esta (para que no reaparezca al recargar).
static func harvest(state: Dictionary, id: String, kind: String) -> Dictionary:
	var s := state.duplicate(true)
	var r: Dictionary = RESOURCES.get(kind, {})
	if r.is_empty() or id in s["removed"]:
		return s
	s["removed"].append(id)
	s["inventory"][r["item"]] = s["inventory"].get(r["item"], 0) + r["qty"]
	return s

## Las herramientas viajan en la mochila: si falta alguna (guardados viejos) se anade.
static func ensure_owned(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	for t in ALL:
		s["inventory"][t] = 1
	return s

static func owns(state: Dictionary, tool: String) -> bool:
	return state["inventory"].get(tool, 0) > 0

## La herramienta siguiente (dir = 1) o anterior (-1) de las que llevas en la mochila.
static func cycle(state: Dictionary, dir: int) -> String:
	var cur: int = ALL.find(state.get("tool", "hoe"))
	for i in range(1, ALL.size() + 1):
		var t: String = ALL[posmod(cur + dir * i, ALL.size())]
		if owns(state, t):
			return t
	return state.get("tool", "hoe")

## Recurso cortado en el bosque: va a la mochila y se apunta en la salida (se pierde si te derriban).
static func harvest_trip(state: Dictionary, kind: String) -> Dictionary:
	var r: Dictionary = RESOURCES.get(kind, {})
	if r.is_empty():
		return state
	return Trip.collect(state, r["item"], r["qty"])
