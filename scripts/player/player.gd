extends CharacterBody2D
## El gato: se mueve con las acciones move_* (joystick virtual o teclado).

const Sprites = preload("res://scripts/core/sprites.gd")
const Shadow = preload("res://scripts/fx/shadow.gd")
const SPEED := 90.0

var facing := Vector2.RIGHT
var _sprite: AnimatedSprite2D

func _ready() -> void:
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

	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	col.shape = circle
	col.position = Vector2(0, -3)
	add_child(col)
	add_to_group("player")

func _physics_process(_delta: float) -> void:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = v * SPEED
	if v.length() > 0.05:
		facing = v.normalized()
		_sprite.flip_h = v.x < -0.1
		if _sprite.animation != "walk":
			_sprite.play("walk")
	elif _sprite.animation != "idle":
		_sprite.play("idle")
	move_and_slide()
