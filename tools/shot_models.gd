extends Node
## Catalogo de modelos. xvfb-run godot --path . res://tools/shot_models.tscn -- salida.png [crt]

const Models = preload("res://scripts/gfx/models.gd")
const GameView = preload("res://scripts/gfx/game_view.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Crt.set_and_save(args.size() > 1)
	var gv: Control = GameView.new()
	add_child(gv)
	await get_tree().process_frame
	gv.set_fog(Color("9aa5a8"), 30.0, 80.0)
	var ground := LowPoly.new()
	ground.add_box(Vector3(60, 0.2, 60), Vector3(0, -0.2, 0), Color.WHITE)
	var gm := MeshInstance3D.new()
	gm.mesh = ground.build(Ps1Material.make(Ps1Textures.ground(Color.WHITE), Color.WHITE, {"world_uv": 1.0}))
	gv.world.add_child(gm)
	var rows := [
		[Models.cat(), Models.enemy("slime"), Models.enemy("wolf"), Models.enemy("mushroom"), Models.enemy("scorpion"), Models.enemy("ember")],
		[Models.crop("carrot", 0), Models.crop("carrot", 1), Models.crop("pumpkin", 2), Models.crop("pumpkin", 3), Models.crop("corn", 3), Models.crop("beet", 3), Models.pickup("crystal"), Models.pickup("wood")],
		[Models.prop("house"), Models.prop("box"), Models.prop("chest"), Models.prop("fence"), Models.prop("gate"), Models.prop("tree"), Models.prop("rock"), Models.prop("bush")],
	]
	for r in rows.size():
		for i in rows[r].size():
			var mi := Models.node(rows[r][i])
			mi.position = Vector3((i - rows[r].size() / 2.0) * 3.2, 0, r * -4.5)
			gv.world.add_child(mi)
	gv.fixed_time = 0.5
	var cam := Camera3D.new()
	cam.position = Vector3(-8, 5, 5)
	cam.rotation_degrees = Vector3(-25, 0, 0)
	cam.fov = 40
	gv.world.add_child(cam)
	cam.current = true
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(args[0])
	print("captura ", args[0])
	get_tree().quit()
