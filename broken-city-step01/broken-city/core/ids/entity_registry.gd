extends Node
## Registro globale delle entità con identificatore persistente
## (autoload "EntityRegistry").
##
## Responsabilità: associare ID -> nodo, impedire duplicati, interrogare per
## tipo (`kind`). Non conosce salvataggi né sistemi di gioco.
## Ciclo di vita: la registrazione/rimozione è fatta dal componente
## `PersistentId` (entrata/uscita dall'albero della scena).

var _entities: Dictionary = {}
var _kinds: Dictionary = {}


## Registra un'entità. Restituisce false se l'ID non è valido o è già in uso.
func register(entity_id: StringName, entity: Node, kind: StringName = &"entity") -> bool:
	if not EntityId.is_valid(entity_id):
		push_error("EntityRegistry: id non valido '%s'" % String(entity_id))
		return false
	if _entities.has(entity_id):
		return false
	_entities[entity_id] = entity
	_kinds[entity_id] = kind
	Events.publish_entity_registered(entity_id, entity)
	return true


func unregister(entity_id: StringName) -> void:
	if _entities.erase(entity_id):
		_kinds.erase(entity_id)
		Events.publish_entity_unregistered(entity_id)


func get_entity(entity_id: StringName) -> Node:
	var entity: Variant = _entities.get(entity_id)
	if entity != null and is_instance_valid(entity):
		return entity as Node
	return null


func has_entity(entity_id: StringName) -> bool:
	return get_entity(entity_id) != null


func get_kind(entity_id: StringName) -> StringName:
	return StringName(_kinds.get(entity_id, &""))


func count() -> int:
	return _entities.size()


func ids_of_kind(kind: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	for key: Variant in _entities.keys():
		var entity_id := StringName(key)
		if StringName(_kinds.get(entity_id, &"")) == kind:
			result.append(entity_id)
	return result


## Svuota il registro (cambio mondo, test). Non emette eventi.
func clear() -> void:
	_entities.clear()
	_kinds.clear()
