extends "res://tests/test_base.gd"

const ShotgunLogic = preload("res://scripts/combat/shotgun.gd")
const EnemyAI = preload("res://scripts/combat/enemy_ai.gd")

func test_pellet_count_and_within_spread() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var aim := Vector2(1, 0)
	var dirs := ShotgunLogic.pellet_directions(aim, 6, 30.0, rng)
	assert_eq(dirs.size(), 6, "6 perdigones")
	for d in dirs:
		assert_true(absf(rad_to_deg(aim.angle_to(d))) <= 15.0 + 0.001, "dentro del abanico")
		assert_true(absf(d.length() - 1.0) < 0.001, "direccion unitaria")

func test_pellets_with_zero_aim_default_to_right() -> void:
	var rng := RandomNumberGenerator.new()
	var dirs := ShotgunLogic.pellet_directions(Vector2.ZERO, 3, 0.0, rng)
	assert_eq(dirs[0], Vector2.RIGHT, "sin apuntado")

func test_fire_with_zero_ammo_does_not_fire() -> void:
	var r := ShotgunLogic.try_fire(0)
	assert_eq(r["fired"], false, "no dispara")
	assert_eq(r["ammo"], 0, "sigue en cero")

func test_fire_decrements_ammo() -> void:
	var r := ShotgunLogic.try_fire(3)
	assert_eq(r["fired"], true, "dispara")
	assert_eq(r["ammo"], 2, "uno menos")

func test_magazine_holds_two_shells() -> void:
	assert_eq(ShotgunLogic.CAPACITY, 2, "cargador de dos")

func test_reload_takes_three_seconds() -> void:
	assert_eq(ShotgunLogic.RELOAD_TIME, 3.0, "tres segundos")

func test_refilled_returns_full_magazine() -> void:
	assert_eq(ShotgunLogic.refilled(2), 2, "recarga completa")

func test_two_shots_empty_the_magazine() -> void:
	var r := ShotgunLogic.try_fire(ShotgunLogic.CAPACITY)
	r = ShotgunLogic.try_fire(r["ammo"])
	assert_eq(r["ammo"], 0, "vacio tras dos disparos")
	assert_eq(ShotgunLogic.try_fire(r["ammo"])["fired"], false, "un tercer disparo no sale")

func test_pellets_for_level() -> void:
	assert_eq(ShotgunLogic.pellets_for_level(1), 6, "nivel 1")
	assert_eq(ShotgunLogic.pellets_for_level(3), 10, "nivel 3")

func test_aim_assist_picks_nearest_enemy_in_cone() -> void:
	var origin := Vector2.ZERO
	var aim := Vector2(1, 0)
	var enemies: Array[Vector2] = [Vector2(100, 10), Vector2(50, 20), Vector2(-40, 0)]
	var d := ShotgunLogic.aim_assist(origin, aim, enemies, 60.0, 200.0)
	assert_eq(d, Vector2(50, 20).normalized(), "el mas cercano dentro del cono")

func test_aim_assist_without_targets_keeps_aim() -> void:
	var enemies: Array[Vector2] = [Vector2(-40, 0)]
	assert_eq(ShotgunLogic.aim_assist(Vector2.ZERO, Vector2(1, 0), enemies, 60.0, 200.0), Vector2(1, 0), "sin objetivo")

func test_aim_assist_ignores_enemies_out_of_range() -> void:
	var enemies: Array[Vector2] = [Vector2(500, 0)]
	assert_eq(ShotgunLogic.aim_assist(Vector2.ZERO, Vector2(1, 0), enemies, 60.0, 200.0), Vector2(1, 0), "muy lejos")

func test_enemy_step_moves_toward_target() -> void:
	var p := EnemyAI.step(Vector2.ZERO, Vector2(100, 0), 50.0, 0.5)
	assert_eq(p, Vector2(25, 0), "avanza 25")

func test_enemy_step_does_not_overshoot() -> void:
	var p := EnemyAI.step(Vector2.ZERO, Vector2(10, 0), 50.0, 1.0)
	assert_eq(p, Vector2(10, 0), "se detiene en el objetivo")

func test_enemy_state_selection() -> void:
	assert_eq(EnemyAI.choose_state(300.0, 120.0, 0.0), "idle", "lejos")
	assert_eq(EnemyAI.choose_state(80.0, 120.0, 0.0), "chase", "cerca")
	assert_eq(EnemyAI.choose_state(80.0, 120.0, 0.3), "hurt", "herido gana")

func test_aggro_range_is_wide() -> void:
	assert_eq(EnemyAI.AGGRO_RANGE, 18.0, "detectan de lejos")

func test_lunge_needs_cooldown_ready_and_mid_range() -> void:
	assert_eq(EnemyAI.lunge_ready(4.0, 0.0), true, "listo")
	assert_eq(EnemyAI.lunge_ready(4.0, 1.0), false, "en enfriamiento")
	assert_eq(EnemyAI.lunge_ready(1.0, 0.0), false, "demasiado cerca")
	assert_eq(EnemyAI.lunge_ready(9.0, 0.0), false, "demasiado lejos")

func test_lunge_velocity_is_fast_and_directional() -> void:
	assert_eq(EnemyAI.lunge_velocity(Vector2(1, 0)), Vector2(14, 0), "14 m/s")
	assert_eq(EnemyAI.lunge_velocity(Vector2.ZERO), Vector2.ZERO, "sin direccion")

func test_jump_targets_the_player_but_never_farther_than_the_max() -> void:
	var near: Vector2 = EnemyAI.jump_target(Vector2.ZERO, Vector2(2, 0), 4.0)
	assert_eq(near, Vector2(2, 0), "aterriza donde estas si esta cerca")
	var far: Vector2 = EnemyAI.jump_target(Vector2.ZERO, Vector2(20, 0), 4.0)
	assert_eq(far, Vector2(4, 0), "salto limitado")

func test_jump_arc_goes_up_and_comes_back_down() -> void:
	assert_eq(EnemyAI.jump_height(0.0, 1.5), 0.0, "empieza en el suelo")
	assert_eq(EnemyAI.jump_height(1.0, 1.5), 0.0, "termina en el suelo")
	assert_true(absf(EnemyAI.jump_height(0.5, 1.5) - 1.5) < 0.001, "pico a la mitad")
