extends Node3D
## Captura del marcador de aterrizaje. args: salida.png
func _ready() -> void:
	var cam := Camera3D.new(); add_child(cam); cam.position = Vector3(0, 5, 2.5); cam.look_at(Vector3.ZERO)
	var g := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(20, 20); g.mesh = p; add_child(g)
	var m = load("res://scripts/combat/landing_marker.gd").new(); add_child(m); m.progress = 0.6
	await get_tree().create_timer(0.5).timeout
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
