extends RefCounted
## Crecimiento de la granja con el paso del tiempo: lluvia y abejas.

const CropLogic = preload("res://scripts/farm/crop_logic.gd")

const HIVE_RADIUS := 7.0
const BEE_BONUS := 0.5       # cada panal cercano suma +50 % de velocidad
const MAX_BEE_SPEED := 2.0

## Velocidad de crecimiento en un punto segun los panales que tiene cerca.
static func bee_speed(at: Vector2, hives: Array) -> float:
	var speed := 1.0
	for h in hives:
		if at.distance_to(h) <= HIVE_RADIUS:
			speed += BEE_BONUS
	return minf(speed, MAX_BEE_SPEED)

## Devuelve el estado tras `delta` segundos. `centers[i]` es la posicion (x, z) de la parcela i.
static func tick(state: Dictionary, delta: float, raining: bool, hives: Array, centers: Array) -> Dictionary:
	var s := state.duplicate(true)
	var plots: Array = s["plots"]
	for i in plots.size():
		var p: Dictionary = plots[i]
		if p["state"] != "planted":
			continue
		if raining:
			p = CropLogic.soak(p)
		plots[i] = CropLogic.grow(p, delta, bee_speed(centers[i], hives))
	return s
