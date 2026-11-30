extends CanvasLayer
## Clima del bioma: capa de ambiente (shader) y particulas en pantalla.

const BiomeTheme = preload("res://scripts/world/biome_theme.gd")
const WeatherPresets = preload("res://scripts/fx/weather_presets.gd")

var biome_id := "meadow"

func _ready() -> void:
	layer = 5
	var theme := BiomeTheme.for_biome(biome_id)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/weather_tint.gdshader")
	mat.set_shader_parameter("overlay", theme["overlay"])
	mat.set_shader_parameter("pulse", 0.25 if biome_id == "volcano" else 0.0)
	rect.material = mat
	add_child(rect)
	var preset := WeatherPresets.for_particle(theme["particle"])
	if not preset.is_empty():
		_emitter(preset)
		if preset.has("embers"):
			_emitter(preset["embers"])

func _emitter(p: Dictionary) -> void:
	var e := CPUParticles2D.new()
	e.amount = p["amount"]
	e.lifetime = p["lifetime"]
	e.preprocess = p["lifetime"]
	e.position = p["from"]
	e.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	e.emission_rect_extents = p["extents"]
	e.direction = p["direction"]
	e.spread = p["spread"]
	e.gravity = Vector2.ZERO
	e.initial_velocity_min = p["speed"].x
	e.initial_velocity_max = p["speed"].y
	e.scale_amount_min = p["scale"].x
	e.scale_amount_max = p["scale"].y
	e.color = p["color"]
	e.texture = _texture(p.get("streak", false))
	add_child(e)

func _texture(streak: bool) -> Texture2D:
	var img := Image.create(2 if streak else 2, 10 if streak else 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	return ImageTexture.create_from_image(img)
