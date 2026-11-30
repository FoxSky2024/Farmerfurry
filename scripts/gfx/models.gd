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
const STONE := Color("8a8f94")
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
	b.add_box(Vector3(0.22, 0.5, 0.26), Vector3(-0.17, 0.0, 0.0), FUR)      # piernas
	b.add_box(Vector3(0.22, 0.5, 0.26), Vector3(0.17, 0.0, 0.0), FUR)
	b.add_box(Vector3(0.26, 0.1, 0.38), Vector3(-0.17, 0.0, 0.06), FUR_LIGHT) # pies
	b.add_box(Vector3(0.26, 0.1, 0.38), Vector3(0.17, 0.0, 0.06), FUR_LIGHT)
	b.add_box(Vector3(0.62, 0.6, 0.38), Vector3(0, 0.5, 0), FUR)             # torso
	b.add_box(Vector3(0.2, 0.5, 0.2), Vector3(-0.42, 0.55, 0.0), FUR)        # brazos
	b.add_box(Vector3(0.2, 0.5, 0.2), Vector3(0.42, 0.55, 0.0), FUR)
	b.add_box(Vector3(0.72, 0.16, 0.48), Vector3(0, 1.0, 0), SCARF)          # bufanda
	b.add_box(Vector3(0.16, 0.5, 0.1), Vector3(-0.2, 0.62, -0.26), SCARF)    # cola de la bufanda
	b.add_sphere(0.36, 4, 6, Vector3(0, 1.45, 0.02), FUR, Vector3(1.1, 0.95, 1.0))  # cabeza
	b.add_pyramid(Vector3(0.2, 0.3, 0.14), Vector3(-0.22, 1.7, 0.0), FUR)     # orejas
	b.add_pyramid(Vector3(0.2, 0.3, 0.14), Vector3(0.22, 1.7, 0.0), FUR)
	b.add_box(Vector3(0.1, 0.08, 0.04), Vector3(-0.14, 1.42, 0.34), EYE)     # ojos
	b.add_box(Vector3(0.1, 0.08, 0.04), Vector3(0.14, 1.42, 0.34), EYE)
	b.add_box(Vector3(0.1, 0.1, 0.18), Vector3(0.0, 0.2, -0.28), FUR)        # cola
	b.add_box(Vector3(0.1, 0.5, 0.1), Vector3(0.0, 0.3, -0.38), FUR)
	b.add_box(Vector3(0.12, 0.14, 0.7), Vector3(0.42, 0.85, 0.35), Color("3a3a40"))  # escopeta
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

static func prop(name: String) -> LowPoly:
	var b := LowPoly.new()
	match name:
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
			b.add_sphere(0.8, 3, 6, Vector3(0, 0.3, 0), STONE, Vector3(1.2, 0.7, 1.0))
		"bush":
			b.add_sphere(0.6, 3, 6, Vector3(0, 0.3, 0), LEAF, Vector3(1.2, 0.8, 1.2))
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
