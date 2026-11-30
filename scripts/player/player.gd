extends CharacterBody2D
## El gato: se mueve con las acciones move_* y, en los campos, dispara la escopeta.

const Sprites = preload("res://scripts/core/sprites.gd")
const Shadow = preload("res://scripts/fx/shadow.gd")
const HitFlash = preload("res://scripts/fx/hit_flash.gd")
const ShotgunLogic = preload("res://scripts/combat/shotgun.gd")

signal shot(origin: Vector2, directions: Array)
signal hurt(hp: int)
signal died
signal ammo_changed(loaded: int, reserve: int)
signal message(text: String)

const SPEED := 90.0
const MAX_HP := 5
const FIRE_COOLDOWN := 0.6
const RELOAD_TIME := 0.9
const RECOIL := 70.0

var facing := Vector2.RIGHT
var hp := MAX_HP
var combat_enabled := false
var shotgun_level := 1
var ammo := 0
var reserve := 0
var enemy_positions: Callable = func() -> Array[Vector2]: return []

var _sprite: AnimatedSprite2D
var _gun: Node2D
var _fire_cd := 0.0
var _reload_t := 0.0
var _invuln := 0.0
var _flash := 0.0
var _push := Vector2.ZERO
var _rng := RandomNumberGenerator.new()

## Arma dibujada a mano: cano y culata orientados hacia donde apunta el gato.
class Gun extends Node2D:
	var dir := Vector2.RIGHT
	var flash := 0.0

	func _draw() -> void:
		var base := Vector2(0, -10) + dir * 3.0
		draw_line(base - dir * 3.0, base + dir * 12.0, Color("16161c"), 4.0)
		draw_line(base + dir * 1.0, base + dir * 11.0, Color("8a8d99"), 2.0)
		draw_line(base - dir * 3.0, base - dir * 6.0, Color("7a5428"), 4.0)
		if flash > 0.0:
			draw_circle(base + dir * 14.0, 4.0 + flash * 12.0, Color("e8c24a"))
			draw_circle(base + dir * 14.0, 2.0, Color("ecece4"))

func _ready() -> void:
	_rng.randomize()
	var shadow := Shadow.new()
	shadow.radius = 7.0
	add_child(shadow)

	var frames := SpriteFrames.new()
	for anim in ["idle", "walk"]:
		frames.add_animation(anim)
		frames.set_animation_speed(anim, 3.0 if anim == "idle" else 9.0)
		for i in 4:
			frames.add_frame(anim, Sprites.tex("cat_%s_%d" % [anim, i]))
	frames.remove_animation("default")
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = frames
	_sprite.offset = Vector2(0, -16)
	_sprite.play("idle")
	add_child(_sprite)

	_gun = Gun.new()
	_gun.visible = false
	add_child(_gun)

	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	col.shape = circle
	col.position = Vector2(0, -3)
	add_child(col)
	add_to_group("player")

func enable_combat(level: int, loaded_and_reserve: int) -> void:
	combat_enabled = true
	shotgun_level = level
	ammo = mini(loaded_and_reserve, ShotgunLogic.CAPACITY)
	reserve = loaded_and_reserve - ammo
	_gun.visible = true
	ammo_changed.emit(ammo, reserve)

func _physics_process(delta: float) -> void:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = v * SPEED + _push
	_push = _push.move_toward(Vector2.ZERO, 500.0 * delta)
	if v.length() > 0.05:
		facing = v.normalized()
		_sprite.flip_h = v.x < -0.1
		if _sprite.animation != "walk":
			_sprite.play("walk")
	elif _sprite.animation != "idle":
		_sprite.play("idle")
	move_and_slide()

	_fire_cd = maxf(_fire_cd - delta, 0.0)
	_invuln = maxf(_invuln - delta, 0.0)
	_flash = maxf(_flash - delta, 0.0)
	var tint := HitFlash.modulate_for(maxf(_invuln - 0.85, 0.0), 0.15)
	tint.a = 0.45 if (_invuln > 0.0 and _invuln < 0.85 and int(_invuln * 14.0) % 2 == 0) else 1.0
	_sprite.modulate = tint
	if combat_enabled:
		_update_combat(delta)

func _update_combat(delta: float) -> void:
	var aim := _aim_direction()
	var g: Gun = _gun
	g.dir = aim
	g.flash = maxf(_flash * 4.0, 0.0)
	g.queue_redraw()
	if _reload_t > 0.0:
		_reload_t -= delta
		if _reload_t <= 0.0:
			var r := ShotgunLogic.reload_ammo(ammo, reserve, ShotgunLogic.CAPACITY)
			ammo = r["ammo"]
			reserve = r["reserve"]
			ammo_changed.emit(ammo, reserve)
		return
	if Input.is_action_just_pressed("reload"):
		_start_reload()
	elif Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
		_try_shoot(aim)

func _aim_direction() -> Vector2:
	var targets: Array[Vector2] = enemy_positions.call()
	return ShotgunLogic.aim_assist(global_position + Vector2(0, -8), facing, targets,
		ShotgunLogic.AIM_CONE_DEG, ShotgunLogic.AIM_RANGE)

func _start_reload() -> void:
	if reserve <= 0:
		message.emit("Sin cartuchos de reserva")
		return
	if ammo >= ShotgunLogic.CAPACITY:
		return
	_reload_t = RELOAD_TIME
	message.emit("Recargando…")

func _try_shoot(aim: Vector2) -> void:
	var r := ShotgunLogic.try_fire(ammo)
	if not r["fired"]:
		if reserve > 0:
			_start_reload()
		else:
			message.emit("¡Sin cartuchos!")
			_fire_cd = 0.5
		return
	ammo = r["ammo"]
	_fire_cd = FIRE_COOLDOWN
	_flash = 0.12
	_push -= aim * RECOIL
	var dirs := ShotgunLogic.pellet_directions(aim, ShotgunLogic.pellets_for_level(shotgun_level), ShotgunLogic.SPREAD_DEG, _rng)
	shot.emit(global_position + Vector2(0, -10) + aim * 12.0, dirs)
	ammo_changed.emit(ammo, reserve)

func take_hit(damage: int, from: Vector2) -> void:
	if _invuln > 0.0 or hp <= 0:
		return
	hp = maxi(hp - damage, 0)
	_invuln = 1.0
	_push = (global_position - from).normalized() * 170.0
	hurt.emit(hp)
	if hp <= 0:
		died.emit()
		set_physics_process(false)
