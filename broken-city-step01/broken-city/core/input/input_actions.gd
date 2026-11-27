class_name InputActions
extends RefCounted
## Input Map centralizzata: nomi delle azioni e relativi binding predefiniti.
##
## Unica fonte di verità per le azioni di input. I binding vengono registrati
## a runtime da `register_all()` (chiamata dall'autoload `InputBindings`);
## in futuro il menu controlli userà la stessa tabella per il rebinding.
## Tasti fisici (indipendenti dal layout della tastiera).
## Azioni "vehicle_*" e "move_*" possono condividere tasti: sono contesti
## diversi (a piedi / in veicolo).

# Movimento a piedi
const MOVE_FORWARD: StringName = &"move_forward"
const MOVE_BACK: StringName = &"move_back"
const MOVE_LEFT: StringName = &"move_left"
const MOVE_RIGHT: StringName = &"move_right"
const LOOK_UP: StringName = &"look_up"
const LOOK_DOWN: StringName = &"look_down"
const LOOK_LEFT: StringName = &"look_left"
const LOOK_RIGHT: StringName = &"look_right"
const JUMP: StringName = &"jump"
const SPRINT: StringName = &"sprint"
const CROUCH: StringName = &"crouch"
# Interazione e combattimento
const INTERACT: StringName = &"interact"
const ATTACK: StringName = &"attack"
const AIM: StringName = &"aim"
const RELOAD: StringName = &"reload"
const WEAPON_NEXT: StringName = &"weapon_next"
const WEAPON_PREVIOUS: StringName = &"weapon_previous"
# Veicoli
const VEHICLE_ACCELERATE: StringName = &"vehicle_accelerate"
const VEHICLE_BRAKE: StringName = &"vehicle_brake"
const VEHICLE_STEER_LEFT: StringName = &"vehicle_steer_left"
const VEHICLE_STEER_RIGHT: StringName = &"vehicle_steer_right"
const VEHICLE_HANDBRAKE: StringName = &"vehicle_handbrake"
const VEHICLE_HORN: StringName = &"vehicle_horn"
# Camera e interfaccia
const CAMERA_SWITCH: StringName = &"camera_switch"
const PAUSE: StringName = &"pause"
const OPEN_MAP: StringName = &"open_map"
const OPEN_INVENTORY: StringName = &"open_inventory"
# Debug
const DEBUG_TOGGLE_OVERLAY: StringName = &"debug_toggle_overlay"
const DEBUG_CYCLE_RENDER_MODE: StringName = &"debug_cycle_render_mode"


