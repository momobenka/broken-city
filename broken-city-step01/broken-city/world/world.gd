extends Node3D
## Scena principale del gioco (World).
##
## Responsabilità: punto di ingresso; avvia il flusso di stati (LOADING -> PLAYING).
## Il nodo `Level` è il contenitore del contenuto di livello (oggi la scena di
## test; in futuro i settori caricati a streaming).
## Non contiene logica di gameplay.

@export var auto_start: bool = true


func _ready() -> void:
	Events.record(&"world_ready", "avvio scena principale")
	if auto_start:
		_start()


func _start() -> void:
	GameState.request_state(GameStates.Id.LOADING)
	await get_tree().process_frame
	GameState.request_state(GameStates.Id.PLAYING)
