extends RefCounted
## Pesca al estilo Stardew: espera la picada, pulsa a tiempo y mantén el boton para que la barra
## verde siga al pez; cuando la barra se llena, lo pescas. Logica pura (el azar entra como parametro).

## id -> {name (en items.json), weight (probabilidad relativa), difficulty (0..1)}
const FISH := {
	"carp": {"weight": 50, "difficulty": 0.25},
	"trout": {"weight": 30, "difficulty": 0.45},
	"catfish": {"weight": 15, "difficulty": 0.7},
	"golden_fish": {"weight": 5, "difficulty": 0.95},
}
const BAR_SIZE := 0.26
const LIFT := 2.4
const GRAVITY := 1.8
const BOUNCE := 0.35

static func wait_time(r: float) -> float:
	return 1.5 + clampf(r, 0.0, 1.0) * 3.5

## Elige el pez segun r en [0, 1): los comunes salen mas.
static func choose(r: float) -> String:
	var total := 0.0
	for id in FISH:
		total += FISH[id]["weight"]
	var acc := 0.0
	for id in FISH:
		acc += FISH[id]["weight"]
		if r * total < acc:
			return id
	return FISH.keys()[-1]

static func start(difficulty: float) -> Dictionary:
	return {"bar": 0.2, "bar_v": 0.0, "fish": 0.5, "fish_target": 0.5, "fish_t": 0.0,
		"progress": 0.3, "difficulty": clampf(difficulty, 0.0, 1.0)}

## Un paso de tiempo. `r` es un numero al azar en [0, 1) para elegir el proximo destino del pez.
static func step(g: Dictionary, delta: float, holding: bool, r: float) -> Dictionary:
	var o := g.duplicate()
	var v: float = o["bar_v"] + (LIFT if holding else -GRAVITY) * delta
	v = clampf(v, -1.6, 1.6)
	var b: float = o["bar"] + v * delta
	if b < 0.0:
		b = 0.0
		v = -v * BOUNCE
	elif b > 1.0:
		b = 1.0
		v = -v * BOUNCE
	o["bar"] = b
	o["bar_v"] = v
	var d: float = o["difficulty"]
	o["fish_t"] = o["fish_t"] - delta
	if o["fish_t"] <= 0.0:
		o["fish_target"] = clampf(r, 0.0, 1.0)
		o["fish_t"] = lerpf(1.6, 0.6, d)
	o["fish"] = move_toward(o["fish"], o["fish_target"], lerpf(0.25, 0.9, d) * delta)
	var on: bool = absf(o["fish"] - o["bar"]) <= BAR_SIZE / 2.0
	o["progress"] = clampf(o["progress"] + (0.22 if on else -0.14) * delta, 0.0, 1.0)
	return o

static func result(g: Dictionary) -> String:
	if g["progress"] >= 1.0:
		return "won"
	if g["progress"] <= 0.0:
		return "lost"
	return "playing"
