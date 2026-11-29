extends RefCounted
## Acceso estatico a los datos JSON de data/. Se cargan una sola vez.

static var _cache: Dictionary = {}

static func _load(name: String) -> Dictionary:
	if _cache.has(name):
		return _cache[name]
	var f := FileAccess.open("res://data/%s.json" % name, FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	_cache[name] = data if data is Dictionary else {}
	return _cache[name]

static func crops() -> Dictionary:
	return _load("crops")

static func enemies() -> Dictionary:
	return _load("enemies")

static func biomes() -> Dictionary:
	return _load("biomes")

static func get_crop(id: String) -> Dictionary:
	return crops().get(id, {})
