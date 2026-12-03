extends Node
## Autoload: estado vivo de la partida y su guardado en user://save.json.

const SaveGame = preload("res://scripts/core/save_game.gd")
const SAVE_PATH := "user://save.json"

const DayCycle = preload("res://scripts/world/day_cycle.gd")

var state: Dictionary = SaveGame.default_state()

func _ready() -> void:
	load_game()

func _process(delta: float) -> void:
	state["time"] = DayCycle.advance_time(float(state.get("time", 0.0)), delta)
	state["clock"] = DayCycle.clock_at(float(state["time"]))

func load_game() -> void:
	state = SaveGame.read_file(SAVE_PATH)

func save_game() -> void:
	SaveGame.write_file(SAVE_PATH, state)

func new_game() -> void:
	state = SaveGame.default_state()
	save_game()

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func _notification(what: int) -> void:
	# Al pausar o cerrar la app se guarda, para no perder la expedicion en curso.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
