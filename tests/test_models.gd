extends "res://tests/test_base.gd"

const Models = preload("res://scripts/gfx/models.gd")
const GameData = preload("res://scripts/core/game_data.gd")

func _check(lp, label: String, max_tris: int = 300) -> void:
	assert_true(lp != null, label + " existe")
	if lp == null:
		return
	assert_true(lp.triangle_count() > 0, label + " tiene triangulos")
	assert_true(lp.triangle_count() <= max_tris, label + " <= %d tris (%d)" % [max_tris, lp.triangle_count()])

func test_cat() -> void:
	var cat = Models.cat()
	_check(cat, "gato")
	var h: float = cat.bounds().size.y
	assert_true(h >= 1.2 and h <= 2.2, "altura del gato %.2f" % h)

func test_every_enemy_has_a_model() -> void:
	for id in GameData.enemies():
		_check(Models.enemy(id), "enemigo " + id)

func test_every_crop_stage_has_a_model() -> void:
	for id in GameData.crops():
		for stage in 4:
			_check(Models.crop(id, stage), "cultivo %s etapa %d" % [id, stage], 120)

func test_props_and_pickups() -> void:
	for n in ["house", "box", "chest", "fence", "gate", "tree", "rock", "bush"]:
		_check(Models.prop(n), "prop " + n)
	for item in GameData.items():
		_check(Models.pickup(item), "pickup " + item, 80)
	_check(Models.pellet(), "perdigon", 40)

func test_unknown_ids_fall_back_to_a_model() -> void:
	_check(Models.enemy("nope"), "enemigo desconocido")
	_check(Models.prop("nope"), "prop desconocido")

func test_farm_details_exist_and_are_light() -> void:
	for n in ["grass", "flower", "log", "stump", "pebbles", "hay", "barrel", "bench", "scarecrow", "lamp_post", "well", "stepping_stone", "sign"]:
		_check(Models.prop(n), "detalle " + n, 160)
	_check(Models.lantern(), "farol de mano", 100)

func test_wheat_stages_and_plot_fields() -> void:
	for stage in 4:
		_check(Models.crop("wheat", stage), "trigo etapa %d" % stage, 120)
		_check(Models.crop_field("wheat", stage), "parcela de trigo %d" % stage, 1200)
	_check(Models.crop_field("carrot", 3), "parcela de zanahoria", 1200)
	_check(Models.plot_bed(), "cama de la parcela", 200)

func test_cat_has_no_eyes_scarf_or_tail() -> void:
	var cat = Models.cat()
	for c in cat._colors:
		assert_true(not (c.r > 0.9 and c.g > 0.75 and c.b < 0.4), "hay un color de ojo")
		assert_true(not (c.r > 0.7 and c.g < 0.3 and c.b < 0.3), "queda la bufanda roja")

func test_cat_body_is_a_capsule_with_floating_hands() -> void:
	var cat = Models.cat()
	var b: AABB = cat.bounds()
	assert_true(b.size.x < 1.7, "ancho razonable %.2f" % b.size.x)
	assert_true(b.position.z > -0.7, "sin cola trasera (z min %.2f)" % b.position.z)

func test_lut_grade_shader_loads() -> void:
	var sh: Shader = load("res://shaders/lut_grade.gdshader")
	assert_true(sh != null and sh.code.contains("grades"), "shader de gradacion")

func test_tools_hive_and_item_icons_exist() -> void:
	for t in ["hoe", "sickle", "pickaxe", "axe"]:
		_check(Models.tool(t), "herramienta " + t)
	_check(Models.prop("hive"), "panal")
	var ui = load("res://scripts/ui/ui.gd").new()
	for icon in ["herb", "stone", "wood", "hive", "bag"]:
		assert_true(ui.icon(icon, 2) != null, "icono " + icon)
	ui.free()
