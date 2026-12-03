extends RefCounted
## Almacén del granero: guarda recursos fuera de la mochila. Lógica pura sobre el estado.

const Placement = preload("res://scripts/farm/placement.gd")

static func _count(dict: Dictionary, id: String) -> int:
	return int(dict.get(id, 0))

## Pasa hasta `qty` unidades de la mochila al granero. Las herramientas no se guardan.
static func deposit(state: Dictionary, id: String, qty: int) -> Dictionary:
	var s := state.duplicate(true)
	var n := mini(qty, _count(s["inventory"], id))
	if n <= 0 or not Placement.droppable(id):
		return s
	_move(s["inventory"], s["storage"], id, n)
	return s

static func deposit_all(state: Dictionary) -> Dictionary:
	var s := state.duplicate(true)
	for id in s["inventory"].keys():
		s = deposit(s, id, _count(s["inventory"], id))
	return s

static func withdraw(state: Dictionary, id: String, qty: int) -> Dictionary:
	var s := state.duplicate(true)
	var n := mini(qty, _count(s["storage"], id))
	if n > 0:
		_move(s["storage"], s["inventory"], id, n)
	return s

static func _move(from: Dictionary, to: Dictionary, id: String, n: int) -> void:
	from[id] = _count(from, id) - n
	if from[id] <= 0:
		from.erase(id)
	to[id] = _count(to, id) + n
