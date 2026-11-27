class_name EntityId
extends RefCounted
## Utilità per gli identificatori persistenti delle entità.
##
## Formato valido: minuscole, cifre, `_`, `.`, `-`; inizia con lettera/cifra;
## massimo 96 caratteri. Esempi: "arena_ground", "npc-3fa9c21d00b7e514".
## - ID statici (oggetti del mondo): assegnati a mano/da dati, stabili tra sessioni.
## - ID dinamici (spawn a runtime): generati con `generate(kind)`.

static var _valid_pattern: RegEx


static func generate(kind: StringName) -> StringName:
	return StringName("%s-%08x%08x" % [String(kind), randi(), randi()])


static func is_valid(entity_id: StringName) -> bool:
	if _valid_pattern == null:
		_valid_pattern = RegEx.new()
		_valid_pattern.compile("^[a-z0-9][a-z0-9_.\\-]{0,95}$")
	return _valid_pattern.search(String(entity_id)) != null
