extends RefCounted
## La cuadricula de parcelas: una por baldosa de 2 x 2 m. Empiezas con un bloque central
## y compras las vecinas hacia cualquier lado; cuanto mas lejos del centro, mas caras.

const COLS := 14
const ROWS := 10
const CORE := Rect2i(4, 3, 6, 4)

static func index(gx: int, gy: int) -> int:
	return gy * COLS + gx

static func cell(i: int) -> Vector2i:
	return Vector2i(i % COLS, i / COLS)

static func in_bounds(gx: int, gy: int) -> bool:
	return gx >= 0 and gy >= 0 and gx < COLS and gy < ROWS

static func core_indices() -> Array:
	var out: Array = []
	for y in range(CORE.position.y, CORE.end.y):
		for x in range(CORE.position.x, CORE.end.x):
			out.append(index(x, y))
	return out

## Donde estaba la parcela i del formato antiguo (6 x 4) dentro de la cuadricula nueva.
static func legacy_index(i: int) -> int:
	return index(CORE.position.x + i % CORE.size.x, CORE.position.y + i / CORE.size.x)

static func center_dist(gx: int, gy: int) -> float:
	var c := Vector2(CORE.position.x + CORE.size.x / 2.0, CORE.position.y + CORE.size.y / 2.0)
	return (Vector2(gx + 0.5, gy + 0.5) - c).length()

static func price(gx: int, gy: int) -> int:
	var d := center_dist(gx, gy)
	return int(round(8.0 + 3.0 * d * d))

static func touches_owned(owned: Array, gx: int, gy: int) -> bool:
	for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var nx: int = gx + o.x
		var ny: int = gy + o.y
		if in_bounds(nx, ny) and index(nx, ny) in owned:
			return true
	return false

## Intenta comprar la baldosa (gx, gy). `blocked` indica que hay un edificio u obstaculo encima.
static func buy(state: Dictionary, gx: int, gy: int, blocked := false) -> Dictionary:
	var s := state.duplicate(true)
	if not in_bounds(gx, gy) or index(gx, gy) in s["owned"]:
		return {"state": s, "message": ""}
	if blocked:
		return {"state": s, "message": "Hay algo encima"}
	if not touches_owned(s["owned"], gx, gy):
		return {"state": s, "message": "Compra al lado de tu tierra"}
	var p := price(gx, gy)
	if s["money"] < p:
		return {"state": s, "message": "Te faltan monedas"}
	s["money"] -= p
	s["owned"].append(index(gx, gy))
	return {"state": s, "message": "Parcela comprada"}
