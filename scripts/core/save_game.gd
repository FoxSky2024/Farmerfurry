extends RefCounted
## Serializacion del estado de la partida. Sin dependencias de escena.

const GameData = preload("res://scripts/core/game_data.gd")

const PLOT_COUNT := 24

static func empty_plot() -> Dictionary:
	return {"state": "empty", "crop": "", "age": 0, "watered": false}

## La granja empieza con trigo ya maduro en todas las parcelas.
static func wheat_plot() -> Dictionary:
	return {"state": "ready", "crop": "wheat", "age": 3, "watered": false}

static func default_state() -> Dictionary:
	var plots: Array = []
	for i in PLOT_COUNT:
		plots.append(wheat_plot())
	return {
		"day": 1,
		"clock": 0.3,
		"lamps": [[26.4, 9.2], [7.2, 3.4]],
		"money": 0,
		"seeds": {"wheat": 2, "carrot": 3},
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
	var loaded: Dictionary = GameData.normalize_numbers(data)
	for k in loaded:
		merged[k] = loaded[k]
	# Guardados de la version 2D: los cartuchos ya no existen.
	merged.erase("shells")
	if merged["expedition"] is Dictionary:
		merged["expedition"].erase("shells")
	return merged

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
