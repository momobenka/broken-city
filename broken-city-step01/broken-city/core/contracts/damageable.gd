class_name Damageable
extends Node
## Contratto: entità che può subire danno. Componente figlio dell'entità.
##
## Il sistema di salute/combattimento (step futuri) estenderà questa classe
## sovrascrivendo `_resolve_damage` e `_is_alive`. Qui NON c'è salute né morte.
## Chi infligge danno chiama `apply_damage(info)`.

signal damaged(info: DamageInfo, applied_amount: float)
signal died(info: DamageInfo)


## Applica il danno. Restituisce la quantità effettivamente applicata.
func apply_damage(info: DamageInfo) -> float:
	info.target_id = PersistentId.id_of(get_parent())
	var applied: float = _resolve_damage(info)
	if applied > 0.0:
		damaged.emit(info, applied)
		Events.publish_damage_applied(info, applied)
	return applied


func is_alive() -> bool:
	return _is_alive()


## Da sovrascrivere: calcola e applica il danno, restituisce la quantità applicata.
func _resolve_damage(_info: DamageInfo) -> float:
	return 0.0


## Da sovrascrivere: stato di vita dell'entità.
func _is_alive() -> bool:
	return true
