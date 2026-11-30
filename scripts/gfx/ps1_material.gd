extends RefCounted
## Materiales PS1 y parametros globales de niebla.

const SHADER := preload("res://shaders/ps1.gdshader")

## Color y rango (metros) de la niebla; afecta a todos los materiales PS1.
static func set_fog(color: Color, start: float, end: float) -> void:
	RenderingServer.global_shader_parameter_set("ps1_fog_color", color)
	RenderingServer.global_shader_parameter_set("ps1_fog_range", Vector2(start, end))

static func make(texture: Texture2D, tint: Color = Color.WHITE, options: Dictionary = {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("albedo_tex", texture)
	m.set_shader_parameter("tint", tint)
	for k in options:
		m.set_shader_parameter(k, options[k])
	return m
