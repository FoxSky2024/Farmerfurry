extends RefCounted
## Comportamiento basico de enemigos, sin dependencias de escena.

static func step(pos: Vector2, target: Vector2, speed: float, delta: float) -> Vector2:
	var to := target - pos
	var dist := to.length()
	var travel := speed * delta
	if dist <= travel:
		return target
	return pos + to / dist * travel

static func choose_state(distance: float, aggro_range: float, hurt_time: float) -> String:
	if hurt_time > 0.0:
		return "hurt"
	return "chase" if distance <= aggro_range else "idle"

const AGGRO_RANGE := 18.0
const LUNGE_MIN := 1.5
const LUNGE_MAX := 7.0
const LUNGE_SPEED := 14.0
const LUNGE_TIME := 0.35

## El salto solo sale con el enfriamiento listo y a media distancia.
static func lunge_ready(dist: float, cooldown: float) -> bool:
	return cooldown <= 0.0 and dist >= LUNGE_MIN and dist <= LUNGE_MAX

static func lunge_velocity(dir: Vector2) -> Vector2:
	return dir * LUNGE_SPEED

## Donde aterriza un salto: sobre el objetivo, pero nunca mas lejos que `max_range`.
static func jump_target(pos: Vector2, target: Vector2, max_range: float) -> Vector2:
	var to := target - pos
	if to.length() <= max_range:
		return target
	return pos + to.normalized() * max_range

## Altura del salto en el instante t (0 a 1): una parabola que llega a `peak` a mitad de camino.
static func jump_height(t: float, peak: float) -> float:
	return 4.0 * peak * t * (1.0 - t)

## Altura maxima del salto: mas alto cuando hay un obstaculo que saltar.
static func jump_peak(blocked: bool) -> float:
	return 2.6 if blocked else 1.7
