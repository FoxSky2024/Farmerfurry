extends "res://tests/test_base.gd"

const Parry = preload("res://scripts/player/parry.gd")
const EnemyAI = preload("res://scripts/combat/enemy_ai.gd")
const Fx3D = preload("res://scripts/gfx/fx3d.gd")
const GameData = preload("res://scripts/core/game_data.gd")

func test_parry_is_only_active_during_its_short_window() -> void:
	assert_true(not Parry.active(0.0), "sin pulsar no hay parry")
	assert_true(Parry.active(Parry.WINDOW * 0.5), "activo dentro de la ventana")
	assert_true(not Parry.active(-0.1), "expirado")
	assert_true(Parry.WINDOW <= 0.3 and Parry.WINDOW >= 0.15, "ventana corta")

func test_cannot_spam_parry() -> void:
	assert_true(Parry.can_start(0.0, 0.0), "se puede empezar")
	assert_true(not Parry.can_start(0.5, 0.0), "enfriando")
	assert_true(not Parry.can_start(0.0, 0.1), "ya en ventana")

func test_blue_shells_are_capped_and_consumed() -> void:
	var n := 0
	for i in 10:
		n = Parry.add_blue(n)
	assert_eq(n, Parry.MAX_BLUE, "tope")
	assert_eq(Parry.MAX_BLUE, 2, "maximo 2 a la vez")
	assert_true(not Parry.spends_normal_ammo(1) and Parry.spends_normal_ammo(0), "la azul es aparte de la normal")
	var r := Parry.use_blue(2)
	assert_true(r["used"], "se gasta una")
	assert_eq(r["left"], 1, "queda una")
	assert_true(not Parry.use_blue(0)["used"], "sin balas azules no hay")

func test_blue_shell_hits_harder() -> void:
	assert_true(Parry.damage_for(true) > Parry.damage_for(false), "la azul hace mas dano")

func test_fire_presets_exist_for_the_muzzle() -> void:
	assert_true(Fx3D.PRESETS.has("fire"), "fuego")
	assert_true(Fx3D.PRESETS.has("blue_fire"), "fuego azul")

func test_slimes_are_aggressive() -> void:
	var d: Dictionary = GameData.enemies()["slime"]
	assert_true(d["rest"] <= 0.6, "descansa poco")
	assert_true(d["hop_range"] >= 6.0, "salta lejos")

func test_slimes_jump_higher_over_obstacles() -> void:
	assert_true(EnemyAI.jump_peak(true) > EnemyAI.jump_peak(false), "salta mas alto si hay obstaculo")
