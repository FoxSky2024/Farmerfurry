extends RefCounted
## Herramientas de la granja y lo que cada una puede hacer. Logica pura, sin escenas.

const ALL: Array[String] = ["hoe", "sickle", "pickaxe", "axe"]

const NAMES := {"hoe": "Azada", "sickle": "Hoz", "pickaxe": "Pico", "axe": "Hacha"}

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
