extends RefCounted
## Mochila de la expedicion: capacidad limitada; lo que no cabe se queda en el suelo.

var capacity := 12
var items: Dictionary = {}

func total() -> int:
	var n := 0
	for id in items:
		n += items[id]
	return n

## Devuelve cuantas unidades NO cupieron.
func add(item: String, qty: int) -> int:
	var take := mini(qty, capacity - total())
	if take > 0:
		items[item] = items.get(item, 0) + take
	return qty - take

func clear() -> void:
	items = {}

func to_dict() -> Dictionary:
	return items.duplicate(true)

static func from_dict(d: Dictionary) -> RefCounted:
	var b: RefCounted = load("res://scripts/run/backpack.gd").new()
	b.items = d.duplicate(true)
	return b
