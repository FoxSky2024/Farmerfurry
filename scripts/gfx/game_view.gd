extends Control
## Vista del mundo 3D: se dibuja en un SubViewport de baja resolucion y se escala sin filtrar.
## La interfaz va encima a resolucion completa y el shader CRT sobre todo (autoload Crt).

const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")

const SHRINK := 3

var world: Node3D
var viewport: SubViewport
var _env: Environment

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if get_parent() is Control:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		size = get_viewport_rect().size
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.stretch_shrink = SHRINK
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	world = Node3D.new()
	viewport.add_child(world)
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color.WHITE
	var we := WorldEnvironment.new()
	we.environment = _env
	world.add_child(we)
	set_fog(Color(0.62, 0.68, 0.70), 6.0, 30.0)

## Niebla del bioma; el fondo toma el mismo color para que el horizonte se disuelva.
func set_fog(color: Color, start: float, end: float) -> void:
	Ps1Material.set_fog(color, start, end)
	_env.background_color = color
