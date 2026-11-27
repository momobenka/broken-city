class_name PersistentId
extends Node
## Componente: dà un identificatore persistente al nodo padre (l'"entità").
##
## Uso: aggiungere come figlio diretto dell'entità. Se `id` è vuoto viene
## generato un ID dinamico (`EntityId.generate`); per oggetti del mondo
## impostare un `id` statico e stabile.
## Ciclo di vita: registra alla entrata nell'albero, rimuove all'uscita.

@export var kind: StringName = &"entity"
@export var id: StringName = &""

var is_registered: bool = false


func _enter_tree() -> void:
	var host: Node = get_parent()
	if host == null:
		return
	if id == &"":
		id = EntityId.generate(kind)
	is_registered = EntityRegistry.register(id, host, kind)
	if not is_registered:
		push_error("PersistentId: registrazione fallita per '%s' su '%s' (duplicato o non valido)" % [String(id), String(host.name)])


func _exit_tree() -> void:
	if is_registered:
		EntityRegistry.unregister(id)
		is_registered = false


## Componente `PersistentId` figlio di `node`, o null.
static func find_in(node: Node) -> PersistentId:
	if node == null:
		return null
	for child: Node in node.get_children():
		if child is PersistentId:
			return child as PersistentId
	return null


## ID persistente di `node`, o stringa vuota se non ne ha.
static func id_of(node: Node) -> StringName:
	var component: PersistentId = find_in(node)
	if component == null:
		return &""
	return component.id
