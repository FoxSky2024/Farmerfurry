extends SceneTree
## Ejecuta todas las pruebas: godot --headless --path . --script tests/run_all.gd

func _init() -> void:
	var failed := 0
	var passed := 0
	var dir := DirAccess.open("res://tests")
	var files: Array[String] = []
	for f in dir.get_files():
		if f.begins_with("test_") and f.ends_with(".gd") and f != "test_base.gd":
			files.append(f)
	files.sort()
	for f in files:
		var script: GDScript = load("res://tests/" + f)
		if script == null or not script.can_instantiate():
			failed += 1
			print("FAIL %s -> no se pudo cargar el script de prueba" % f)
			continue
		var probe = script.new()
		for m in probe.get_method_list():
			var name: String = m["name"]
			if not name.begins_with("test_"):
				continue
			var t = script.new()
			t.call(name)
			if t.failures.is_empty():
				passed += 1
				print("PASS %s.%s" % [f.get_basename(), name])
			else:
				failed += 1
				for msg in t.failures:
					print("FAIL %s.%s -> %s" % [f.get_basename(), name, msg])
	print("TOTAL %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
