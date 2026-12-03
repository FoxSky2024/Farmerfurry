extends "res://tests/test_base.gd"

const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

func test_box_is_12_triangles() -> void:
	var b := LowPoly.new()
	b.add_box(Vector3(2, 1, 2), Vector3.ZERO, Color.RED)
	assert_eq(b.triangle_count(), 12, "caja")

func test_zero_size_box_adds_nothing_and_has_no_nan() -> void:
	var b := LowPoly.new()
	b.add_box(Vector3(0, 1, 1), Vector3.ZERO, Color.RED)
	assert_eq(b.triangle_count(), 0, "caja plana")
	var m := b.build(null)
	assert_eq(m.get_surface_count(), 0, "sin superficie")

func test_cylinder_with_six_sides_is_24_triangles() -> void:
	var b := LowPoly.new()
	b.add_cylinder(1.0, 1.0, 2.0, 6, Vector3.ZERO, Color.GREEN)
	assert_eq(b.triangle_count(), 24, "cilindro")

func test_cone_with_six_sides_is_12_triangles() -> void:
	var b := LowPoly.new()
	b.add_cylinder(1.0, 0.0, 2.0, 6, Vector3.ZERO, Color.GREEN)
	assert_eq(b.triangle_count(), 12, "cono")

func test_sphere_4_rings_6_segments_is_36_triangles() -> void:
	var b := LowPoly.new()
	b.add_sphere(1.0, 4, 6, Vector3.ZERO, Color.WHITE)
	assert_eq(b.triangle_count(), 36, "esfera")

func test_pyramid_is_6_triangles_and_prism_is_8() -> void:
	var b := LowPoly.new()
	b.add_pyramid(Vector3(2, 1, 2), Vector3.ZERO, Color.WHITE)
	assert_eq(b.triangle_count(), 6, "piramide")
	var c := LowPoly.new()
	c.add_prism(Vector3(2, 1, 3), Vector3.ZERO, Color.WHITE)
	assert_eq(c.triangle_count(), 8, "prisma")

func test_all_normals_are_unit_length() -> void:
	var b := LowPoly.new()
	b.add_box(Vector3(1, 1, 1), Vector3.ZERO, Color.WHITE)
	b.add_sphere(1.0, 4, 6, Vector3(3, 0, 0), Color.WHITE, Vector3(1, 0.5, 1))
	b.add_cylinder(1.0, 0.5, 1.0, 5, Vector3(0, 0, 3), Color.WHITE)
	var normals: PackedVector3Array = b.build(null).surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	for n in normals:
		assert_true(absf(n.length() - 1.0) < 0.001, "normal no unitaria")

func test_box_rests_on_offset_height_and_is_centered_in_xz() -> void:
	var b := LowPoly.new()
	b.add_box(Vector3(2, 1, 2), Vector3(0, 0, 0), Color.WHITE)
	var aabb := b.build(null).get_aabb()
	assert_eq(aabb.position, Vector3(-1, 0, -1), "origen")
	assert_eq(aabb.size, Vector3(2, 1, 2), "tamano")

func test_vertex_colors_are_kept() -> void:
	var b := LowPoly.new()
	b.add_box(Vector3(1, 1, 1), Vector3.ZERO, Color("c0392b"))
	var colors: PackedColorArray = b.build(null).surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_eq(colors[0], Color("c0392b"), "color por vertice")

func test_empty_builder_builds_an_empty_mesh() -> void:
	assert_eq(LowPoly.new().build(null).get_surface_count(), 0, "vacio")

func test_textures_are_small_and_deterministic() -> void:
	var a: Texture2D = Ps1Textures.ground(Color("a9c9a4"))
	var b: Texture2D = Ps1Textures.ground(Color("a9c9a4"))
	assert_eq(a.get_size(), Vector2(32, 32), "32x32")
	assert_eq(a.get_image().get_data(), b.get_image().get_data(), "determinista")

func test_texture_kinds_exist() -> void:
	for kind in ["ground", "dirt", "wood", "stone", "white"]:
		assert_true(Ps1Textures.by_name(kind, Color.WHITE) is Texture2D, "textura " + kind)
	assert_true(Ps1Textures.by_name("nada", Color.WHITE) is Texture2D, "plan b")

func test_merge_copies_triangles_moved_and_rotated() -> void:
	var a := LowPoly.new()
	a.add_box(Vector3(1, 1, 1), Vector3.ZERO, Color.WHITE)
	var b := LowPoly.new()
	b.merge(a, Transform3D(Basis.IDENTITY, Vector3(10, 0, 0)))
	assert_eq(b.triangle_count(), a.triangle_count(), "mismos triangulos")
	assert_true(absf(b.bounds().get_center().x - 10.0) < 0.001, "desplazada")
	var c := LowPoly.new()
	c.merge(a, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(90)), Vector3.ZERO))
	assert_true(absf(c.bounds().size.x - 1.0) < 0.001 and absf(c.bounds().size.y - 1.0) < 0.001, "rotada")

func test_rock_is_irregular_sharp_and_deterministic() -> void:
	var a := LowPoly.new()
	a.add_rock(0.8, 0.7, 11, Vector3.ZERO, Color.GRAY, 2)
	var b := LowPoly.new()
	b.add_rock(0.8, 0.7, 11, Vector3.ZERO, Color.GRAY, 2)
	var c := LowPoly.new()
	c.add_rock(0.8, 0.7, 12, Vector3.ZERO, Color.GRAY, 2)
	assert_true(a.triangle_count() > 20, "tiene caras")
	assert_eq(a.bounds(), b.bounds(), "misma semilla, misma roca")
	assert_true(a.bounds() != c.bounds(), "otra semilla, otra roca")
	assert_true(a.bounds().size.y > 0.7, "las puntas sobresalen de la altura base")
