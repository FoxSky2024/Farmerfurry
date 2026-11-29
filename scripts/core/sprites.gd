extends RefCounted
## Carga de sprites por nombre desde assets/sprites/ (con cache).

static var _cache: Dictionary = {}

static func tex(sprite_name: String) -> Texture2D:
	if not _cache.has(sprite_name):
		_cache[sprite_name] = load("res://assets/sprites/%s.png" % sprite_name)
	return _cache[sprite_name]
