extends Node
## Director del juego: granja <-> campos de expedicion <-> pantalla de resultado.

const InputSetup = preload("res://scripts/core/input_setup.gd")
const Expedition = preload("res://scripts/run/expedition.gd")
const GameData = preload("res://scripts/core/game_data.gd")
const FarmScene = preload("res://scenes/farm/farm.tscn")
const FieldScene = preload("res://scenes/field/field.tscn")
const ResultScreen = preload("res://scripts/ui/result_screen.gd")

var _current: Node

func _ready() -> void:
	InputSetup.ensure()
	if Expedition.is_active(GameState.state):
		_show_field()
	else:
		_show_farm()

func _swap(node: Node) -> void:
	if is_instance_valid(_current):
		_current.queue_free()
	_current = node
	add_child(node)

func _show_farm(message: String = "") -> void:
	var farm := FarmScene.instantiate()
	farm.expedition_requested.connect(_begin_expedition)
	_swap(farm)
	if message != "":
		farm.hud.toast(message, 3.0)

func _begin_expedition() -> void:
	GameState.state = Expedition.begin(GameState.state, randi())
	GameState.save_game()
	_show_field()

func _show_field() -> void:
	var field := FieldScene.instantiate()
	field.cleared.connect(_on_cleared)
	field.player_died.connect(_on_died)
	_swap(field)

func _on_cleared() -> void:
	var r := Expedition.advance_field(GameState.state)
	if r["done"]:
		_finish(true)
	else:
		GameState.state = r["state"]
		GameState.save_game()
		_show_field()

func _on_died() -> void:
	# Pequena pausa para ver el golpe antes de la pantalla de resultado.
	await get_tree().create_timer(0.8).timeout
	_finish(false)

func _loot_lines(pack: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id in pack:
		var nm: String = GameData.items().get(id, GameData.crops().get(id, {})).get("name", id)
		out.append("%s ×%d" % [nm, pack[id]])
	return out

func _finish(survived: bool) -> void:
	var pack: Dictionary = GameState.state["expedition"]["backpack"]
	var screen := ResultScreen.new()
	if survived:
		screen.title_text = "¡Volviste a casa!"
		screen.accent = Color("e8c24a")
		screen.lines = _loot_lines(pack) if not pack.is_empty() else ["Volviste con las manos vacías"]
		GameState.state = Expedition.finish_survived(GameState.state)
	else:
		screen.title_text = "Te desmayaste…"
		var lost: Array[String] = ["Perdiste la mochila:"]
		lost.append_array(_loot_lines(pack) if not pack.is_empty() else ["(estaba vacía)"] as Array[String])
		screen.lines = lost
		GameState.state = Expedition.finish_dead(GameState.state)
	GameState.save_game()
	if is_instance_valid(_current):
		_current.queue_free()
	_current = screen
	add_child(screen)
	screen.continue_pressed.connect(func() -> void:
		screen.queue_free()
		_show_farm("Día %d" % GameState.state["day"]))
