extends RefCounted
## Alrededores de la granja (el mundo abierto fuera de la valla). Determinista: la misma semilla da
## el mismo mundo. Devuelve posiciones (x, z en metros) de arboles, rocas, cesped, arbustos, troncos,
## estanques (Rect2) y slimes. Nada cae dentro de la granja, en las puertas ni en el agua.

const BOUNDS := Rect2(-50.0, -36.0, 128.0, 112.0)
## La granja con su valla.
const FARM := Rect2(0.0, 0.0, 28.0, 20.0)
const POND_COUNT := 5

## Pasillos libres delante de las puertas de la valla.
static func corridors() -> Array[Rect2]:
	return [
		Rect2(3.6, 19.0, 5.2, 11.0),    # sur (puerta original)
		Rect2(19.6, -11.0, 5.2, 12.0),  # norte
		Rect2(27.0, 9.6, 12.0, 5.2),    # este
		Rect2(-11.0, 7.6, 12.0, 5.2),   # oeste
	]

static func _blocked(p: Vector2, ponds: Array, pond_pad: float, farm_pad: float) -> bool:
	if FARM.grow(farm_pad).has_point(p):
		return true
	for c in corridors():
		if c.has_point(p):
			return true
	for r in ponds:
		if r.grow(pond_pad).has_point(p):
			return true
	return false

## Puntos al azar con separacion minima `gap` entre si.
static func _scatter(rng: RandomNumberGenerator, count: int, gap: float, ponds: Array, pond_pad: float, farm_pad: float) -> Array:
	var out: Array = []
	var cell := gap
	var grid := {}
	var tries := 0
	while out.size() < count and tries < count * 30:
		tries += 1
		var p := Vector2(rng.randf_range(BOUNDS.position.x, BOUNDS.end.x), rng.randf_range(BOUNDS.position.y, BOUNDS.end.y))
		if _blocked(p, ponds, pond_pad, farm_pad):
			continue
		var key := Vector2i(int(floor(p.x / cell)), int(floor(p.y / cell)))
		var ok := true
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for q in grid.get(Vector2i(key.x + dx, key.y + dz), []):
					if q.distance_to(p) < gap:
						ok = false
		if not ok:
			continue
		out.append(p)
		if not grid.has(key):
			grid[key] = []
		grid[key].append(p)
	return out

static func _items(rng: RandomNumberGenerator, pts: Array, smin: float, smax: float) -> Array:
	var out: Array = []
	for p in pts:
		out.append({"x": p.x, "z": p.y, "s": rng.randf_range(smin, smax), "yaw": rng.randf() * TAU})
	return out

static func generate(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var ponds: Array = []
	var tries := 0
	while ponds.size() < POND_COUNT and tries < 400:
		tries += 1
		var size := Vector2(rng.randf_range(7.0, 11.0), rng.randf_range(5.0, 8.0))
		var pos := Vector2(rng.randf_range(BOUNDS.position.x + 4.0, BOUNDS.end.x - size.x - 4.0), rng.randf_range(BOUNDS.position.y + 4.0, BOUNDS.end.y - size.y - 4.0))
		var r := Rect2(pos, size)
		if FARM.grow(8.0).intersects(r):
			continue
		var ok := true
		for c in corridors():
			if c.grow(2.0).intersects(r):
				ok = false
		for q in ponds:
			if q.grow(6.0).intersects(r):
				ok = false
		if ok:
			ponds.append(r)
	var trees := _items(rng, _scatter(rng, 200, 4.6, ponds, 1.2, 1.5), 0.75, 1.1)
	var rocks := _items(rng, _scatter(rng, 130, 4.0, ponds, 1.2, 1.5), 0.8, 1.5)
	var bushes := _items(rng, _scatter(rng, 140, 2.4, ponds, 1.0, 1.5), 0.8, 1.4)
	var logs := _items(rng, _scatter(rng, 36, 4.0, ponds, 1.2, 1.5), 0.9, 1.3)
	var stumps := _items(rng, _scatter(rng, 36, 4.0, ponds, 1.2, 1.5), 0.9, 1.3)
	var tufts := _items(rng, _scatter(rng, 900, 1.6, ponds, 0.0, 0.0), 0.9, 1.6)
	var slimes: Array = []
	for p in _scatter(rng, 18, 9.0, ponds, 1.5, 10.0):
		slimes.append(p)
	return {"seed": seed_value, "ponds": ponds, "trees": trees, "rocks": rocks, "bushes": bushes,
		"logs": logs, "stumps": stumps, "tufts": tufts, "slimes": slimes}
