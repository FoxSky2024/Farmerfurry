extends RefCounted
## Reglas de cultivo sobre un diccionario de parcela. Cada funcion devuelve
## una copia nueva y no modifica la original.
## Parcela: {state: "empty"|"tilled"|"planted"|"ready", crop: String, age: int, watered: bool}

const GameData = preload("res://scripts/core/game_data.gd")

## Los cultivos crecen con el tiempo real de juego: 1 "dia" de cultivo = 40 s.
const SECONDS_PER_DAY := 40.0
## Cuanto dura el riego (segundos de juego) antes de secarse.
const WET_SECONDS := 45.0

static func till(plot: Dictionary) -> Dictionary:
	var p := plot.duplicate(true)
	if p["state"] == "empty":
		p["state"] = "tilled"
	return p

static func plant(plot: Dictionary, crop_id: String) -> Dictionary:
	var p := plot.duplicate(true)
	if p["state"] != "tilled" or GameData.get_crop(crop_id).is_empty():
		return p
	p["state"] = "planted"
	p["crop"] = crop_id
	p["age"] = 0.0
	p["watered"] = false
	return p

static func water(plot: Dictionary) -> Dictionary:
	var p := plot.duplicate(true)
	if p["state"] == "planted":
		p["watered"] = true
		p["wet"] = WET_SECONDS
	return p

## La lluvia riega todo lo sembrado.
static func soak(plot: Dictionary) -> Dictionary:
	return water(plot)

## Hace pasar `seconds` de juego. `speed` multiplica el crecimiento (abejas); regada va al doble.
static func grow(plot: Dictionary, seconds: float, speed: float = 1.0) -> Dictionary:
	var p := plot.duplicate(true)
	if p["state"] != "planted":
		return p
	var wet_time: float = minf(seconds, p.get("wet", 0.0)) if p["watered"] else 0.0
	var effective := (seconds + wet_time) * speed
	p["age"] = float(p["age"]) + effective / SECONDS_PER_DAY
	if p["watered"]:
		p["wet"] = p.get("wet", 0.0) - seconds
		if p["wet"] <= 0.0:
			p["watered"] = false
			p["wet"] = 0.0
	var needed: float = GameData.get_crop(p["crop"]).get("grow_days", 1)
	if p["age"] >= needed:
		p["age"] = needed
		p["state"] = "ready"
		p["watered"] = false
	return p

## Devuelve la parcela lista para volver a sembrar. El llamador lee
## plot["crop"] antes de cosechar para saber que se llevo.
static func harvest(plot: Dictionary) -> Dictionary:
	var p := plot.duplicate(true)
	if p["state"] != "ready":
		return p
	p["state"] = "tilled"
	p["crop"] = ""
	p["age"] = 0.0
	p["watered"] = false
	return p

static func sell_value(crop_id: String, qty: int) -> int:
	return GameData.get_crop(crop_id).get("sell_price", 0) * qty

## Etapa visual: -1 sin cultivo, 0..2 creciendo, 3 lista para cosechar.
static func stage(plot: Dictionary) -> int:
	if plot["state"] == "ready":
		return 3
	if plot["state"] != "planted":
		return -1
	var needed: float = GameData.get_crop(plot["crop"]).get("grow_days", 1)
	return mini(2, int(floor(float(plot["age"]) * 3.0 / needed)))
