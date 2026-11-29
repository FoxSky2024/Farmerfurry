extends RefCounted
## Acceso estatico a los datos JSON de data/. Se cargan una sola vez.

static var _cache: Dictionary = {}

static func _load(name: String) -> Dictionary:
	if _cache.has(name):
		return _cache[name]
	var f := FileAccess.open("res://data/%s.json" % name, FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	_cache[name] = normalize_numbers(data) if data is Dictionary else {}
	return _cache[name]

static func crops() -> Dictionary:
	return _load("crops")

static func enemies() -> Dictionary:
	return _load("enemies")

static func biomes() -> Dictionary:
	return _load("biomes")

static func items() -> Dictionary:
	return _load("items")

static func get_crop(id: String) -> Dictionary:
	return crops().get(id, {})

## JSON devuelve todos los numeros como float; los enteros vuelven a int.
static func normalize_numbers(v: Variant) -> Variant:
	if v is float and v == floorf(v):
		return int(v)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = normalize_numbers(v[k])
		return out
	if v is Array:
		var arr := []
		for e in v:
			arr.append(normalize_numbers(e))
		return arr
	return v
