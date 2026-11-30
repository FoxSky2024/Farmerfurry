extends RefCounted
## Sacudida de camara: vector de longitud <= intensidad que se apaga hasta la duracion.

static func offset(t: float, intensity: float, duration: float) -> Vector2:
	if duration <= 0.0 or t >= duration:
		return Vector2.ZERO
	var falloff := 1.0 - t / duration
	var a := t * 97.0
	return Vector2(cos(a), sin(a)) * intensity * falloff
