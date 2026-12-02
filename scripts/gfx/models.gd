extends RefCounted
## Modelos low poly del juego, construidos por codigo. Todos miran hacia +Z y apoyan en y=0.
## Cada funcion devuelve un LowPoly (contable y medible); node() lo convierte en MeshInstance3D.

const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

const FUR := Color("1b1b22")
const FUR_LIGHT := Color("2e2e38")
const SCARF := Color("c4262e")
const EYE := Color("f2d24a")
const WOOD := Color("8a5a2b")
const WOOD_DARK := Color("5e3d1d")
const STONE := Color("6b7075")
const LEAF := Color("3d7a43")

const CROP_COLORS := {
	"carrot": Color("e8812a"), "potato": Color("c9a05c"), "pumpkin": Color("e06a1b"),
	"beet": Color("8e2a5e"), "corn": Color("e6c643"),
}
const ITEM_COLORS := {
	"wood": WOOD, "stone": STONE, "herb": Color("5fae4f"), "crystal": Color("6ad6ee"), "shell": Color("d84a3a"),
}

static var _materials := {}

## Instancia de malla lista para el mundo. `shared` reutiliza el material (no apto si se anima por instancia).
static func node(lp: LowPoly, texture_kind: String = "white", tint: Color = Color.WHITE, shared: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mat: Material
	var key := "%s|%s" % [texture_kind, tint.to_html()]
	if shared and _materials.has(key):
		mat = _materials[key]
	else:
		mat = Ps1Material.make(Ps1Textures.by_name(texture_kind, tint), tint)
		if shared:
			_materials[key] = mat
	mi.mesh = lp.build(mat)
	return mi

static func cat() -> LowPoly:
	var b := LowPoly.new()
	# Cuerpo: capsula low poly mas pequena que la cabeza.
	b.add_cylinder(0.3, 0.3, 0.5, 6, Vector3(0, 0.3, 0), FUR)
	b.add_sphere(0.3, 3, 6, Vector3(0, 0.3, 0), FUR)
	b.add_sphere(0.3, 3, 6, Vector3(0, 0.8, 0), FUR)
	# Cabeza pequena y orejas largas, pegadas a ella.
	b.add_sphere(0.38, 4, 8, Vector3(0, 1.08, 0), FUR)
	b.add_pyramid(Vector3(0.18, 0.56, 0.13), Vector3(-0.15, 1.34, -0.02), FUR)
	b.add_pyramid(Vector3(0.18, 0.56, 0.13), Vector3(0.15, 1.34, -0.02), FUR)
	return b

## Herramienta en mano (apunta hacia delante, +z). Mango y cabeza low poly.
static func tool(name: String) -> LowPoly:
	var b := LowPoly.new()
	var handle := Color("8a5a2b")
	var metal := Color("9aa0a6")
	b.add_box(Vector3(0.06, 0.06, 0.8), Vector3(0, -0.03, 0.2), handle)
	match name:
		"hoe":
			b.add_box(Vector3(0.28, 0.04, 0.12), Vector3(0, -0.2, 0.6), metal)
			b.add_box(Vector3(0.05, 0.2, 0.05), Vector3(0, -0.2, 0.6), metal)
		"sickle":
			b.add_box(Vector3(0.04, 0.04, 0.3), Vector3(0, 0.0, 0.62), metal)
			b.add_box(Vector3(0.04, 0.04, 0.22), Vector3(0.12, 0.0, 0.8), metal)
		"pickaxe":
			b.add_box(Vector3(0.7, 0.07, 0.07), Vector3(0, 0.0, 0.58), metal)
			b.add_pyramid(Vector3(0.1, 0.16, 0.1), Vector3(-0.38, 0.0, 0.58), metal)
		_:
			b.add_box(Vector3(0.05, 0.3, 0.2), Vector3(0, -0.15, 0.6), metal)
	return b

## Cuatro esquinas claras de una baldosa de 2 x 2 m (parcela disponible para comprar).
static func plot_corners() -> LowPoly:
	var b := LowPoly.new()
	var c := Color("d8d2a0")
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			b.add_box(Vector3(0.5, 0.04, 0.08), Vector3(sx * 0.72, 0, sz * 0.96), c)
			b.add_box(Vector3(0.08, 0.04, 0.5), Vector3(sx * 0.96, 0, sz * 0.72), c)
	return b

## Mano: un circulo flotante. Solo se muestra con la escopeta en la mano.
static func hand() -> LowPoly:
	var b := LowPoly.new()
	b.add_sphere(0.14, 3, 6, Vector3.ZERO, FUR_LIGHT)
	return b

## La escopeta va aparte (solo se ve cuando el jugador la saca).
static func shotgun() -> LowPoly:
	var b := LowPoly.new()
	b.add_box(Vector3(0.12, 0.14, 0.7), Vector3(0, -0.07, 0.15), Color("3a3a40"))
	b.add_box(Vector3(0.14, 0.12, 0.3), Vector3(0, -0.1, -0.1), Color("6b4a2b"))
	return b

static func enemy(id: String) -> LowPoly:
	var b := LowPoly.new()
	match id:
		"slime":
			var c := Color("6fcf6a")
			b.add_sphere(0.6, 4, 7, Vector3(0, 0.4, 0), c, Vector3(1.2, 0.8, 1.2))
			b.add_box(Vector3(0.12, 0.14, 0.05), Vector3(-0.2, 0.55, 0.6), Color.BLACK)
			b.add_box(Vector3(0.12, 0.14, 0.05), Vector3(0.2, 0.55, 0.6), Color.BLACK)
		"wolf":
			var c := Color("7d838c")
			b.add_box(Vector3(0.5, 0.5, 1.1), Vector3(0, 0.4, 0), c)
			b.add_box(Vector3(0.4, 0.4, 0.4), Vector3(0, 0.6, 0.65), c)
			b.add_box(Vector3(0.2, 0.18, 0.3), Vector3(0, 0.6, 0.95), Color("a9aeb5"))
			b.add_pyramid(Vector3(0.14, 0.2, 0.1), Vector3(-0.13, 1.0, 0.6), c)
			b.add_pyramid(Vector3(0.14, 0.2, 0.1), Vector3(0.13, 1.0, 0.6), c)
			for x in [-0.18, 0.18]:
				b.add_box(Vector3(0.14, 0.4, 0.14), Vector3(x, 0.0, 0.4), c)
				b.add_box(Vector3(0.14, 0.4, 0.14), Vector3(x, 0.0, -0.4), c)
			b.add_box(Vector3(0.12, 0.12, 0.5), Vector3(0, 0.7, -0.8), c)
			b.add_box(Vector3(0.08, 0.06, 0.04), Vector3(-0.1, 0.72, 0.86), Color("e8c23a"))
			b.add_box(Vector3(0.08, 0.06, 0.04), Vector3(0.1, 0.72, 0.86), Color("e8c23a"))
		"mushroom":
			b.add_cylinder(0.22, 0.28, 0.7, 6, Vector3.ZERO, Color("e9dcc3"))
			b.add_sphere(0.65, 4, 7, Vector3(0, 0.7, 0), Color("a3428f"), Vector3(1.0, 0.65, 1.0))
			b.add_box(Vector3(0.1, 0.12, 0.05), Vector3(-0.1, 0.38, 0.26), Color.BLACK)
			b.add_box(Vector3(0.1, 0.12, 0.05), Vector3(0.1, 0.38, 0.26), Color.BLACK)
		"scorpion":
			var c := Color("b8863a")
			b.add_box(Vector3(0.7, 0.28, 0.9), Vector3(0, 0.15, 0), c)
			for x in [-1, 1]:
				b.add_box(Vector3(0.14, 0.14, 0.5), Vector3(x * 0.5, 0.2, 0.6), c)
				b.add_pyramid(Vector3(0.3, 0.1, 0.3), Vector3(x * 0.5, 0.2, 0.95), Color("8a5f22"))
			b.add_box(Vector3(0.18, 0.3, 0.18), Vector3(0, 0.3, -0.55), c)
			b.add_box(Vector3(0.18, 0.18, 0.4), Vector3(0, 0.6, -0.4), c)
			b.add_pyramid(Vector3(0.18, 0.3, 0.18), Vector3(0, 0.6, -0.2), Color("d9482b"))
			b.add_box(Vector3(0.1, 0.08, 0.04), Vector3(-0.15, 0.3, 0.46), Color.BLACK)
			b.add_box(Vector3(0.1, 0.08, 0.04), Vector3(0.15, 0.3, 0.46), Color.BLACK)
		"ember":
			b.add_sphere(0.45, 4, 6, Vector3(0, 0.9, 0), Color("ff9a2e"))
			for a in 6:
				var ang := a * TAU / 6.0
				b.add_pyramid(Vector3(0.2, 0.35, 0.2), Vector3(cos(ang) * 0.4, 0.8, sin(ang) * 0.4), Color("e0441c"))
			b.add_box(Vector3(0.12, 0.1, 0.05), Vector3(-0.13, 0.95, 0.43), Color.BLACK)
			b.add_box(Vector3(0.12, 0.1, 0.05), Vector3(0.13, 0.95, 0.43), Color.BLACK)
		_:
			b.add_box(Vector3(0.7, 0.7, 0.7), Vector3(0, 0.0, 0), Color("c040c0"))
	return b

## stage 0 = brote de tierra, 3 = maduro.
static func crop(id: String, stage: int) -> LowPoly:
	var b := LowPoly.new()
	var c: Color = CROP_COLORS.get(id, Color("e8812a"))
	var green := Color("4f9a3f")
	stage = clampi(stage, 0, 3)
	if id == "wheat":
		_wheat_clump(b, stage)
		return b
	match stage:
		0:
			b.add_pyramid(Vector3(0.5, 0.12, 0.5), Vector3.ZERO, Color("5a3a22"))
		1:
			b.add_pyramid(Vector3(0.5, 0.12, 0.5), Vector3.ZERO, Color("5a3a22"))
			b.add_box(Vector3(0.06, 0.3, 0.06), Vector3(0, 0.1, 0), green)
		2:
			b.add_box(Vector3(0.06, 0.5, 0.06), Vector3(0, 0.0, 0), green)
			b.add_pyramid(Vector3(0.3, 0.3, 0.1), Vector3(0, 0.35, 0), green)
			b.add_pyramid(Vector3(0.1, 0.3, 0.3), Vector3(0, 0.35, 0), green)
		_:
			b.add_box(Vector3(0.06, 0.6, 0.06), Vector3(0, 0.0, 0), green)
			b.add_pyramid(Vector3(0.4, 0.3, 0.12), Vector3(0, 0.5, 0), green)
			b.add_pyramid(Vector3(0.12, 0.3, 0.4), Vector3(0, 0.5, 0), green)
			if id == "corn":
				b.add_cylinder(0.1, 0.1, 0.35, 5, Vector3(0.1, 0.25, 0), c)
			elif id == "pumpkin":
				b.add_sphere(0.28, 3, 6, Vector3(0.0, 0.2, 0.1), c, Vector3(1.2, 0.8, 1.2))
			elif id == "beet":
				b.add_sphere(0.2, 3, 6, Vector3(0, 0.12, 0.0), c)
			else:
				b.add_cylinder(0.12, 0.02, 0.4, 5, Vector3(0.0, 0.1, 0.0), c)
	return b

static func _wheat_clump(b: LowPoly, stage: int) -> void:
	var gold := Color("e0b43c")
	var pale := Color("a9b84a")
	var green := Color("5aa044")
	var spots := [Vector2(-0.12, -0.08), Vector2(0.1, -0.1), Vector2(-0.06, 0.11), Vector2(0.13, 0.08)]
	var heights := [0.2, 0.5, 0.95]
	for i in spots.size():
		var h: float = heights[maxi(stage - 1, 0)] * (0.85 + 0.1 * i) if stage > 0 else 0.1
		var col := green if stage <= 1 else (pale if stage == 2 else gold)
		b.add_pyramid(Vector3(0.09, h, 0.09), Vector3(spots[i].x, 0.0, spots[i].y), col)
		if stage == 3:
			b.add_box(Vector3(0.07, 0.22, 0.07), Vector3(spots[i].x, h - 0.1, spots[i].y), Color("c9922a"))

## Parcela entera de un cultivo: 3 x 3 matas repartidas en los surcos.
static func crop_field(id: String, stage: int) -> LowPoly:
	var b := LowPoly.new()
	var one := crop(id, stage)
	var scale := 1.0 if id == "wheat" else 1.5
	for ix in 3:
		for iz in 3:
			var jitter := Vector3(sin(ix * 7.0 + iz * 3.0) * 0.06, 0, cos(ix * 5.0 + iz * 11.0) * 0.06)
			var pos := Vector3((ix - 1) * 0.52, 0.0, (iz - 1) * 0.52) + jitter
			var basis := Basis(Vector3.UP, float(ix * 3 + iz) * 0.9).scaled(Vector3.ONE * scale)
			b.merge(one, Transform3D(basis, pos))
	return b

## Marco de madera, tierra y surcos de una parcela de 2 x 2 m. La base queda en y = 0.
static func plot_bed(watered: bool = false, tilled: bool = true) -> LowPoly:
	var b := LowPoly.new()
	var soil := Color("7a5a3a") if tilled else Color("a38a62")
	if watered:
		soil = Color("4f3924")
	b.add_box(Vector3(1.78, 0.1, 1.78), Vector3.ZERO, soil)
	if tilled:
		for i in 3:
			b.add_box(Vector3(1.6, 0.06, 0.22), Vector3(0, 0.1, (i - 1) * 0.52), soil.darkened(0.25))
	var wood := Color("8a5a2b")
	b.add_box(Vector3(2.0, 0.2, 0.1), Vector3(0, 0, -0.94), wood)
	b.add_box(Vector3(2.0, 0.2, 0.1), Vector3(0, 0, 0.94), wood)
	b.add_box(Vector3(0.1, 0.2, 1.78), Vector3(-0.94, 0, 0), wood)
	b.add_box(Vector3(0.1, 0.2, 1.78), Vector3(0.94, 0, 0), wood)
	return b

static func lantern() -> LowPoly:
	var b := LowPoly.new()
	b.add_box(Vector3(0.22, 0.04, 0.22), Vector3.ZERO, Color("2a2a2e"))
	b.add_box(Vector3(0.22, 0.04, 0.22), Vector3(0, 0.32, 0), Color("2a2a2e"))
	for p in [Vector2(-0.09, -0.09), Vector2(0.09, -0.09), Vector2(-0.09, 0.09), Vector2(0.09, 0.09)]:
		b.add_box(Vector3(0.03, 0.3, 0.03), Vector3(p.x, 0.04, p.y), Color("2a2a2e"))
	b.add_box(Vector3(0.14, 0.03, 0.03), Vector3(0, 0.38, 0), Color("2a2a2e"))
	return b

## Llama de la lampara: se dibuja con material emisivo.
static func flame() -> LowPoly:
	var b := LowPoly.new()
	b.add_pyramid(Vector3(0.12, 0.22, 0.12), Vector3(0, 0.06, 0), Color("ffc860"))
	return b

static func glow_node(lp: LowPoly) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = lp.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE, {"emission": 1.0}))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func flower(color: Color) -> LowPoly:
	var b := LowPoly.new()
	b.add_pyramid(Vector3(0.04, 0.38, 0.04), Vector3.ZERO, Color("4d9a3c"))
	b.add_box(Vector3(0.14, 0.05, 0.14), Vector3(0, 0.34, 0), color)
	b.add_box(Vector3(0.05, 0.06, 0.05), Vector3(0, 0.38, 0), Color("f4e27a"))
	return b

