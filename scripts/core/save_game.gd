extends RefCounted
## Serializacion del estado de la partida. Sin dependencias de escena.

const PLOT_COUNT := 24

static func empty_plot() -> Dictionary:
	return {"state": "empty", "crop": "", "age": 0, "watered": false}

static func default_state() -> Dictionary:
	var plots: Array = []
	for i in PLOT_COUNT:
		plots.append(empty_plot())
	return {
		"day": 1,
		"money": 0,
		"seeds": {"carrot": 3},
		"plots": plots,
		"inventory": {},
		"shotgun_level": 1,
		"expedition": {},
	}

static func serialize(state: Dictionary) -> String:
	return JSON.stringify(state)

static func parse(text: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return default_state()
	var data: Dictionary = json.data
	var merged := default_state()
	var loaded: Dictionary = _normalize(data)
	for k in loaded:
		merged[k] = loaded[k]
	return merged

## JSON devuelve todos los numeros como float; los enteros vuelven a int.
static func _normalize(v: Variant) -> Variant:
	if v is float and v == floorf(v):
		return int(v)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = _normalize(v[k])
		return out
	if v is Array:
		var arr := []
		for e in v:
			arr.append(_normalize(e))
		return arr
	return v

## Escribe a un archivo temporal y lo renombra, para no dejar un guardado a medias.
static func write_file(path: String, state: Dictionary) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(serialize(state))
	f.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) == OK

static func read_file(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return default_state()
	return parse(f.get_as_text())
