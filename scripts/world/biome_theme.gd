extends RefCounted
## Aspecto y contenido de cada bioma, a partir de data/biomes.json.

const GameData = preload("res://scripts/core/game_data.gd")

static func for_biome(id: String) -> Dictionary:
	var all := GameData.biomes()
	var d: Dictionary = all.get(id, all["meadow"])
	return {
		"name": d["name"],
		"tint": Color(d["tint"]),
		"overlay": Color(d["overlay"]),
		"particle": d["particle"],
		"enemies": d["enemies"],
		"resources": d["resources"],
	}
