extends RefCounted
## Constructor de mallas low poly: primitivas con sombreado plano y color por vertice.
## Todas las primitivas se acumulan en una sola malla.

var _verts := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _uvs := PackedVector2Array()

func triangle_count() -> int:
	return _verts.size() / 3

func _tri(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	var n := (b - a).cross(c - a)
	if n.length() < 0.00001:
		return  # triangulo degenerado: no se dibuja
	n = n.normalized()
	for v in [a, b, c]:
		_verts.append(v)
		_normals.append(n)
		_colors.append(color)
		# UV plana segun el eje dominante de la normal
		var an := n.abs()
		if an.y >= an.x and an.y >= an.z:
			_uvs.append(Vector2(v.x, v.z) * 0.5)
		elif an.x >= an.z:
			_uvs.append(Vector2(v.z, v.y) * 0.5)
		else:
			_uvs.append(Vector2(v.x, v.y) * 0.5)

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_tri(a, b, c, color)
	_tri(a, c, d, color)

func add_box(size: Vector3, offset: Vector3, color: Color) -> void:
	if size.x <= 0.0 or size.y <= 0.0 or size.z <= 0.0:
		return
	var h := size / 2.0
	var p := func(x: float, y: float, z: float) -> Vector3: return offset + Vector3(x * h.x, (y + 1.0) * h.y, z * h.z)
	_quad(p.call(-1, -1, 1), p.call(1, -1, 1), p.call(1, 1, 1), p.call(-1, 1, 1), color)    # frente (+z)
	_quad(p.call(1, -1, -1), p.call(-1, -1, -1), p.call(-1, 1, -1), p.call(1, 1, -1), color)  # fondo (-z)
	_quad(p.call(1, -1, 1), p.call(1, -1, -1), p.call(1, 1, -1), p.call(1, 1, 1), color)      # derecha
	_quad(p.call(-1, -1, -1), p.call(-1, -1, 1), p.call(-1, 1, 1), p.call(-1, 1, -1), color)  # izquierda
	_quad(p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, 1, -1), p.call(-1, 1, -1), color)      # arriba
	_quad(p.call(-1, -1, -1), p.call(1, -1, -1), p.call(1, -1, 1), p.call(-1, -1, 1), color)  # abajo

## Cilindro o cono (r_top = 0). La base queda en y = offset.y.
func add_cylinder(r_bottom: float, r_top: float, height: float, segments: int, offset: Vector3, color: Color) -> void:
	var n := maxi(segments, 3)
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var b0 := offset + Vector3(cos(a0) * r_bottom, 0, sin(a0) * r_bottom)
		var b1 := offset + Vector3(cos(a1) * r_bottom, 0, sin(a1) * r_bottom)
		var t0 := offset + Vector3(cos(a0) * r_top, height, sin(a0) * r_top)
		var t1 := offset + Vector3(cos(a1) * r_top, height, sin(a1) * r_top)
		_tri(b0, t1, t0, color)
		_tri(b0, b1, t1, color)
		if r_top > 0.0:
			_tri(offset + Vector3(0, height, 0), t0, t1, color)
		if r_bottom > 0.0:
			_tri(offset, b1, b0, color)

## Esfera achatable (scale). El centro queda en offset.
func add_sphere(radius: float, rings: int, segments: int, offset: Vector3, color: Color, scale: Vector3 = Vector3.ONE) -> void:
	var r := maxi(rings, 2)
	var n := maxi(segments, 3)
	var point := func(ring: int, seg: int) -> Vector3:
		var lat := PI * ring / r
		var lon := TAU * seg / n
		return offset + Vector3(sin(lat) * cos(lon), cos(lat), sin(lat) * sin(lon)) * radius * scale
	for ring in r:
		for seg in n:
			var a: Vector3 = point.call(ring, seg)
			var b: Vector3 = point.call(ring, seg + 1)
			var c: Vector3 = point.call(ring + 1, seg + 1)
			var d: Vector3 = point.call(ring + 1, seg)
			if ring == 0:
				_tri(a, c, d, color)
			elif ring == r - 1:
				_tri(a, b, c, color)
			else:
				_tri(a, b, c, color)
				_tri(a, c, d, color)

