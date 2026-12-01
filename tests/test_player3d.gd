extends "res://tests/test_base.gd"

const Player3D = preload("res://scripts/player/player3d.gd")

func _combat_player() -> Node3D:
	var p := Player3D.new()
	p._ready()
	p.enable_combat(1)
	return p

func test_shot_kicks_the_cat_back_hard() -> void:
	var p := _combat_player()
	p.facing = Vector2(1, 0)
	p._try_shoot(Vector2(1, 0))
	assert_true(p._push.x < -10.0, "retroceso fuerte (%.1f)" % p._push.x)
	p.free()

func test_reticle_follows_aim_and_only_shows_in_combat() -> void:
	var p := Player3D.new()
	p._ready()
	assert_true(not p.reticle.visible, "sin mira fuera de combate")
	p.enable_combat(1)
	p.facing = Vector2(0, 1)
	p._update_reticle(0.016)
	assert_true(p.reticle.visible, "mira visible en combate")
	assert_true(p.reticle.position.z > 4.0 and absf(p.reticle.position.x) < 0.5, "mira delante del gato")
	p.free()