## Tabella dei binding. Chiavi: action, keys (physical keycode), mouse,
## buttons (JoyButton), axes ([JoyAxis, valore]), deadzone (opzionale).
static func _table() -> Array:
	return [
		{"action": MOVE_FORWARD, "keys": [KEY_W, KEY_UP], "axes": [[JOY_AXIS_LEFT_Y, -1.0]]},
		{"action": MOVE_BACK, "keys": [KEY_S, KEY_DOWN], "axes": [[JOY_AXIS_LEFT_Y, 1.0]]},
		{"action": MOVE_LEFT, "keys": [KEY_A, KEY_LEFT], "axes": [[JOY_AXIS_LEFT_X, -1.0]]},
		{"action": MOVE_RIGHT, "keys": [KEY_D, KEY_RIGHT], "axes": [[JOY_AXIS_LEFT_X, 1.0]]},
		{"action": LOOK_UP, "axes": [[JOY_AXIS_RIGHT_Y, -1.0]]},
		{"action": LOOK_DOWN, "axes": [[JOY_AXIS_RIGHT_Y, 1.0]]},
		{"action": LOOK_LEFT, "axes": [[JOY_AXIS_RIGHT_X, -1.0]]},
		{"action": LOOK_RIGHT, "axes": [[JOY_AXIS_RIGHT_X, 1.0]]},
		{"action": JUMP, "keys": [KEY_SPACE], "buttons": [JOY_BUTTON_A]},
		{"action": SPRINT, "keys": [KEY_SHIFT], "buttons": [JOY_BUTTON_LEFT_STICK]},
		{"action": CROUCH, "keys": [KEY_C], "buttons": [JOY_BUTTON_RIGHT_STICK]},
		{"action": INTERACT, "keys": [KEY_E], "buttons": [JOY_BUTTON_Y]},
		{"action": ATTACK, "mouse": [MOUSE_BUTTON_LEFT], "axes": [[JOY_AXIS_TRIGGER_RIGHT, 1.0]], "deadzone": 0.4},
		{"action": AIM, "mouse": [MOUSE_BUTTON_RIGHT], "axes": [[JOY_AXIS_TRIGGER_LEFT, 1.0]], "deadzone": 0.4},
		{"action": RELOAD, "keys": [KEY_R], "buttons": [JOY_BUTTON_X]},
		{"action": WEAPON_NEXT, "mouse": [MOUSE_BUTTON_WHEEL_UP], "buttons": [JOY_BUTTON_RIGHT_SHOULDER]},
		{"action": WEAPON_PREVIOUS, "mouse": [MOUSE_BUTTON_WHEEL_DOWN], "buttons": [JOY_BUTTON_LEFT_SHOULDER]},
		{"action": VEHICLE_ACCELERATE, "keys": [KEY_W, KEY_UP], "axes": [[JOY_AXIS_TRIGGER_RIGHT, 1.0]], "deadzone": 0.1},
		{"action": VEHICLE_BRAKE, "keys": [KEY_S, KEY_DOWN], "axes": [[JOY_AXIS_TRIGGER_LEFT, 1.0]], "deadzone": 0.1},
		{"action": VEHICLE_STEER_LEFT, "keys": [KEY_A, KEY_LEFT], "axes": [[JOY_AXIS_LEFT_X, -1.0]]},
		{"action": VEHICLE_STEER_RIGHT, "keys": [KEY_D, KEY_RIGHT], "axes": [[JOY_AXIS_LEFT_X, 1.0]]},
		{"action": VEHICLE_HANDBRAKE, "keys": [KEY_SPACE], "buttons": [JOY_BUTTON_A]},
		{"action": VEHICLE_HORN, "keys": [KEY_H], "buttons": [JOY_BUTTON_LEFT_STICK]},
		{"action": CAMERA_SWITCH, "keys": [KEY_V], "buttons": [JOY_BUTTON_RIGHT_STICK]},
		{"action": PAUSE, "keys": [KEY_ESCAPE], "buttons": [JOY_BUTTON_START]},
		{"action": OPEN_MAP, "keys": [KEY_M], "buttons": [JOY_BUTTON_BACK]},
		{"action": OPEN_INVENTORY, "keys": [KEY_I], "buttons": [JOY_BUTTON_DPAD_UP]},
		{"action": DEBUG_TOGGLE_OVERLAY, "keys": [KEY_F3]},
		{"action": DEBUG_CYCLE_RENDER_MODE, "keys": [KEY_F2]},
	]


## Registra (o ri-registra) tutte le azioni nell'InputMap di Godot.
static func register_all() -> void:
	for entry: Dictionary in _table():
		var action: StringName = entry["action"]
		var deadzone: float = entry.get("deadzone", 0.2)
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, deadzone)
		for keycode: int in entry.get("keys", []):
			var key_event := InputEventKey.new()
			key_event.physical_keycode = keycode as Key
			InputMap.action_add_event(action, key_event)
		for mouse_index: int in entry.get("mouse", []):
			var mouse_event := InputEventMouseButton.new()
			mouse_event.button_index = mouse_index as MouseButton
			InputMap.action_add_event(action, mouse_event)
		for button_index: int in entry.get("buttons", []):
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = button_index as JoyButton
			InputMap.action_add_event(action, button_event)
		for axis_def: Array in entry.get("axes", []):
			var axis_event := InputEventJoypadMotion.new()
			axis_event.axis = int(axis_def[0]) as JoyAxis
			axis_event.axis_value = float(axis_def[1])
			InputMap.action_add_event(action, axis_event)


## Elenco di tutte le azioni definite dal progetto.
static func all_actions() -> Array[StringName]:
	var result: Array[StringName] = []
	for entry: Dictionary in _table():
		result.append(entry["action"])
	return result


## True se tutte le azioni sono presenti nell'InputMap con almeno un evento.
static func is_registered() -> bool:
	for action: StringName in all_actions():
		if not InputMap.has_action(action):
			return false
		if InputMap.action_get_events(action).is_empty():
			return false
	return true
