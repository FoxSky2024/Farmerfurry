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
