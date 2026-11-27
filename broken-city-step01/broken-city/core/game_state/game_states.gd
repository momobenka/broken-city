class_name GameStates
extends RefCounted
## Definizione degli stati di gioco e delle transizioni consentite.
## Solo dati: la logica di transizione sta nell'autoload `GameState`.

enum Id {
	BOOT,
	LOADING,
	MAIN_MENU,
	PLAYING,
	PAUSED,
	CUTSCENE,
	GAME_OVER,
}

## Transizioni consentite: stato di partenza -> stati raggiungibili.
const TRANSITIONS: Dictionary = {
	Id.BOOT: [Id.LOADING, Id.MAIN_MENU],
	Id.LOADING: [Id.MAIN_MENU, Id.PLAYING],
	Id.MAIN_MENU: [Id.LOADING],
	Id.PLAYING: [Id.PAUSED, Id.CUTSCENE, Id.GAME_OVER, Id.LOADING, Id.MAIN_MENU],
	Id.PAUSED: [Id.PLAYING, Id.CUTSCENE, Id.MAIN_MENU],
	Id.CUTSCENE: [Id.PLAYING, Id.PAUSED],
	Id.GAME_OVER: [Id.LOADING, Id.MAIN_MENU],
}


static func can_transition(from_state: Id, to_state: Id) -> bool:
	var allowed: Array = TRANSITIONS.get(from_state, [])
	return to_state in allowed


static func name_of(state: Id) -> String:
	return String(Id.keys()[int(state)])
