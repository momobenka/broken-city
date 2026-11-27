class_name Interactable
extends Node
## Contratto: oggetto con cui si può interagire. Componente figlio dell'entità.
##
## Il rilevamento (raggi/aree sul layer INTERACTABLE) e il prompt a schermo
## appartengono a step futuri. Qui c'è solo il contratto:
## `can_interact` -> `interact` -> segnale + evento globale.
## Le specializzazioni (porte, negozi, veicoli...) sovrascrivono `_can_interact`
## e `_on_interact`.

signal interacted(actor: Node)

@export var interaction_id: StringName = &"interact"
@export var prompt_text: String = ""
@export var enabled: bool = true


func can_interact(actor: Node) -> bool:
	return enabled and actor != null and _can_interact(actor)


func get_prompt(_actor: Node) -> String:
	return prompt_text


## Esegue l'interazione. Restituisce false se non consentita.
func interact(actor: Node) -> bool:
	if not can_interact(actor):
		return false
	_on_interact(actor)
	interacted.emit(actor)
	Events.publish_interaction_performed(PersistentId.id_of(actor), PersistentId.id_of(get_parent()), interaction_id)
	return true


## Da sovrascrivere: condizioni aggiuntive.
func _can_interact(_actor: Node) -> bool:
	return true


## Da sovrascrivere: effetto dell'interazione.
func _on_interact(_actor: Node) -> void:
	pass
