extends RefCounted
## Recursos de la granja que se recogen con herramientas: pasto (hoz), rocas (pico) y arboles (hacha).
## Cada uno es un nodo propio con id estable ("tree:3") para recordar cuales ya se cortaron.

const Models = preload("res://scripts/gfx/models.gd")
const Tools = preload("res://scripts/farm/tools.gd")
const FarmDetails = preload("res://scripts/farm3d/farm_details.gd")

const SEED := 777001
const COUNTS := {"grass": 46, "rock": 9, "tree": 8}
const AREA := Rect2(2.0, 2.0, 24.0, 16.0)

var entries: Array = []   # {id, kind, node, hits}

func build(world: Node3D, removed: Array, floor_top: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var taken: Array[Vector2] = []
	for kind in COUNTS:
		for i in COUNTS[kind]:
			var p := _free_spot(rng, taken, 1.6 if kind != "grass" else 0.9)
			var id := "%s:%d" % [kind, i]   # la posicion se sortea siempre, haya o no sido cortado
			if id in removed:
				continue
			var root := Node3D.new()
			root.position = Vector3(p.x, floor_top, p.y)
			root.rotation.y = rng.randf() * TAU
			var model: String = "grass_tall" if kind == "grass" else kind
			var s: float = rng.randf_range(0.9, 1.3) if kind != "tree" else rng.randf_range(1.1, 1.6)
			var mesh := Models.node(Models.prop(model), "white")
			mesh.scale = Vector3.ONE * s
			root.add_child(mesh)
			if kind != "grass":
				var body := StaticBody3D.new()
				var col := CollisionShape3D.new()
				var shape := BoxShape3D.new()
				shape.size = Vector3(1.0, 2.0, 1.0) * (0.8 if kind == "rock" else 0.6) * s
				col.shape = shape
				col.position.y = 1.0
				body.add_child(col)
				root.add_child(body)
			world.add_child(root)
			entries.append({"id": id, "kind": kind, "node": root, "hits": 0})

func _free_spot(rng: RandomNumberGenerator, taken: Array[Vector2], gap: float) -> Vector2:
	for _try in 60:
		var p := Vector2(rng.randf_range(AREA.position.x, AREA.end.x), rng.randf_range(AREA.position.y, AREA.end.y))
		var ok := true
		for r in FarmDetails.KEEP_CLEAR:
			if r.grow(0.6).has_point(p):
				ok = false
				break
		if ok:
			for q in taken:
				if q.distance_to(p) < gap:
					ok = false
					break
		if ok:
			taken.append(p)
			return p
	taken.append(Vector2(-50, -50))
	return Vector2(-50, -50)

## El recurso que sirve a esta herramienta mas cercano a `probe` (x, z) dentro de `radius`.
func nearest(probe: Vector3, tool: String, radius: float) -> Dictionary:
	var best := {}
	var best_d := radius
	for e in entries:
		if not is_instance_valid(e["node"]) or not Tools.works_on(tool, e["kind"]):
			continue
		var d := Vector2(probe.x, probe.z).distance_to(Vector2(e["node"].position.x, e["node"].position.z))
		if d < best_d:
			best_d = d
			best = e
	return best

## Quita los recursos que estorban en `rect` (x, z) y devuelve sus ids, para recordarlos como quitados.
func clear_rect(rect: Rect2) -> Array:
	var ids: Array = []
	for e in entries.duplicate():
		if is_instance_valid(e["node"]) and rect.has_point(Vector2(e["node"].position.x, e["node"].position.z)):
			ids.append(e["id"])
			e["node"].queue_free()
			entries.erase(e)
	return ids

## Un golpe. Devuelve true si el recurso se acabo (y se quita del mundo).
func hit(e: Dictionary) -> bool:
	e["hits"] += 1
	var node: Node3D = e["node"]
	if e["hits"] >= Tools.hits_needed(e["kind"]):
		entries.erase(e)
		node.queue_free()
		return true
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector3(1.15, 0.85, 1.15), 0.05)
	tw.tween_property(node, "scale", Vector3.ONE, 0.12)
	return false
