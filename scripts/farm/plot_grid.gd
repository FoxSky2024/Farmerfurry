extends RefCounted
## La cuadricula de parcelas: una por baldosa de 2 x 2 m. El campo es el bloque central (CORE).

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
