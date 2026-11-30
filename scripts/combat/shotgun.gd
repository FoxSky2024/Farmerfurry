extends RefCounted
## Reglas de la escopeta: abanico de perdigones, municion, recarga y apuntado asistido.

const CAPACITY := 4
const SPREAD_DEG := 30.0
const AIM_CONE_DEG := 60.0
const AIM_RANGE := 220.0

static func pellets_for_level(level: int) -> int:
	return 4 + 2 * level

static func pellet_directions(aim: Vector2, count: int, spread_deg: float, rng: RandomNumberGenerator) -> Array[Vector2]:
	var base := aim.normalized() if aim.length() > 0.0 else Vector2.RIGHT
	var out: Array[Vector2] = []
	for i in count:
		var angle := deg_to_rad(rng.randf_range(-spread_deg / 2.0, spread_deg / 2.0))
		out.append(base.rotated(angle))
	return out

static func try_fire(ammo: int) -> Dictionary:
	if ammo <= 0:
		return {"fired": false, "ammo": 0}
	return {"fired": true, "ammo": ammo - 1}

static func reload_ammo(ammo: int, reserve: int, capacity: int) -> Dictionary:
	var take := mini(reserve, maxi(capacity - ammo, 0))
	return {"ammo": ammo + take, "reserve": reserve - take}

## Si hay un enemigo cerca de la linea de punteria, apunta hacia el mas cercano.
static func aim_assist(origin: Vector2, aim: Vector2, enemies: Array[Vector2], cone_deg: float, max_range: float) -> Vector2:
	if aim.length() == 0.0:
		return aim
	var best := aim
	var best_d := INF
	for p in enemies:
		var to := p - origin
		var d := to.length()
		if d > max_range or d == 0.0 or d >= best_d:
			continue
		if absf(rad_to_deg(aim.angle_to(to))) <= cone_deg / 2.0:
			best_d = d
			best = to.normalized()
	return best
