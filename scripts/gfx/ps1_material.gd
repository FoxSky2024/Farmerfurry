extends RefCounted
## Materiales PS1.

const SHADER := preload("res://shaders/ps1.gdshader")

static func make(texture: Texture2D, tint: Color = Color.WHITE, options: Dictionary = {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("albedo_tex", texture)
	m.set_shader_parameter("tint", tint)
	for k in options:
		m.set_shader_parameter(k, options[k])
	return m
