extends Camera3D
## Camera libera di debug (NON è il controller del giocatore).
##
## WASD muovi, Spazio/C su/giù, Shift veloce, tasto destro + mouse per guardare,
## rotella per cambiare la velocità. Attiva solo nello stato PLAYING.

@export var move_speed: float = 8.0
@export var sprint_multiplier: float = 4.0
@export var mouse_sensitivity: float = 0.0025
@export var start_position: Vector3 = Vector3(0.0, 7.0, 26.0)
@export var look_target: Vector3 = Vector3(0.0, 1.5, 0.0)

var _yaw: float = 0.0
var _pitch: float = 0.0
var _looking: bool = false


func _ready() -> void:
	# Resta attiva in pausa per poter rilasciare il mouse.
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = start_position
	look_at(look_target)
	_yaw = rotation.y
	_pitch = rotation.x
	Events.game_state_changed.connect(_on_game_state_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button_event: InputEventMouseButton = event
		if button_event.button_index == MOUSE_BUTTON_RIGHT:
			_set_looking(button_event.pressed and GameState.is_playing())
		elif button_event.pressed and button_event.button_index == MOUSE_BUTTON_WHEEL_UP:
			move_speed = clampf(move_speed * 1.15, 1.0, 200.0)
		elif button_event.pressed and button_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			move_speed = clampf(move_speed / 1.15, 1.0, 200.0)
	elif event is InputEventMouseMotion and _looking:
		var motion_event: InputEventMouseMotion = event
		_yaw -= motion_event.relative.x * mouse_sensitivity
		_pitch = clampf(_pitch - motion_event.relative.y * mouse_sensitivity, -1.5, 1.5)
		rotation = Vector3(_pitch, _yaw, 0.0)


func _process(delta: float) -> void:
	if not GameState.is_playing():
		return
	var planar: Vector2 = Input.get_vector(InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT, InputActions.MOVE_FORWARD, InputActions.MOVE_BACK)
	var vertical: float = Input.get_axis(InputActions.CROUCH, InputActions.JUMP)
	var direction: Vector3 = global_transform.basis * Vector3(planar.x, 0.0, planar.y) + Vector3.UP * vertical
	var speed: float = move_speed
	if Input.is_action_pressed(InputActions.SPRINT):
		speed *= sprint_multiplier
	global_position += direction * speed * delta


func get_debug_info() -> String:
	return "Camera libera: %.1f m/s (Shift x%.0f)  pos %.1f, %.1f, %.1f" % [move_speed, sprint_multiplier, global_position.x, global_position.y, global_position.z]


func _set_looking(enabled: bool) -> void:
	_looking = enabled
	if enabled:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_game_state_changed(_previous: GameStates.Id, new_state: GameStates.Id) -> void:
	if new_state != GameStates.Id.PLAYING:
		_set_looking(false)
