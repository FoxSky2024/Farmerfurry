extends RefCounted

const DayCycle = preload("res://scripts/world/day_cycle.gd")
const PlotGrid = preload("res://scripts/farm/plot_grid.gd")
## Serializacion del estado de la partida. Sin dependencias de escena.

const Tools = preload("res://scripts/farm/tools.gd")
const GameData = preload("res://scripts/core/game_data.gd")

const PLOT_COUNT := 140

static func empty_plot() -> Dictionary:
	return {"state": "empty", "crop": "", "age": 0, "watered": false}

static func default_state() -> Dictionary:
	var plots: Array = []
	for i in PLOT_COUNT:
		plots.append(empty_plot())
	return {
		"day": 1,
		"clock": DayCycle.clock_at(0.0),
		"time": 0,
		"tool": "hoe",
		"removed": [],
		"trip": {},
		"hives": [],
		"storage": {},
		"drops": [],
		"next_id": 0,
		"money": 0,
		"seeds": {"wheat": 2, "carrot": 3},
		"plots": plots,
		"owned": PlotGrid.core_indices(),
		"inventory": {"hoe": 1, "sickle": 1, "pickaxe": 1, "axe": 1, "rod": 1},
		"shotgun_level": 1,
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
	merged.erase("expedition")
	merged.erase("lamps")   # los faroles se quitaron
	merged["clock"] = DayCycle.clock_at(float(merged.get("time", 0.0)))
	merged["trip"] = {}
	merged = Tools.ensure_owned(merged)
	# Guardados con 24 parcelas: pasan al bloque central de la cuadricula nueva.
	if merged["plots"].size() == 24:
		var grown: Array = default_state()["plots"]
		for i in 24:
			grown[PlotGrid.legacy_index(i)] = merged["plots"][i]
		merged["plots"] = grown
		merged["owned"] = PlotGrid.core_indices()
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
