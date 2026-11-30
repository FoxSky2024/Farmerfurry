extends "res://tests/test_base.gd"

const BiomeTheme = preload("res://scripts/world/biome_theme.gd")
const WeatherPresets = preload("res://scripts/fx/weather_presets.gd")
const GameData = preload("res://scripts/core/game_data.gd")

const BIOMES := ["meadow", "swamp", "desert", "snow", "volcano"]

func test_every_biome_has_enemies_and_resources() -> void:
	for id in BIOMES:
		var t := BiomeTheme.for_biome(id)
		assert_eq(t["enemies"].size(), 3, "3 enemigos en " + id)
		assert_eq(t["resources"].size(), 2, "2 recursos en " + id)

func test_every_referenced_enemy_exists_in_data() -> void:
	for id in BIOMES:
		for e in BiomeTheme.for_biome(id)["enemies"]:
			assert_true(GameData.enemies().has(e), "enemigo %s de %s no existe" % [e, id])

func test_every_referenced_resource_exists_in_items() -> void:
	for id in BIOMES:
		for r in BiomeTheme.for_biome(id)["resources"]:
			assert_true(GameData.items().has(r), "recurso %s de %s no existe" % [r, id])

func test_every_enemy_has_a_sprite() -> void:
	for e in GameData.enemies():
		assert_true(FileAccess.file_exists("res://assets/sprites/enemy_%s.png" % e), "sin sprite " + e)

func test_unknown_biome_falls_back_to_meadow() -> void:
	assert_eq(BiomeTheme.for_biome("atlantis")["name"], "Pradera", "plan b")

func test_theme_colors_are_colors() -> void:
	for id in BIOMES:
		var t := BiomeTheme.for_biome(id)
		assert_true(t["tint"] is Color, "tinte de " + id)
		assert_true(t["overlay"] is Color, "capa de " + id)

func test_every_particle_kind_has_a_preset() -> void:
	for id in BIOMES:
		var kind: String = BiomeTheme.for_biome(id)["particle"]
		if kind != "none":
			assert_true(not WeatherPresets.for_particle(kind).is_empty(), "sin preset para " + kind)

func test_none_and_unknown_particle_have_no_preset() -> void:
	assert_eq(WeatherPresets.for_particle("none"), {}, "none")
	assert_eq(WeatherPresets.for_particle("lava"), {}, "desconocida")

func test_volcano_has_embers_in_addition_to_ash() -> void:
	assert_true(WeatherPresets.for_particle("ash").has("embers"), "brasas")
