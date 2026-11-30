extends Node
## Prueba del motor grafico: unos cuerpos low poly con niebla y CRT. xvfb-run godot --path . res://tools/shot_gfx.tscn -- salida.png

const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")
const GameView = preload("res://scripts/gfx/game_view.gd")

func _ready() -> void:
	var gv: Control = GameView.new()
	add_child(gv)
	await get_tree().process_frame
	gv.set_fog(Color("9aa5a8"), 5.0, 26.0)
	var ground := LowPoly.new()
	ground.add_box(Vector3(60, 0.2, 60), Vector3(0, -0.1, 0), Color.WHITE)
	var gm := MeshInstance3D.new()
	gm.mesh = ground.build(Ps1Material.make(Ps1Textures.ground(Color.WHITE), Color.WHITE, {"world_uv": 1.0}))
	gv.world.add_child(gm)
	for i in 14:
		var b := LowPoly.new()
		b.add_cylinder(0.25, 0.25, 1.2, 5, Vector3.ZERO, Color("7a5428"))
		b.add_cylinder(1.1, 0.0, 2.6, 6, Vector3(0, 1.0, 0), Color("356338"))
		var mi := MeshInstance3D.new()
		mi.mesh = b.build(Ps1Material.make(Ps1Textures.white(Color.WHITE)))
		mi.position = Vector3(-10 + (i % 5) * 5.0, 0, -4 - (i / 5) * 6.0)
		gv.world.add_child(mi)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 7, 8)
	cam.rotation_degrees = Vector3(-38, 0, 0)
	cam.fov = 55
	gv.world.add_child(cam)
	cam.current = true
	await get_tree().create_timer(1.0).timeout
	var out: String = OS.get_cmdline_user_args()[0]
	get_viewport().get_texture().get_image().save_png(out)
	print("captura ", out)
	get_tree().quit()
