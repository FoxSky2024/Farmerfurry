extends RefCounted
## Accion del boton "Usar" sobre una parcela: labrar -> sembrar -> regar -> cosechar.
## Devuelve {state: Dictionary (nuevo), message: String}.

const CropLogic = preload("res://scripts/farm/crop_logic.gd")
const GameData = preload("res://scripts/core/game_data.gd")

static func act(state: Dictionary, plot_index: int, crop_id: String, tool: String = "hoe") -> Dictionary:
	var s := state.duplicate(true)
	var plots: Array = s["plots"]
	if plot_index < 0 or plot_index >= plots.size():
		return {"state": s, "message": ""}
	var plot: Dictionary = plots[plot_index]
	match plot["state"]:
		"empty":
			if tool != "hoe":
				return {"state": s, "message": "Necesitas la azada"}
			plots[plot_index] = CropLogic.till(plot)
			return {"state": s, "message": "Tierra labrada"}
		"tilled":
			var crop_name: String = GameData.get_crop(crop_id).get("name", crop_id)
			if s["seeds"].get(crop_id, 0) <= 0:
				return {"state": s, "message": "No te quedan semillas de %s" % crop_name}
			plots[plot_index] = CropLogic.plant(plot, crop_id)
			s["seeds"][crop_id] -= 1
			return {"state": s, "message": "Sembraste %s" % crop_name}
		"planted":
			if plot["watered"]:
				return {"state": s, "message": "Ya está regada"}
			plots[plot_index] = CropLogic.water(plot)
			return {"state": s, "message": "Regada: crece el doble hoy"}
		"ready":
			var harvested: String = plot["crop"]
			plots[plot_index] = CropLogic.harvest(plot)
			s["inventory"][harvested] = s["inventory"].get(harvested, 0) + 1
			return {"state": s, "message": "Cosechaste %s" % GameData.get_crop(harvested).get("name", harvested)}
	return {"state": s, "message": ""}
