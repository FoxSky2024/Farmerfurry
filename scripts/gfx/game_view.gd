extends Control
## Vista del mundo 3D: se dibuja en un SubViewport de baja resolucion y se escala sin filtrar.
## Lleva el sol (con sombras), el ambiente y la niebla, que siguen al reloj del mundo.
## La interfaz va encima a resolucion completa y el shader CRT sobre todo (autoload Crt).

const DayCycle = preload("res://scripts/world/day_cycle.gd")

var world: Node3D
var viewport: SubViewport
var sun: DirectionalLight3D
var fixed_time := -1.0          # >= 0 congela la hora (capturas y pruebas)
var _env: Environment
var _day_fog := Color(0.62, 0.68, 0.70)
var _fog_end := 30.0
var _time := 0.5
var _container: SubViewportContainer
var _rain := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if get_parent() is Control:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		size = get_viewport_rect().size
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grade := ShaderMaterial.new()
	grade.shader = preload("res://shaders/lut_grade.gdshader")
	container.material = grade
	_container = container
	add_child(container)
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.positional_shadow_atlas_size = 2048
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	world = Node3D.new()
	viewport.add_child(world)
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.fog_enabled = true
	_env.fog_sky_affect = 1.0
	var we := WorldEnvironment.new()
	we.environment = _env
	world.add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 48.0
	sun.shadow_bias = 0.08
	sun.shadow_normal_bias = 1.0
	world.add_child(sun)
	set_fog(_day_fog, 6.0, _fog_end)
	Settings.changed.connect(_apply_settings)
	_apply_settings()

## Ajustes de graficos: resolucion, sombras y niebla.
func _apply_settings() -> void:
	_container.stretch_shrink = int(Settings.data["resolution_shrink"])
	sun.shadow_enabled = Settings.data["shadows"]
	set_weather(_rain, 0.0)

## Niebla de dia (color y distancia en metros); de noche el color se oscurece solo.
func set_fog(color: Color, _start: float, end: float) -> void:
	_day_fog = color
	_fog_end = end
	_env.fog_density = 0.22 / maxf(end, 1.0) * float(Settings.data["fog"])
	set_time(_time)

func set_time(t: float) -> void:
	_time = t
	var fog := DayCycle.fog_color(t, _day_fog)
	_env.background_color = fog
	_env.fog_light_color = fog
	_env.ambient_light_color = DayCycle.ambient(t)
	var a := DayCycle.sun_angles(t)
	sun.rotation_degrees = Vector3(a.x, a.y, 0.0)
	sun.light_energy = DayCycle.sun_energy(t)
	sun.light_color = DayCycle.sun_color(t)

## Lluvia (0..1): niebla mas densa y menos luz. `flash` (0..1) es un rayo que ilumina todo un instante.
func set_weather(rain: float, flash: float) -> void:
	_rain = rain
	_env.fog_density = 0.22 / maxf(_fog_end, 1.0) * float(Settings.data["fog"]) * (1.0 + rain * 1.4)
	_env.ambient_light_energy = 1.0 + flash * 6.0 - rain * 0.2
	sun.light_energy = DayCycle.sun_energy(_time) * (1.0 - 0.4 * rain)

func _process(_delta: float) -> void:
	var t: float = fixed_time if fixed_time >= 0.0 else float(GameState.state.get("clock", 0.5))
	if absf(t - _time) > 0.0001:
		set_time(t)
