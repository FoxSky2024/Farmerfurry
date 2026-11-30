extends CharacterBody2D
## Enemigo: persigue al gato cuando se acerca, hace dano al tocarlo y suelta botin.

const Sprites = preload("res://scripts/core/sprites.gd")
const Shadow = preload("res://scripts/fx/shadow.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const HitFlash = preload("res://scripts/fx/hit_flash.gd")
const EnemyAI = preload("res://scripts/combat/enemy_ai.gd")

signal died(pos: Vector2, drop: String)

const AGGRO_RANGE := 150.0
const CONTACT_RANGE := 13.0
const DROP_CHANCE := 0.6

var type_id := "slime"
var hp := 3
var speed := 40.0
var damage := 1
var drop := ""
var target: Node2D

var _sprite: Sprite2D
var _hurt := 0.0
var _attack_cd := 0.0
var _knock := Vector2.ZERO

func setup(id: String) -> void:
	type_id = id
	var d: Dictionary = GameData.enemies().get(id, {})
	hp = d.get("hp", 3)
	speed = d.get("speed", 40.0)
	damage = d.get("damage", 1)
	drop = d.get("drop", "")

func _ready() -> void:
	var shadow := Shadow.new()
	shadow.radius = 7.0
	add_child(shadow)
	_sprite = Sprite2D.new()
	_sprite.texture = Sprites.tex("enemy_" + type_id)
	_sprite.offset = Vector2(0, -14)
	add_child(_sprite)
	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0
	col.shape = circle
	col.position = Vector2(0, -4)
	add_child(col)
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	_hurt = maxf(_hurt - delta, 0.0)
	_attack_cd = maxf(_attack_cd - delta, 0.0)
	_sprite.modulate = HitFlash.modulate_for(_hurt, 0.22)
	var dist := INF
	var dir := Vector2.ZERO
	if is_instance_valid(target):
		var to := target.position - position
		dist = to.length()
		dir = to.normalized()
	var state := EnemyAI.choose_state(dist, AGGRO_RANGE, _hurt)
	match state:
		"chase":
			velocity = dir * speed
			_sprite.flip_h = dir.x < 0.0
		"hurt":
			velocity = _knock
		_:
			velocity = Vector2.ZERO
	_knock = _knock.move_toward(Vector2.ZERO, 500.0 * delta)
	move_and_slide()
	if dist < CONTACT_RANGE and _attack_cd <= 0.0 and target.has_method("take_hit"):
		_attack_cd = 1.0
		target.take_hit(damage, position)

func take_damage(amount: int, from: Vector2) -> void:
	hp -= amount
	_hurt = 0.22
	_knock = (position - from).normalized() * 150.0
	if hp <= 0:
		var item := ""
		if drop != "" and randf() < DROP_CHANCE:
			item = drop
		died.emit(position, item)
		queue_free()
