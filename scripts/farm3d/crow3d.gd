extends Node3D
## Cuervo decorativo: se posa en el espantapajaros, ladea la cabeza, de vez en cuando levanta el
## vuelo, da unas vueltas y vuelve a posarse. No hace dano ni se come nada.

const Models = preload("res://scripts/gfx/models.gd")
const LowPoly = preload("res://scripts/gfx/lowpoly.gd")
const Ps1Material = preload("res://scripts/gfx/ps1_material.gd")
const Ps1Textures = preload("res://scripts/gfx/ps1_textures.gd")

const FLY_SPEED := 4.0
const SIZE := 0.7

var perch := Vector3.ZERO    # donde se posa ahora (mundo)
var perches: Array = []      # todos los sitios donde puede posarse
var orbit_center := Vector3.ZERO
var _state := "perched"      # perched, takeoff, orbit, landing
var _wait := 6.0
var _t := 0.0
var _angle := 0.0
var _body: Node3D
var _wings: Array = []
var _head: Node3D
var _away := Vector3.ZERO     # punto lejano al que se va (o de donde vuelve)
var _rng := RandomNumberGenerator.new()

## `spots`: sitios donde se posa (espantapajaros, troncos, rocas...); empieza en el `first`-esimo.
func setup(spots: Array, first: int, delay: float) -> void:
	perches = spots
	perch = spots[first]
	orbit_center = perch
	_wait = delay

func _ready() -> void:
	_rng.randomize()
	position = perch
	var ink := Color("15151a")
	scale = Vector3.ONE * SIZE
	_body = Node3D.new()
	add_child(_body)
	_body.add_child(_part(_box(Vector3(0.28, 0.24, 0.5), Vector3(0, 0.16, 0), ink)))
	_body.add_child(_part(_box(Vector3(0.12, 0.05, 0.3), Vector3(0, 0.15, -0.38), Color("24242c"))))
	_head = Node3D.new()
	_head.position = Vector3(0, 0.3, 0.26)
	_head.add_child(_part(_box(Vector3(0.2, 0.2, 0.2), Vector3(0, 0.0, 0.0), ink)))
	_head.add_child(_part(_box(Vector3(0.07, 0.07, 0.2), Vector3(0, -0.02, 0.18), Color("b8a24a"))))
	_body.add_child(_head)
	for side in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(side * 0.14, 0.24, 0.0)
		w.add_child(_part(_box(Vector3(0.46, 0.04, 0.3), Vector3(side * 0.23, 0, 0), Color("1f1f26"))))
		_body.add_child(w)
		_wings.append(w)
	_fold()

func _box(size: Vector3, pos: Vector3, color: Color) -> LowPoly:
	var b := LowPoly.new()
	b.add_box(size, pos, color)
	return b

func _part(lp: LowPoly) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = lp.build(Ps1Material.make(Ps1Textures.white(Color.WHITE), Color.WHITE))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## Alas plegadas contra el cuerpo (posado): cortas y pegadas, no abiertas.
func _fold() -> void:
	_wings[0].rotation.z = 0.5
	_wings[1].rotation.z = -0.5
	for w in _wings:
		w.scale = Vector3(0.4, 1.0, 1.0)

func _process(delta: float) -> void:
	_t += delta
	match _state:
		"perched":
			_head.rotation.y = sin(_t * 0.9) * 0.5 * (1.0 if fmod(_t, 7.0) < 3.0 else 0.2)
			_head.rotation.x = absf(sin(_t * 5.0)) * 0.25 if fmod(_t, 11.0) < 1.2 else 0.0   # picotea
			_wait -= delta
			if _wait <= 0.0:
				_state = "takeoff"
				_t = 0.0
				_choose_perch()
		"takeoff":
			_flap(delta)
			global_position = global_position.lerp(orbit_center + Vector3(2.0, 3.0, 0), 1.0 - exp(-1.6 * delta))
			if _t > 1.4:
				_state = "orbit"
				_t = 0.0
				_angle = 0.0
		"orbit":
			_flap(delta)
			_angle += delta * 0.9
			var target := orbit_center + Vector3(cos(_angle) * 2.5, 3.0 + sin(_angle * 2.0) * 0.3, sin(_angle) * 2.5)
			var to := target - global_position
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 1.0 - exp(-5.0 * delta))
			global_position = target
			if _t > _rng.randf_range(3.0, 5.0):
				_t = 0.0
				if _rng.randf() < 0.4:
					# A veces se va lejos de la granja y tarda en volver.
					var a := _rng.randf() * TAU
					_away = orbit_center + Vector3(cos(a), 0, sin(a)) * 70.0 + Vector3(0, 9.0, 0)
					_state = "leaving"
				else:
					_state = "landing"
		"leaving":
			_flap(delta)
			var tl := _away - global_position
			rotation.y = lerp_angle(rotation.y, atan2(tl.x, tl.z), 1.0 - exp(-5.0 * delta))
			global_position += tl.normalized() * minf(7.0 * delta, tl.length())
			if tl.length() < 1.0:
				visible = false
				_state = "gone"
				_wait = _rng.randf_range(25.0, 60.0)
		"gone":
			_wait -= delta
			if _wait <= 0.0:
				_choose_perch()
				var b := _rng.randf() * TAU
				global_position = perch + Vector3(cos(b), 0, sin(b)) * 70.0 + Vector3(0, 9.0, 0)
				visible = true
				_state = "landing"
		"landing":
			_flap(delta)
			var to := perch - global_position
			if to.length() < 0.08:
				global_position = perch
				_state = "perched"
				_wait = _rng.randf_range(20.0, 45.0)
				orbit_center = perch
				_fold()
				_body.rotation = Vector3.ZERO
			else:
				rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 1.0 - exp(-6.0 * delta))
				global_position += to.normalized() * minf(FLY_SPEED * delta, to.length())

## Elige otro sitio para posarse (distinto del actual) y orbita entre los dos.
func _choose_perch() -> void:
	if perches.size() < 2:
		return
	var old := perch
	while perch == old:
		perch = perches[_rng.randi() % perches.size()]
	orbit_center = (old + perch) * 0.5

func _flap(_delta: float) -> void:
	for w in _wings:
		w.scale = Vector3.ONE
	var a := sin(_t * 22.0) * 0.8
	_wings[0].rotation.z = -a
	_wings[1].rotation.z = a
