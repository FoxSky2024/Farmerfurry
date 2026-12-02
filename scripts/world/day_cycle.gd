extends RefCounted
## Reloj del mundo. t en [0, 1): 0 = medianoche, 0.25 = amanecer, 0.5 = mediodia, 0.75 = atardecer.
## Todo son funciones puras; la escena solo aplica los valores a luces y niebla.

const DAY_SECONDS := 300.0
const START := 0.30

## Por ahora el juego es un atardecer eterno: el reloj queda fijo con el sol casi en el horizonte.
const SUNSET_CLOCK := 0.745
const SUNSET_AMBIENT := Color(0.95, 0.70, 0.62)
const SUNSET_FOG := Color(1.0, 0.66, 0.42)
const NIGHT_AMBIENT := Color(0.17, 0.18, 0.28)
const DAY_AMBIENT := Color(0.62, 0.64, 0.68)
const NIGHT_FOG := Color(0.02, 0.03, 0.07)
const MOON := Color(0.45, 0.55, 0.95)
const SUN := Color(1.0, 0.97, 0.88)
const DUSK := Color(1.0, 0.55, 0.28)

static func advance(t: float, delta: float) -> float:
	return fposmod(t + delta / DAY_SECONDS, 1.0)

static func sun_height(t: float) -> float:
	return sin((t - 0.25) * TAU)

## 0 de noche cerrada, 1 a pleno dia; el amanecer y el atardecer son rampas suaves.
static func daylight(t: float) -> float:
	return smoothstep(-0.12, 0.30, sun_height(t))

static func is_night(t: float) -> bool:
	return daylight(t) < 0.25

## Cuanto de "hora dorada" hay (sol bajo).
static func dusk_amount(t: float) -> float:
	var h := sun_height(t)
	return clampf(1.0 - absf(h) / 0.35, 0.0, 1.0)

static func ambient(t: float) -> Color:
	return NIGHT_AMBIENT.lerp(DAY_AMBIENT, daylight(t)).lerp(SUNSET_AMBIENT, dusk_amount(t) * 0.85)

static func fog_color(t: float, day_fog: Color) -> Color:
	var c := NIGHT_FOG.lerp(day_fog, daylight(t))
	return c.lerp(SUNSET_FOG, dusk_amount(t) * 0.8)

static func sun_energy(t: float) -> float:
	return lerpf(0.22, 1.15, daylight(t)) + dusk_amount(t) * 0.75

static func sun_color(t: float) -> Color:
	var c := MOON.lerp(SUN, daylight(t))
	return c.lerp(DUSK, dusk_amount(t) * 0.95)

## (cabeceo, giro) en grados para una DirectionalLight3D. El sol sale por -X, a mediodia viene del
## fondo (las sombras caen hacia la camara) y se pone por +X; la luna sigue el mismo giro.
static func sun_angles(t: float) -> Vector2:
	var h := sun_height(t)
	var elev := lerpf(12.0, 66.0, clampf(h, 0.0, 1.0)) if h >= 0.0 else lerpf(12.0, 45.0, clampf(-h, 0.0, 1.0))
	return Vector2(-elev, -90.0 - 360.0 * fposmod(t - 0.25, 1.0))