## Piramide de base rectangular (x, z) y altura y; la base queda en y = offset.y.
func add_pyramid(size: Vector3, offset: Vector3, color: Color) -> void:
	var h := Vector3(size.x / 2.0, 0, size.z / 2.0)
	var a := offset + Vector3(-h.x, 0, h.z)
	var b := offset + Vector3(h.x, 0, h.z)
	var c := offset + Vector3(h.x, 0, -h.z)
	var d := offset + Vector3(-h.x, 0, -h.z)
	var top := offset + Vector3(0, size.y, 0)
	_tri(a, b, top, color)
	_tri(b, c, top, color)
	_tri(c, d, top, color)
	_tri(d, a, top, color)
	_quad(d, c, b, a, color)

## Prisma triangular (tejado): base ancha en x, cumbrera a lo largo de z.
func add_prism(size: Vector3, offset: Vector3, color: Color) -> void:
	var hx := size.x / 2.0
	var hz := size.z / 2.0
	var bl_f := offset + Vector3(-hx, 0, hz)
	var br_f := offset + Vector3(hx, 0, hz)
	var top_f := offset + Vector3(0, size.y, hz)
	var bl_b := offset + Vector3(-hx, 0, -hz)
	var br_b := offset + Vector3(hx, 0, -hz)
	var top_b := offset + Vector3(0, size.y, -hz)
	_tri(bl_f, br_f, top_f, color)
	_tri(br_b, bl_b, top_b, color)
	_quad(br_f, br_b, top_b, top_f, color)
	_quad(bl_b, bl_f, top_f, top_b, color)
	_quad(bl_b, br_b, br_f, bl_f, color)

## Roca irregular: esfera de pocas caras con vértices desplazados y alguna punta afilada.
## Determinista segun la semilla. La base queda en y = offset.y.
func add_rock(radius: float, height: float, seed_value: int, offset: Vector3, color: Color, spikes: int = 2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var rings := 3
	var segs := 7
	var pts: Array = []
	for ring in rings + 1:
		var row: Array = []
		var lat := PI * 0.5 * ring / rings      # 0 = cima, PI/2 = base
		for seg in segs:
			var lon := TAU * (seg + rng.randf_range(-0.3, 0.3)) / segs
			var rr := radius * sin(lat) * rng.randf_range(0.65, 1.2)
			var y := height * cos(lat) * rng.randf_range(0.8, 1.1)
			row.append(offset + Vector3(cos(lon) * rr, y, sin(lon) * rr))
		pts.append(row)
	var top := offset + Vector3(rng.randf_range(-0.1, 0.1) * radius, height * 1.05, rng.randf_range(-0.1, 0.1) * radius)
	# Puntas afiladas: empujan hacia fuera y arriba algunos vértices del anillo alto.
	for i in spikes:
		var v: Vector3 = pts[1][rng.randi() % segs]
		var out := Vector3(v.x - offset.x, 0, v.z - offset.z).normalized()
		pts[1][pts[1].find(v)] = v + out * radius * 0.25 + Vector3(0, height * 0.45, 0)
	for seg in segs:
		var n := (seg + 1) % segs
		_tri(top, pts[1][n], pts[1][seg], color.lightened(rng.randf_range(0.0, 0.18)))
	for ring in range(1, rings):
		for seg in segs:
			var n2 := (seg + 1) % segs
			var shade := color.darkened(rng.randf_range(0.0, 0.2)).lightened(0.05 * (rings - ring))
			_quad(pts[ring][seg], pts[ring][n2], pts[ring + 1][n2], pts[ring + 1][seg], shade)
	for seg in segs:
		var n3 := (seg + 1) % segs
		_tri(offset, pts[rings][seg], pts[rings][n3], color.darkened(0.4))

## Copia otra malla aqui aplicando una transformacion (posicion, giro, escala).
func merge(other: RefCounted, xform: Transform3D) -> void:
	var nb := xform.basis.inverse().transposed()
	for i in other._verts.size():
		_verts.append(xform * other._verts[i])
		_normals.append((nb * other._normals[i]).normalized())
		_colors.append(other._colors[i])
		_uvs.append(other._uvs[i])

## Caja envolvente de todos los vertices (Vector3.ZERO de tamano si esta vacia).
func bounds() -> AABB:
	if _verts.is_empty():
		return AABB()
	var lo := _verts[0]
	var hi := _verts[0]
	for v in _verts:
		lo = lo.min(v)
		hi = hi.max(v)
	return AABB(lo, hi - lo)

func build(material: Material) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if _verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _verts
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if material != null:
		mesh.surface_set_material(0, material)
	return mesh
