class_name Drivable
extends Node
## Contratto: veicolo con posti a sedere. Componente figlio dell'entità veicolo.
##
## Tiene traccia degli occupanti ed emette eventi; la guida, la fisica e
## l'ingresso animato appartengono a step futuri. Posto 0 = conducente.
## Il "furto" è un evento criminale (`CrimeEvent.Type.VEHICLE_THEFT`) generato
## dal sistema di criminalità, non da questa classe.

enum SeatRole { DRIVER, PASSENGER }

signal occupant_entered(actor: Node, seat_index: int)
signal occupant_exited(actor: Node, seat_index: int)

@export var seat_count: int = 4

var _occupants: Dictionary = {}


func get_seat_role(seat_index: int) -> SeatRole:
	if seat_index == 0:
		return SeatRole.DRIVER
	return SeatRole.PASSENGER


func get_occupant(seat_index: int) -> Node:
	var occupant: Variant = _occupants.get(seat_index)
	if occupant != null and is_instance_valid(occupant):
		return occupant as Node
	return null


func get_driver() -> Node:
	return get_occupant(0)


func is_seat_free(seat_index: int) -> bool:
	return seat_index >= 0 and seat_index < seat_count and get_occupant(seat_index) == null


## Indice del posto occupato da `actor`, oppure -1.
func get_seat_of(actor: Node) -> int:
	for seat_key: Variant in _occupants.keys():
		if _occupants[seat_key] == actor:
			return int(seat_key)
	return -1


func can_enter(actor: Node, seat_index: int) -> bool:
	return actor != null and is_seat_free(seat_index) and get_seat_of(actor) == -1 and _can_enter(actor, seat_index)


func enter_seat(actor: Node, seat_index: int) -> bool:
	if not can_enter(actor, seat_index):
		return false
	_occupants[seat_index] = actor
	_on_entered(actor, seat_index)
	occupant_entered.emit(actor, seat_index)
	Events.publish_vehicle_entered(PersistentId.id_of(get_parent()), PersistentId.id_of(actor), seat_index)
	return true


func exit_seat(actor: Node) -> bool:
	var seat_index: int = get_seat_of(actor)
	if seat_index == -1:
		return false
	_occupants.erase(seat_index)
	_on_exited(actor, seat_index)
	occupant_exited.emit(actor, seat_index)
	Events.publish_vehicle_exited(PersistentId.id_of(get_parent()), PersistentId.id_of(actor), seat_index)
	return true


## Posizione di uscita suggerita (di default: 2 m a destra del veicolo).
func get_exit_position(_seat_index: int) -> Vector3:
	var host := get_parent() as Node3D
	if host == null:
		return Vector3.ZERO
	return host.global_position + host.global_transform.basis.x * 2.0


## Da sovrascrivere: condizioni aggiuntive (veicolo bloccato, in movimento...).
func _can_enter(_actor: Node, _seat_index: int) -> bool:
	return true


func _on_entered(_actor: Node, _seat_index: int) -> void:
	pass


func _on_exited(_actor: Node, _seat_index: int) -> void:
	pass
