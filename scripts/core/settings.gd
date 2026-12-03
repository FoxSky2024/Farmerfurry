extends Node
## Autoload: ajustes del juego. Envuelve la logica pura de SettingsData y la guarda en user://settings.cfg.

const SettingsData = preload("res://scripts/core/settings_data.gd")
const PATH := "user://settings.cfg"

signal changed

var data: Dictionary = SettingsData.defaults()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(PATH) and cfg.load(PATH) == OK:
		var loaded := {}
		for k in cfg.get_section_keys("game"):
			loaded[k] = cfg.get_value("game", k)
		loaded["crt"] = cfg.get_value("video", "crt", loaded.get("crt", true))
		data = SettingsData.merge(loaded)

func apply(new_data: Dictionary, save := true) -> void:
	data = new_data
	if save:
		_save()
	changed.emit()

func step(key: String, dir: int) -> void:
	apply(SettingsData.step(data, key, dir))

func toggle(key: String) -> void:
	apply(SettingsData.toggle(data, key))

func button_center(name: String, default: Vector2) -> Vector2:
	return SettingsData.button_center(data, name, default)

func button_scale(name: String) -> float:
	return SettingsData.button_scale(data, name)

func _save() -> void:
	var cfg := ConfigFile.new()
	for k in data:
		cfg.set_value("game", k, data[k])
	cfg.set_value("video", "crt", data["crt"])
	cfg.save(PATH)
