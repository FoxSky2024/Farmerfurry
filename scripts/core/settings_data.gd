extends RefCounted
## Ajustes del juego (CRT, graficos, shaders y botones tactiles). Logica pura: sin nodos ni disco.

const SCREEN := Vector2(1280, 720)
const BUTTON_SCALE_MIN := 0.6
const BUTTON_SCALE_MAX := 1.6

## Botones tactiles: nombre -> [centro por defecto, radio, icono].
const BUTTONS := {
	"interact": [Vector2(1192, 640), 44.0, "hand"],
	"shoot": [Vector2(1192, 548), 44.0, "fire"],
	"lamp": [Vector2(1098, 548), 40.0, "lantern"],
	"equip": [Vector2(1098, 640), 40.0, "gun"],
	"inventory": [Vector2(1145, 458), 36.0, "bag"],
	"parry": [Vector2(1004, 600), 40.0, "shield"],
}

## [minimo, maximo, paso] de cada valor numerico.
const RANGES := {
	"crt_curvature": [0.0, 0.2, 0.01],
	"crt_scanlines": [0.0, 0.4, 0.02],
	"crt_mask": [0.0, 0.3, 0.02],
	"crt_noise": [0.0, 0.12, 0.005],
	"crt_aberration": [0.0, 4.0, 0.2],
	"crt_vignette": [0.0, 0.8, 0.05],
	"resolution_shrink": [1, 4, 1],
	"particles": [0, 2, 1],
	"fog": [0.5, 1.5, 0.1],
	"fx_strength": [0.2, 1.0, 0.1],
}

static func defaults() -> Dictionary:
	return {
		"crt": true,
		"crt_curvature": 0.09,
		"crt_scanlines": 0.16,
		"crt_mask": 0.10,
		"crt_noise": 0.045,
		"crt_aberration": 1.6,
		"crt_vignette": 0.38,
		"resolution_shrink": 3,
		"shadows": true,
		"particles": 2,
		"fog": 1.0,
		"bloom": false,
		"tilt_shift": false,
		"outline": false,
		"fx_strength": 0.6,
		"buttons": {},
	}

static func _clamp(key: String, v):
	var r: Array = RANGES[key]
	if typeof(r[0]) == TYPE_INT:
		return clampi(int(v), r[0], r[1])
	return snappedf(clampf(float(v), r[0], r[1]), r[2] / 10.0)

## Mezcla lo cargado con los valores por defecto: ignora claves desconocidas y limita los rangos.
static func merge(loaded: Dictionary) -> Dictionary:
	var s := defaults()
	for k in loaded:
		if not s.has(k):
			continue
		if k == "buttons":
			if typeof(loaded[k]) == TYPE_DICTIONARY:
				s["buttons"] = loaded[k].duplicate(true)
		elif RANGES.has(k):
			s[k] = _clamp(k, loaded[k])
		elif typeof(loaded[k]) == TYPE_BOOL:
			s[k] = loaded[k]
	return s

static func step(s: Dictionary, key: String, dir: int) -> Dictionary:
	var out := s.duplicate(true)
	var r: Array = RANGES[key]
	out[key] = _clamp(key, out[key] + dir * r[2])
	return out

static func toggle(s: Dictionary, key: String) -> Dictionary:
	var out := s.duplicate(true)
	out[key] = not out[key]
	return out

static func button_center(s: Dictionary, name: String, default: Vector2) -> Vector2:
	var b: Dictionary = s["buttons"].get(name, {})
	if b.has("x") and b.has("y"):
		return Vector2(b["x"], b["y"])
	return default

static func button_scale(s: Dictionary, name: String) -> float:
	return float(s["buttons"].get(name, {}).get("scale", 1.0))

static func move_button(s: Dictionary, name: String, pos: Vector2) -> Dictionary:
	var out := s.duplicate(true)
	var b: Dictionary = out["buttons"].get(name, {})
	b["x"] = clampf(pos.x, 0.0, SCREEN.x)
	b["y"] = clampf(pos.y, 0.0, SCREEN.y)
	out["buttons"][name] = b
	return out

static func set_button_scale(s: Dictionary, name: String, scale: float) -> Dictionary:
	var out := s.duplicate(true)
	var b: Dictionary = out["buttons"].get(name, {})
	b["scale"] = clampf(scale, BUTTON_SCALE_MIN, BUTTON_SCALE_MAX)
	out["buttons"][name] = b
	return out

static func reset_buttons(s: Dictionary) -> Dictionary:
	var out := s.duplicate(true)
	out["buttons"] = {}
	return out
