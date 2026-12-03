extends RefCounted
## Registra las acciones de entrada (teclado para pruebas en PC; el movil usa botones tactiles).

const KEYS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"shoot": [KEY_SPACE],
	"interact": [KEY_E],
	"lamp": [KEY_Q],
	"equip": [KEY_R],
	"inventory": [KEY_I],
	"parry": [KEY_SHIFT, KEY_C],
}

static func ensure() -> void:
	for action in KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
			for k in KEYS[action]:
				var ev := InputEventKey.new()
				ev.physical_keycode = k
				InputMap.action_add_event(action, ev)
