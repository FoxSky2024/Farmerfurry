extends RefCounted
## Ajustes de las particulas de clima. Coordenadas de pantalla (1280x720 base).
## "from": punto central de emision, "extents": mitad del rectangulo de emision.

static func for_particle(kind: String) -> Dictionary:
	match kind:
		"snow":
			return {"amount": 140, "lifetime": 7.0, "from": Vector2(640, -20), "extents": Vector2(700, 4),
				"direction": Vector2(0.15, 1), "spread": 12.0, "speed": Vector2(25, 55),
				"scale": Vector2(1.5, 3.2), "color": Color("f4f8ff")}
		"rain":
			return {"amount": 200, "lifetime": 1.2, "from": Vector2(640, -20), "extents": Vector2(720, 4),
				"direction": Vector2(-0.2, 1), "spread": 3.0, "speed": Vector2(520, 640),
				"scale": Vector2(1.0, 1.0), "color": Color("aac8ffaa"), "streak": true}
		"sand":
			return {"amount": 120, "lifetime": 2.4, "from": Vector2(-20, 360), "extents": Vector2(4, 400),
				"direction": Vector2(1, 0.15), "spread": 10.0, "speed": Vector2(280, 420),
				"scale": Vector2(1.5, 2.5), "color": Color("d8c27a")}
		"spores":
			return {"amount": 40, "lifetime": 6.0, "from": Vector2(640, 740), "extents": Vector2(700, 4),
				"direction": Vector2(0, -1), "spread": 30.0, "speed": Vector2(8, 22),
				"scale": Vector2(1.5, 3.0), "color": Color("9be08aaa")}
		"ash":
			return {"amount": 90, "lifetime": 7.0, "from": Vector2(640, -20), "extents": Vector2(700, 4),
				"direction": Vector2(0.2, 1), "spread": 14.0, "speed": Vector2(20, 45),
				"scale": Vector2(1.5, 3.5), "color": Color("5a5560dd"),
				"embers": {"amount": 30, "lifetime": 3.0, "from": Vector2(640, 740), "extents": Vector2(700, 4),
					"direction": Vector2(0, -1), "spread": 25.0, "speed": Vector2(20, 60),
					"scale": Vector2(1.5, 2.5), "color": Color("e08a3c")}}
	return {}
