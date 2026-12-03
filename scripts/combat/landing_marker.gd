extends Node3D
## Aviso de aterrizaje del slime: circulo rojo pixelado y transparente con cruceta de punteria en el suelo.
## `progress` (0 a 1) cierra un anillo interior: cuando llega a 1, el slime cae.

const N := 16

var radius := 0.85
var _inner: MeshInstance3D
var _t := 0.0

func _ready() -> void:
	var main := _quad(_main_image(), 0.03)
	add_child(main)
	_inner = _quad(_ring_image(Color(1.0, 0.5, 0.4, 0.25)), 0.04)
	add_child(_inner)
	progress = 0.0

var progress := 0.0 : set = _set_progress

func _set_progress(v: float) -> void:
	progress = clampf(v, 0.0, 1.0)
	if _inner != null:
		var s := lerpf(0.15, 1.0, progress)
		_inner.scale = Vector3(s, 1.0, s)

## Pixeles de un circulo: aro, relleno muy tenue y cruceta de dos pixeles.
func _main_image() -> Image:
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var c := (N - 1) / 2.0
	for y in N:
		for x in N:
			var d := Vector2(x - c, y - c).length()
			var col := Color(0, 0, 0, 0)
			if d <= 7.9:
				col = Color(1.0, 0.2, 0.18, 0.05)
				if d >= 6.9:
					col = Color(1.0, 0.2, 0.18, 0.30)
				elif d <= 4.6 and (absf(x - c) <= 0.6 or absf(y - c) <= 0.6):
					col = Color(1.0, 0.2, 0.18, 0.28)
			img.set_pixel(x, y, col)
	return img

func _ring_image(color: Color) -> Image:
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var c := (N - 1) / 2.0
	for y in N:
		for x in N:
			var d := Vector2(x - c, y - c).length()
			img.set_pixel(x, y, color if d >= 6.9 and d <= 7.9 else Color(0, 0, 0, 0))
	return img

func _quad(img: Image, lift: float) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.disable_fog = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var q := QuadMesh.new()
	q.orientation = PlaneMesh.FACE_Y
	q.size = Vector2(radius * 2.1, radius * 2.1)
	q.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position.y = lift
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _process(delta: float) -> void:
	_t += delta
	rotation.y = floorf(_t * 1.2) * PI / 4.0   # gira a saltos de 45 grados, como pixel art
