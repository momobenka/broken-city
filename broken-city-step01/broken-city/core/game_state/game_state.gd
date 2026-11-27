extends Node
## Gestore degli stati di gioco (autoload "GameState").
##
## Responsabilità: mantenere lo stato corrente, validare le transizioni
## (vedi `GameStates.TRANSITIONS`), gestire `SceneTree.paused` e pubblicare
## il cambio di stato tramite `Events`.
## Non contiene logica di menu, caricamento o gameplay.

var current: GameStates.Id = GameStates.Id.BOOT
var previous: GameStates.Id = GameStates.Id.BOOT

var _state_before_pause: GameStates.Id = GameStates.Id.PLAYING


func _ready() -> void:
	# Deve restare attivo anche in pausa per poter riprendere il gioco.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.PAUSE):
		if toggle_pause():
			get_viewport().set_input_as_handled()


## Richiede una transizione. Restituisce true se lo stato è (o diventa) `target`.
func request_state(target: GameStates.Id) -> bool:
	if target == current:
		return true
	if not GameStates.can_transition(current, target):
		push_warning("GameState: transizione non consentita %s -> %s" % [GameStates.name_of(current), GameStates.name_of(target)])
		return false
	if target == GameStates.Id.PAUSED:
		_state_before_pause = current
	previous = current
	current = target
	get_tree().paused = (target == GameStates.Id.PAUSED)
	Events.publish_game_state_changed(previous, current)
	return true


## Alterna pausa/ripresa. Restituisce false se lo stato attuale non lo permette.
func toggle_pause() -> bool:
	if current == GameStates.Id.PAUSED:
		return request_state(_state_before_pause)
	if current == GameStates.Id.PLAYING or current == GameStates.Id.CUTSCENE:
		return request_state(GameStates.Id.PAUSED)
	return false


func is_playing() -> bool:
	return current == GameStates.Id.PLAYING


func is_paused() -> bool:
	return current == GameStates.Id.PAUSED
