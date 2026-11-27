class_name CrimeEvent
extends RefCounted
## Contratto dati: un evento criminale.
##
## Prodotto dai sistemi che rilevano un reato (combattimento, furto, guida...),
## pubblicato con `Events.publish_crime_committed`. Testimoni, polizia e
## reputazione (step futuri) si abbonano a `Events.crime_committed`.
## `severity` 1..5 è allineata ai livelli di ricercato.

enum Type {
	ASSAULT,
	MURDER,
	THEFT,
	VEHICLE_THEFT,
	VANDALISM,
	TRESPASSING,
	WEAPON_DISCHARGE,
	RECKLESS_DRIVING,
	RESISTING_ARREST,
}

const MIN_SEVERITY: int = 1
const MAX_SEVERITY: int = 5

var crime_type: Type = Type.ASSAULT
var severity: int = MIN_SEVERITY
var perpetrator_id: StringName = &""
var victim_id: StringName = &""
var position: Vector3 = Vector3.ZERO
var timestamp_msec: int = 0
var witness_ids: Array[StringName] = []


static func create(p_type: Type, p_severity: int, p_perpetrator_id: StringName, p_position: Vector3, p_victim_id: StringName = &"") -> CrimeEvent:
	var crime := CrimeEvent.new()
	crime.crime_type = p_type
	crime.severity = clampi(p_severity, MIN_SEVERITY, MAX_SEVERITY)
	crime.perpetrator_id = p_perpetrator_id
	crime.victim_id = p_victim_id
	crime.position = p_position
	crime.timestamp_msec = Time.get_ticks_msec()
	return crime


func add_witness(witness_id: StringName) -> void:
	if not witness_ids.has(witness_id):
		witness_ids.append(witness_id)


func was_witnessed() -> bool:
	return not witness_ids.is_empty()
