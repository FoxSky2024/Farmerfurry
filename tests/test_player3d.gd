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
	p.toggle_gun()
	p.facing = Vector2(0, 1)
	p._update_reticle(0.016)
	assert_true(p.reticle.visible, "mira visible en combate")
	assert_true(p.reticle.position.z > 4.0 and absf(p.reticle.position.x) < 0.5, "mira delante del gato")
	p.free()

func test_gun_is_holstered_until_chosen() -> void:
	var p := _combat_player()
	assert_true(not p.equipped and not p.gun.visible, "sin escopeta al inicio")
	p._fire_input(true)
	assert_true(p.equipped and p.gun.visible, "apretar fuego la saca")
	assert_eq(p.ammo, 2, "sacarla no dispara")
	p.toggle_gun()
	assert_true(not p.gun.visible and not p.reticle.visible, "guardada: sin arma ni mira")
	p.free()

func test_reload_animation_lifts_gun_and_returns() -> void:
	var total: float = Player3D.ShotgunLogic.RELOAD_TIME
	assert_eq(Player3D.gun_pitch(total, total), 0.0, "empieza en reposo")
	assert_eq(Player3D.gun_pitch(0.0, total), 0.0, "termina en reposo")
	assert_true(absf(Player3D.gun_pitch(total * 0.5, total)) > 0.5, "a mitad esta levantada")

func test_lamp_circle_is_small() -> void:
	var p := _combat_player()
	assert_true(p._lamp_light.omni_range <= 9.0, "circulo de luz pequeno (%.1f)" % p._lamp_light.omni_range)
	p.free()

func _visible_hands(p) -> int:
	var n := 0
	for h in p.hands:
		if h.visible:
			n += 1
	return n

func test_no_hands_with_empty_hands() -> void:
	var p := _combat_player()
	assert_eq(_visible_hands(p), 0, "sin mano si no lleva nada")
	p.free()

func test_gun_is_held_with_a_single_hand() -> void:
	var p := _combat_player()
	p.toggle_gun()
	assert_eq(_visible_hands(p), 1, "solo la mano que sostiene la escopeta")
	p.free()

func test_a_tool_in_use_shows_one_hand_and_the_tool() -> void:
	var p := _combat_player()
	p.punch("axe")
	assert_eq(_visible_hands(p), 1, "una mano con la herramienta")
	assert_true(p.tool_node.visible, "se ve la herramienta")
	p.free()
