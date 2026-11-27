class_name DamageInfo
extends RefCounted
## Contratto dati del danno: descrive un singolo colpo/impatto.
## Creato da chi infligge il danno, consegnato a un `Damageable`.

enum Type {
	MELEE,
	BULLET,
	EXPLOSION,
	FIRE,
	FALL,
	VEHICLE_IMPACT,
	ENVIRONMENT,
}

var amount: float = 0.0
var damage_type: Type = Type.MELEE
var source_id: StringName = &""
var target_id: StringName = &""
var hit_position: Vector3 = Vector3.ZERO
var hit_normal: Vector3 = Vector3.UP
var impulse: Vector3 = Vector3.ZERO


static func create(p_amount: float, p_type: Type = Type.MELEE, p_source_id: StringName = &"") -> DamageInfo:
	var info := DamageInfo.new()
	info.amount = p_amount
	info.damage_type = p_type
	info.source_id = p_source_id
	return info
