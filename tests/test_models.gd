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
