extends Node
## Autoload: viento. Mueve de forma suave el pasto, las flores y los cultivos (shader ps1, `sway`),
## y los inclina hacia donde camina el jugador. Escribe dos variables globales de shader:
##   wind = (direccion x, direccion z, fuerza, tiempo)   push = (x, z del jugador, velocidad x, z)

var strength := 0.6
var target: Node3D
var _t := 0.0
var _push := Vector2.ZERO

static func direction_at(t: float) -> Vector2:
	var a := 0.6 + 0.6 * sin(t * 0.05)
	return Vector2(cos(a), sin(a))

static func strength_at(t: float) -> float:
	return clampf(0.55 + 0.3 * sin(t * 0.13) + 0.15 * sin(t * 0.41), 0.1, 1.0)

func _process(delta: float) -> void:
	_t += delta
	var d := direction_at(_t)
	RenderingServer.global_shader_parameter_set("wind", Vector4(d.x, d.y, strength_at(_t), _t))
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	if target == null or not is_instance_valid(target):
		var ps := get_tree().get_nodes_in_group("player")
		target = ps[0] if ps.size() > 0 else null
	if target != null:
		pos = Vector2(target.global_position.x, target.global_position.z)
		if "velocity" in target:
			vel = Vector2(target.velocity.x, target.velocity.z) / 5.5
	_push = _push.lerp(vel.limit_length(1.0), 1.0 - exp(-6.0 * delta))
	RenderingServer.global_shader_parameter_set("push", Vector4(pos.x, pos.y, _push.x, _push.y))
