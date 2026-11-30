extends RefCounted
## Destello al recibir un golpe: color de modulacion segun el tiempo restante.

static func modulate_for(remaining: float, duration: float) -> Color:
	if remaining <= 0.0 or duration <= 0.0:
		return Color.WHITE
	var k := clampf(remaining / duration, 0.0, 1.0)
	var v := 1.0 + 2.0 * k
	return Color(v, v, v)
