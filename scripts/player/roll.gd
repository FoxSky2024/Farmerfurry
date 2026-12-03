extends RefCounted
## El rodar para esquivar (como en Forager): un impulso corto, con un instante de invulnerabilidad.

const DURATION := 0.42
const COOLDOWN := 0.9
const I_FRAMES := 0.3
const SPEED := 11.0

static func can_roll(cooldown_left: float, roll_left: float) -> bool:
	return cooldown_left <= 0.0 and roll_left <= 0.0

## `elapsed` = segundos desde que empezo el rodar.
static func invulnerable(elapsed: float) -> bool:
	return elapsed > 0.0 and elapsed < I_FRAMES

static func speed_at(elapsed: float) -> float:
	if elapsed <= 0.0 or elapsed >= DURATION:
		return 0.0
	return SPEED * (1.0 - 0.6 * elapsed / DURATION)

static func direction(move: Vector2, facing: Vector2) -> Vector2:
	if move.length() > 0.1:
		return move.normalized()
	return facing.normalized()