static func _rot(b: LowPoly, src: LowPoly, axis: Vector3, deg: float, pos: Vector3) -> void:
	b.merge(src, Transform3D(Basis(axis, deg_to_rad(deg)), pos))

static func prop(name: String) -> LowPoly:
	var b := LowPoly.new()
	match name:
		"barn":
			b.add_box(Vector3(5.0, 2.4, 4.0), Vector3.ZERO, Color("9a3b2e"))
			b.add_prism(Vector3(5.6, 1.7, 4.6), Vector3(0, 2.4, 0), Color("4d2a24"))
			b.add_box(Vector3(2.0, 2.0, 0.12), Vector3(0, 0.0, 2.03), Color("f0e6d0"))    # marco claro
			b.add_box(Vector3(1.7, 1.8, 0.14), Vector3(0, 0.0, 2.05), WOOD_DARK)          # portón
			b.add_box(Vector3(0.14, 1.8, 0.16), Vector3(0, 0.0, 2.07), Color("f0e6d0"))   # unión de hojas
			b.add_box(Vector3(0.9, 0.7, 0.1), Vector3(0, 2.5, 2.05), Color("e9d27a"))     # ventana del henil
		"hive":
			b.add_box(Vector3(0.1, 0.4, 0.1), Vector3(-0.3, 0.0, -0.3), WOOD_DARK)
			b.add_box(Vector3(0.1, 0.4, 0.1), Vector3(0.3, 0.0, 0.3), WOOD_DARK)
			b.add_box(Vector3(0.1, 0.4, 0.1), Vector3(-0.3, 0.0, 0.3), WOOD_DARK)
			b.add_box(Vector3(0.1, 0.4, 0.1), Vector3(0.3, 0.0, -0.3), WOOD_DARK)
			b.add_box(Vector3(0.8, 0.5, 0.8), Vector3(0, 0.4, 0), Color("e0b84a"))
			b.add_box(Vector3(0.9, 0.12, 0.9), Vector3(0, 0.9, 0), Color("b8862b"))
			b.add_box(Vector3(0.18, 0.12, 0.05), Vector3(0, 0.5, 0.41), Color("2a1a0a"))
		"grass_tall":
			var blade2 := LowPoly.new()
			blade2.add_pyramid(Vector3(0.16, 1.0, 0.05), Vector3.ZERO, Color("4f9a34"))
			for i in 6:
				var lean2 := Basis(Vector3.UP, deg_to_rad(i * 61.0)) * Basis(Vector3.RIGHT, deg_to_rad(8 + i * 3))
				b.merge(blade2, Transform3D(lean2, Vector3(cos(i * 1.7) * 0.14, 0, sin(i * 1.7) * 0.14)))
		"house":
			b.add_box(Vector3(4.0, 2.2, 3.4), Vector3.ZERO, Color("b08a5a"))
			b.add_prism(Vector3(4.6, 1.5, 4.0), Vector3(0, 2.2, 0), Color("8c3b2e"))
			b.add_box(Vector3(0.9, 1.5, 0.1), Vector3(0.6, 0.0, 1.72), WOOD_DARK)
			b.add_box(Vector3(0.7, 0.6, 0.1), Vector3(-1.1, 1.0, 1.72), Color("e9d27a"))
		"box":
			b.add_box(Vector3(1.4, 0.9, 1.0), Vector3.ZERO, WOOD)
			b.add_box(Vector3(1.5, 0.12, 1.1), Vector3(0, 0.9, 0), WOOD_DARK)
			b.add_box(Vector3(0.5, 0.05, 0.4), Vector3(0, 1.02, 0), Color("e6c643"))
		"chest":
			b.add_box(Vector3(1.2, 0.7, 0.8), Vector3.ZERO, WOOD_DARK)
			b.add_prism(Vector3(1.2, 0.35, 0.8), Vector3(0, 0.7, 0), WOOD)
			b.add_box(Vector3(0.2, 0.25, 0.05), Vector3(0, 0.45, 0.42), Color("d9b33a"))
		"fence":
			b.add_box(Vector3(0.16, 1.0, 0.16), Vector3(-0.9, 0.0, 0), WOOD_DARK)
			b.add_box(Vector3(0.16, 1.0, 0.16), Vector3(0.9, 0.0, 0), WOOD_DARK)
			b.add_box(Vector3(2.0, 0.14, 0.08), Vector3(0, 0.3, 0), WOOD)
			b.add_box(Vector3(2.0, 0.14, 0.08), Vector3(0, 0.7, 0), WOOD)
		"gate":
			b.add_box(Vector3(0.24, 1.6, 0.24), Vector3(0, 0.0, -1.2), WOOD_DARK)
			b.add_box(Vector3(0.24, 1.6, 0.24), Vector3(0, 0.0, 1.2), WOOD_DARK)
			b.add_box(Vector3(0.2, 0.2, 2.6), Vector3(0, 1.6, 0), WOOD)
			b.add_box(Vector3(0.5, 0.3, 0.1), Vector3(0, 1.3, 0.0), Color("d9b33a"))
		"tree":
			b.add_cylinder(0.25, 0.2, 1.2, 5, Vector3.ZERO, WOOD_DARK)
			b.add_cylinder(1.2, 0.5, 1.6, 6, Vector3(0, 0.9, 0), LEAF)
			b.add_cylinder(0.9, 0.0, 1.6, 6, Vector3(0, 2.1, 0), LEAF.lightened(0.1))
		"rock":
			b.add_cylinder(0.85, 0.5, 0.6, 6, Vector3.ZERO, STONE)
			b.add_cylinder(0.5, 0.18, 0.4, 5, Vector3(0.1, 0.5, 0.05), STONE.lightened(0.12))
		"bush":
			b.add_cylinder(0.8, 0.45, 0.55, 7, Vector3.ZERO, LEAF)
			b.add_cylinder(0.5, 0.15, 0.45, 6, Vector3(0.1, 0.45, 0.0), LEAF.lightened(0.12))
		"grass":
			var blade := LowPoly.new()
			blade.add_pyramid(Vector3(0.12, 0.55, 0.03), Vector3.ZERO, Color("3f8a2c"))
			for i in 4:
				var lean := Basis(Vector3.UP, deg_to_rad(i * 47.0)) * Basis(Vector3.RIGHT, deg_to_rad(10 + i * 4))
				b.merge(blade, Transform3D(lean, Vector3(cos(i * 1.9) * 0.1, 0, sin(i * 1.9) * 0.1)))
		"flower":
			return flower(Color("f2c744"))
		"log":
			var cyl := LowPoly.new()
			cyl.add_cylinder(0.3, 0.27, 2.2, 6, Vector3(0, -1.1, 0), Color("6e4a2a"))
			_rot(b, cyl, Vector3(0, 0, 1), 90, Vector3(0, 0.3, 0))
			b.add_box(Vector3(0.12, 0.12, 0.5), Vector3(0.3, 0.45, 0.2), Color("6e4a2a"))
		"stump":
			b.add_cylinder(0.38, 0.32, 0.5, 6, Vector3.ZERO, Color("6e4a2a"))
			b.add_cylinder(0.3, 0.3, 0.02, 6, Vector3(0, 0.5, 0), Color("b58a55"))
		"pebbles":
			b.add_sphere(0.16, 2, 5, Vector3(0, 0.08, 0), Color("6c7075"), Vector3(1.2, 0.7, 1.0))
			b.add_sphere(0.11, 2, 5, Vector3(0.28, 0.05, 0.1), Color("585c61"), Vector3(1.2, 0.7, 1.0))
			b.add_sphere(0.09, 2, 5, Vector3(-0.2, 0.04, 0.2), Color("7d8187"), Vector3(1.1, 0.7, 1.0))
		"hay":
			b.add_box(Vector3(1.1, 0.75, 0.8), Vector3.ZERO, Color("d6b24a"))
			b.add_box(Vector3(0.1, 0.78, 0.82), Vector3(-0.25, 0, 0), Color("8b6a2c"))
			b.add_box(Vector3(0.1, 0.78, 0.82), Vector3(0.25, 0, 0), Color("8b6a2c"))
		"barrel":
			b.add_cylinder(0.38, 0.38, 0.9, 7, Vector3.ZERO, WOOD)
			b.add_cylinder(0.4, 0.4, 0.07, 7, Vector3(0, 0.15, 0), Color("3a3a40"))
			b.add_cylinder(0.4, 0.4, 0.07, 7, Vector3(0, 0.65, 0), Color("3a3a40"))
		"bench":
			b.add_box(Vector3(1.6, 0.1, 0.5), Vector3(0, 0.45, 0), WOOD)
			b.add_box(Vector3(0.12, 0.45, 0.4), Vector3(-0.65, 0, 0), WOOD_DARK)
			b.add_box(Vector3(0.12, 0.45, 0.4), Vector3(0.65, 0, 0), WOOD_DARK)
			b.add_box(Vector3(1.6, 0.4, 0.08), Vector3(0, 0.55, -0.22), WOOD)
		"scarecrow":
			b.add_box(Vector3(0.1, 1.9, 0.1), Vector3.ZERO, WOOD_DARK)
			b.add_box(Vector3(1.4, 0.1, 0.1), Vector3(0, 1.25, 0), WOOD_DARK)
			b.add_box(Vector3(0.5, 0.6, 0.3), Vector3(0, 0.85, 0), Color("b8453a"))
			b.add_sphere(0.25, 3, 6, Vector3(0, 1.95, 0), Color("d9c08a"))
			b.add_cylinder(0.38, 0.38, 0.04, 6, Vector3(0, 2.1, 0), Color("6b4a24"))
			b.add_cylinder(0.22, 0.12, 0.3, 6, Vector3(0, 2.14, 0), Color("6b4a24"))
			b.add_box(Vector3(0.2, 0.3, 0.06), Vector3(-0.6, 0.95, 0), Color("d9c08a"))
		"lamp_post":
			b.add_cylinder(0.07, 0.06, 2.0, 5, Vector3.ZERO, Color("3a3a40"))
			b.merge(lantern(), Transform3D(Basis.IDENTITY, Vector3(0, 2.0, 0)))
		"well":
			b.add_cylinder(0.95, 0.9, 0.75, 8, Vector3.ZERO, STONE)
			b.add_cylinder(0.62, 0.62, 0.02, 8, Vector3(0, 0.84, 0), Color("22303a"))
			b.add_box(Vector3(0.12, 1.5, 0.12), Vector3(-0.85, 0.7, 0), WOOD_DARK)
			b.add_box(Vector3(0.12, 1.5, 0.12), Vector3(0.85, 0.7, 0), WOOD_DARK)
			b.add_prism(Vector3(2.0, 0.5, 1.3), Vector3(0, 2.15, 0), Color("8c3b2e"))
		"stepping_stone":
			b.add_cylinder(0.45, 0.4, 0.09, 6, Vector3.ZERO, Color("6f7378"))
		"sign":
			b.add_box(Vector3(0.1, 1.0, 0.1), Vector3.ZERO, WOOD_DARK)
			b.add_box(Vector3(0.9, 0.4, 0.07), Vector3(0, 0.75, 0), WOOD)
		_:
			b.add_box(Vector3(0.8, 0.8, 0.8), Vector3.ZERO, Color("c040c0"))
	return b

static func pickup(item: String) -> LowPoly:
	var b := LowPoly.new()
	var c: Color = ITEM_COLORS.get(item, Color.WHITE)
	match item:
		"crystal":
			b.add_pyramid(Vector3(0.3, 0.5, 0.3), Vector3(0, 0.3, 0), c)
			b.add_pyramid(Vector3(0.3, 0.2, 0.3), Vector3(0, 0.3, 0), c.darkened(0.3))
		"wood":
			b.add_cylinder(0.12, 0.12, 0.6, 5, Vector3(0, 0.15, 0), c)
		"herb":
			b.add_pyramid(Vector3(0.3, 0.3, 0.1), Vector3(0, 0.0, 0), c)
			b.add_pyramid(Vector3(0.1, 0.3, 0.3), Vector3(0, 0.0, 0), c)
		_:
			b.add_sphere(0.2, 3, 5, Vector3(0, 0.25, 0), c)
	return b

static func pellet() -> LowPoly:
	var b := LowPoly.new()
	b.add_box(Vector3(0.12, 0.12, 0.12), Vector3(0, -0.06, 0), Color("ffd966"))
	return b
