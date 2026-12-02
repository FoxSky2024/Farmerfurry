extends "res://tests/test_base.gd"

const Fx3D = preload("res://scripts/gfx/fx3d.gd")

func test_every_preset_is_complete() -> void:
	for k in Fx3D.PRESETS:
		var d: Dictionary = Fx3D.PRESETS[k]
		for f in ["color", "count", "speed", "life", "size", "gravity"]:
			assert_true(d.has(f), "%s sin %s" % [k, f])
		assert_true(d["life"] > 0.0 and d["count"] > 0, "%s con valores utiles" % k)

func test_unknown_kind_falls_back_to_sparks() -> void:
	assert_eq(Fx3D.preset("nada"), Fx3D.PRESETS["spark"], "plan b")

func test_burst_creates_a_one_shot_emitter() -> void:
	var holder := Node3D.new()
	var p := Fx3D.burst(holder, Vector3(1, 2, 3), "dirt")
	assert_true(p.one_shot and p.emitting, "una rafaga")
	assert_eq(p.amount, Fx3D.PRESETS["dirt"]["count"], "cantidad del preset")
	assert_eq(Fx3D.burst(holder, Vector3.ZERO, "dirt", 0.0).amount, 3, "nunca menos de 3")
	holder.free()
