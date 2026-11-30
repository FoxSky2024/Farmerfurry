extends "res://tests/test_base.gd"

const CROPS := ["carrot", "potato", "pumpkin", "beet", "corn"]
const ENEMIES := ["slime", "wolf", "mushroom", "scorpion", "ember"]
const ITEMS := ["shell", "wood", "stone", "herb", "crystal"]
const TILES := ["grass", "dirt", "tilled", "path", "fence_h", "fence_v", "gate"]

func _names() -> Array[String]:
	var out: Array[String] = []
	for kind in ["idle", "walk"]:
		for i in 4:
			out.append("cat_%s_%d" % [kind, i])
	for t in TILES:
		out.append("tile_" + t)
	for c in CROPS:
		for i in 4:
			out.append("crop_%s_%d" % [c, i])
	for e in ENEMIES:
		out.append("enemy_" + e)
	for it in ITEMS:
		out.append("item_" + it)
	out.append("fx_pellet")
	return out

func test_required_sprites_exist() -> void:
	for n in _names():
		assert_true(FileAccess.file_exists("res://assets/sprites/%s.png" % n), "falta " + n)

func test_prop_sprites_exist() -> void:
	for n in ["prop_house", "prop_box", "prop_chest", "obstacle_rock", "obstacle_tree"]:
		assert_true(FileAccess.file_exists("res://assets/sprites/%s.png" % n), "falta " + n)

func test_sprites_are_32x32() -> void:
	for n in _names():
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/%s.png" % n))
		if img == null:
			failures.append("no carga " + n)
			continue
		assert_eq(img.get_size(), Vector2i(32, 32), "tamaño " + n)
