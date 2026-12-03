extends RefCounted
## El parry: pulsa el boton casi a la vez que vas a recibir un golpe y el dano se anula. Si sale bien
## ganas una bala azul que hace mas dano. Logica pura (tiempos y municion azul).

const WINDOW := 0.25      # segundos que dura la ventana tras pulsar
const COOLDOWN := 0.8     # espera antes de poder volver a intentarlo
const MAX_BLUE := 2
const BLUE_DAMAGE := 3

static func active(window_left: float) -> bool:
	return window_left > 0.0

static func can_start(cooldown_left: float, window_left: float) -> bool:
	return cooldown_left <= 0.0 and window_left <= 0.0

static func add_blue(count: int) -> int:
	return mini(count + 1, MAX_BLUE)

## Gasta una bala azul si hay. Devuelve {used, left}.
static func use_blue(count: int) -> Dictionary:
	if count <= 0:
		return {"used": false, "left": 0}
	return {"used": true, "left": count - 1}

## Las balas azules son independientes: disparar una no gasta municion normal ni exige recargar.
static func spends_normal_ammo(blue_count: int) -> bool:
	return blue_count <= 0

static func damage_for(blue: bool) -> int:
	return BLUE_DAMAGE if blue else 1
