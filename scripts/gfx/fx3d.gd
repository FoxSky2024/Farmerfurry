extends RefCounted
## Particulas puntuales (rafagas de un solo uso) con la misma estetica de cubitos sin sombrear.
## Fx3D.burst(...) crea el emisor, lo dispara y se borra solo al terminar.

const PRESETS := {
	"dirt": {"color": Color("6b4a2c"), "count": 12, "speed": 2.8, "life": 0.55, "size": 0.09, "gravity": -11.0},
	"leaf": {"color": Color("7fb84a"), "count": 10, "speed": 2.4, "life": 0.7, "size": 0.09, "gravity": -5.0},
	"stone": {"color": Color("9a9a9c"), "count": 10, "speed": 3.4, "life": 0.5, "size": 0.08, "gravity": -12.0},
	"wood": {"color": Color("b88a52"), "count": 10, "speed": 3.0, "life": 0.5, "size": 0.09, "gravity": -11.0},
	"water": {"color": Color("8fc4f0"), "count": 14, "speed": 2.2, "life": 0.5, "size": 0.07, "gravity": -10.0},
	"spark": {"color": Color("ffd77a"), "count": 12, "speed": 4.2, "life": 0.35, "size": 0.07, "gravity": -3.0, "glow": true},
	"harvest": {"color": Color("ffe46a"), "count": 16, "speed": 3.2, "life": 0.8, "size": 0.08, "gravity": -2.5, "glow": true},
	"fire": {"color": Color("ff9a2e"), "count": 22, "speed": 5.5, "life": 0.35, "size": 0.13, "gravity": 1.5, "glow": true},
	"blue_fire": {"color": Color("5aa8ff"), "count": 26, "speed": 6.0, "life": 0.4, "size": 0.14, "gravity": 1.5, "glow": true},
	"smoke": {"color": Color("c9c2b8"), "count": 7, "speed": 1.0, "life": 0.7, "size": 0.2, "gravity": 0.6},
	"blood": {"color": Color("c0453a"), "count": 10, "speed": 3.2, "life": 0.5, "size": 0.09, "gravity": -11.0},
	"feather": {"color": Color("24242c"), "count": 12, "speed": 2.6, "life": 1.1, "size": 0.1, "gravity": -2.0},
	"slime": {"color": Color("a46fd8"), "count": 14, "speed": 3.0, "life": 0.6, "size": 0.1, "gravity": -9.0},
	"puff": {"color": Color("e6d9bd"), "count": 8, "speed": 1.4, "life": 0.5, "size": 0.14, "gravity": 0.3},
}

static var _cache := {}

## Cantidad de particulas segun el ajuste de graficos (0.35 / 0.7 / 1.0). 1.0 si no hay ajustes (pruebas).
static func quality() -> float:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return 1.0
	var st: Node = tree.root.get_node_or_null("Settings")
	if st == null:
		return 1.0
	return [0.35, 0.7, 1.0][clampi(int(st.data["particles"]), 0, 2)]

static func preset(name: String) -> Dictionary:
	return PRESETS.get(name, PRESETS["spark"])

static func _material(glow: bool) -> StandardMaterial3D:
	var key := "glow" if glow else "flat"
	if not _cache.has(key):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.disable_fog = glow
		if glow:
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_cache[key] = m
	return _cache[key]

## Una rafaga en `pos` (coordenadas del mundo). `kind` elige colores y fuerza (ver PRESETS).
static func burst(parent: Node, pos: Vector3, kind: String, scale := 1.0, dir := Vector3.ZERO) -> CPUParticles3D:
	if parent == null:
		return null   # p. ej. en pruebas, sin escena
	var d := preset(kind)
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = maxi(int(d["count"] * scale * quality()), 3)
	p.lifetime = d["life"]
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 70.0
	if dir != Vector3.ZERO:
		p.direction = dir.normalized()   # un chorro hacia `dir` (disparos)
		p.spread = 22.0
	p.initial_velocity_min = d["speed"] * 0.5
	p.initial_velocity_max = d["speed"]
	p.gravity = Vector3(0, d["gravity"], 0)
	p.angular_velocity_min = -240.0
	p.angular_velocity_max = 240.0
	var mesh := BoxMesh.new()
	var s: float = d["size"]
	mesh.size = Vector3(s, s, s)
	mesh.material = _material(d.get("glow", false))
	p.mesh = mesh
	var ramp := Gradient.new()
	var c: Color = d["color"]
	ramp.set_color(0, c)
	ramp.set_color(1, Color(c.r, c.g, c.b, 0.0))
	p.color_ramp = ramp
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1.0))
	curve.add_point(Vector2(1, 0.2))
	p.scale_amount_curve = curve
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	if p.is_inside_tree():
		p.global_position = pos
	else:
		p.position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p
