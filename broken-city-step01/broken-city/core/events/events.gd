extends Node
## Bus di eventi globale (autoload "Events").
##
## Ruolo: disaccoppiare i sistemi. Il produttore chiama il relativo `publish_*`,
## il consumatore si collega al segnale corrispondente.
## Ogni `publish_*` registra l'evento nel log circolare (visibile nell'overlay
## di debug) e poi emette il segnale: NON emettere i segnali direttamente.
## Non usare per messaggi per-frame (posizioni, input continuo).
## Dipendenze: GameStates, DamageInfo, CrimeEvent (solo come tipi di dato).

signal game_state_changed(previous: GameStates.Id, current: GameStates.Id)
signal entity_registered(entity_id: StringName, entity: Node)
signal entity_unregistered(entity_id: StringName)
signal interaction_performed(actor_id: StringName, target_id: StringName, interaction_id: StringName)
signal damage_applied(info: DamageInfo, applied_amount: float)
signal vehicle_entered(vehicle_id: StringName, actor_id: StringName, seat_index: int)
signal vehicle_exited(vehicle_id: StringName, actor_id: StringName, seat_index: int)
signal crime_committed(crime: CrimeEvent)

const LOG_CAPACITY: int = 40

var _log: Array[String] = []


## Aggiunge una riga al log eventi (buffer circolare di `LOG_CAPACITY` righe).
func record(event_name: StringName, detail: String = "") -> void:
	_log.append("[f%d] %s %s" % [Engine.get_process_frames(), String(event_name), detail])
	if _log.size() > LOG_CAPACITY:
		_log.pop_front()


## Ultime `max_lines` righe del log, dalla più vecchia alla più recente.
func get_recent(max_lines: int = 8) -> Array[String]:
	var result: Array[String] = []
	var start: int = maxi(0, _log.size() - max_lines)
	for i: int in range(start, _log.size()):
		result.append(_log[i])
	return result


func publish_game_state_changed(previous: GameStates.Id, current: GameStates.Id) -> void:
	record(&"game_state_changed", "%s -> %s" % [GameStates.name_of(previous), GameStates.name_of(current)])
	game_state_changed.emit(previous, current)


func publish_entity_registered(entity_id: StringName, entity: Node) -> void:
	record(&"entity_registered", String(entity_id))
	entity_registered.emit(entity_id, entity)


func publish_entity_unregistered(entity_id: StringName) -> void:
	record(&"entity_unregistered", String(entity_id))
	entity_unregistered.emit(entity_id)


func publish_interaction_performed(actor_id: StringName, target_id: StringName, interaction_id: StringName) -> void:
	record(&"interaction_performed", "%s -> %s (%s)" % [String(actor_id), String(target_id), String(interaction_id)])
	interaction_performed.emit(actor_id, target_id, interaction_id)


func publish_damage_applied(info: DamageInfo, applied_amount: float) -> void:
	record(&"damage_applied", "%s -> %s %.1f (%s)" % [String(info.source_id), String(info.target_id), applied_amount, String(DamageInfo.Type.keys()[int(info.damage_type)])])
	damage_applied.emit(info, applied_amount)


func publish_vehicle_entered(vehicle_id: StringName, actor_id: StringName, seat_index: int) -> void:
	record(&"vehicle_entered", "%s in %s (posto %d)" % [String(actor_id), String(vehicle_id), seat_index])
	vehicle_entered.emit(vehicle_id, actor_id, seat_index)


func publish_vehicle_exited(vehicle_id: StringName, actor_id: StringName, seat_index: int) -> void:
	record(&"vehicle_exited", "%s da %s (posto %d)" % [String(actor_id), String(vehicle_id), seat_index])
	vehicle_exited.emit(vehicle_id, actor_id, seat_index)


func publish_crime_committed(crime: CrimeEvent) -> void:
	record(&"crime_committed", "%s gravità %d da %s" % [String(CrimeEvent.Type.keys()[int(crime.crime_type)]), crime.severity, String(crime.perpetrator_id)])
	crime_committed.emit(crime)
