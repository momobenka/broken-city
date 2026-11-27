extends SceneTree
## Test headless delle fondamenta (STEP 01).
##
## Esecuzione (dalla cartella del progetto, dopo una prima importazione):
##   godot --headless --path . --import
##   godot --headless --path . -s res://tests/run_foundation_tests.gd
## Codice di uscita: 0 = tutti i test superati, 1 = almeno un fallimento.
## Nota: il test "transizione non consentita" produce volutamente un WARNING.

var _passed: int = 0
var _failed: int = 0


class TestDamageable extends Damageable:
	func _resolve_damage(info: DamageInfo) -> float:
		return info.amount


func _initialize() -> void:
	await process_frame
	_test_input_actions()
	_test_collision_layers()
	_test_entity_id()
	_test_registry_and_persistent_id()
	_test_game_state()
	_test_contracts()
	await _test_world_scene()
	print("[TEST] RISULTATO: %d superati, %d falliti" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _check(test_name: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("[TEST] PASS  %s" % test_name)
	else:
		_failed += 1
		print("[TEST] FAIL  %s" % test_name)


func _test_input_actions() -> void:
	_check("input: tutte le azioni registrate con almeno un evento", InputActions.is_registered())
	_check("input: azione pause presente", InputMap.has_action(InputActions.PAUSE))


func _test_collision_layers() -> void:
	var combined: int = 0
	var unique: bool = true
	for layer_bit: int in CollisionLayers.all_layers():
		if (combined & layer_bit) != 0:
			unique = false
		combined |= layer_bit
	_check("layers: bit distinti, nessuna sovrapposizione", unique)
	_check("layers: 12 layer definiti", CollisionLayers.all_layers().size() == 12)
	var names_match: bool = true
	for i: int in range(12):
		var expected: String = String(CollisionLayers.NAMES.get(1 << i, ""))
		var actual: String = str(ProjectSettings.get_setting("layer_names/3d_physics/layer_%d" % (i + 1), ""))
		if expected != actual:
			names_match = false
	_check("layers: nomi in project.godot allineati a CollisionLayers", names_match)
	_check("layers: describe", CollisionLayers.describe(CollisionLayers.PLAYER | CollisionLayers.NPC) == "player | npc")


func _test_entity_id() -> void:
	var generated: StringName = EntityId.generate(&"npc")
	_check("id: generato valido", EntityId.is_valid(generated))
	_check("id: statico valido", EntityId.is_valid(&"arena_ground"))
	_check("id: vuoto non valido", not EntityId.is_valid(&""))
	_check("id: maiuscole/spazi non validi", not EntityId.is_valid(&"Bad Id"))


func _test_registry_and_persistent_id() -> void:
	var base_count: int = EntityRegistry.count()
	var host := Node.new()
	var component := PersistentId.new()
	component.kind = &"test"
	component.id = &"test_host_a"
	host.add_child(component)
	root.add_child(host)
	_check("registry: entità registrata all'ingresso nell'albero", EntityRegistry.has_entity(&"test_host_a"))
	_check("registry: get_entity restituisce l'host", EntityRegistry.get_entity(&"test_host_a") == host)
	_check("registry: kind", EntityRegistry.get_kind(&"test_host_a") == &"test")
	_check("registry: ids_of_kind", EntityRegistry.ids_of_kind(&"test").has(&"test_host_a"))
	_check("registry: duplicato rifiutato", not EntityRegistry.register(&"test_host_a", host, &"test"))
	_check("registry: id non valido rifiutato (previsto un errore a log)", not EntityRegistry.register(&"ID NON VALIDO", host, &"test"))
	_check("persistent_id: id_of", PersistentId.id_of(host) == &"test_host_a")
	_check("registry: count incrementato", EntityRegistry.count() == base_count + 1)
	root.remove_child(host)
	_check("registry: rimossa all'uscita dall'albero", not EntityRegistry.has_entity(&"test_host_a"))
	host.free()
	_check("registry: count ripristinato", EntityRegistry.count() == base_count)


func _test_game_state() -> void:
	_check("stato: iniziale BOOT", GameState.current == GameStates.Id.BOOT)
	_check("stato: BOOT -> PAUSED non consentita", not GameState.request_state(GameStates.Id.PAUSED))
	_check("stato: BOOT -> LOADING", GameState.request_state(GameStates.Id.LOADING))
	_check("stato: LOADING -> PLAYING", GameState.request_state(GameStates.Id.PLAYING))
	_check("stato: toggle_pause -> PAUSED", GameState.toggle_pause() and GameState.is_paused() and paused)
	_check("stato: toggle_pause -> PLAYING", GameState.toggle_pause() and GameState.is_playing() and not paused)
	var recent: Array[String] = Events.get_recent(10)
	var found: bool = false
	for line: String in recent:
		if "game_state_changed" in line:
			found = true
	_check("eventi: cambio stato registrato nel log", found)


func _test_contracts() -> void:
	var host := Node.new()
	host.name = "ContractHost"
	var host_id := PersistentId.new()
	host_id.id = &"test_contract_host"
	host.add_child(host_id)
	var actor := Node.new()
	var actor_id := PersistentId.new()
	actor_id.id = &"test_contract_actor"
	actor.add_child(actor_id)
	root.add_child(host)
	root.add_child(actor)

	var interactable := Interactable.new()
	host.add_child(interactable)
	_check("interactable: interazione riuscita", interactable.interact(actor))
	interactable.enabled = false
	_check("interactable: disabilitato rifiuta", not interactable.interact(actor))

	var damageable := TestDamageable.new()
	host.add_child(damageable)
	var hits: Array[int] = [0]
	Events.damage_applied.connect(func(_info: DamageInfo, _applied: float) -> void: hits[0] += 1)
	var info: DamageInfo = DamageInfo.create(12.5, DamageInfo.Type.BULLET, &"test_contract_actor")
	_check("damageable: danno applicato", is_equal_approx(damageable.apply_damage(info), 12.5))
	_check("damageable: target_id valorizzato", info.target_id == &"test_contract_host")
	_check("damageable: evento pubblicato", hits[0] == 1)

	var drivable := Drivable.new()
	host.add_child(drivable)
	_check("drivable: ingresso conducente", drivable.enter_seat(actor, 0))
	_check("drivable: conducente corretto", drivable.get_driver() == actor)
	_check("drivable: stesso attore non rientra", not drivable.enter_seat(actor, 1))
	_check("drivable: uscita", drivable.exit_seat(actor) and drivable.get_driver() == null)

	var crime: CrimeEvent = CrimeEvent.create(CrimeEvent.Type.THEFT, 99, &"test_contract_actor", Vector3.ZERO)
	_check("crime: gravità limitata a 5", crime.severity == CrimeEvent.MAX_SEVERITY)
	crime.add_witness(&"test_contract_host")
	crime.add_witness(&"test_contract_host")
	_check("crime: testimoni senza duplicati", crime.witness_ids.size() == 1 and crime.was_witnessed())

	root.remove_child(host)
	root.remove_child(actor)
	host.free()
	actor.free()


func _test_world_scene() -> void:
	var packed: PackedScene = load("res://world/World.tscn")
	_check("world: scena caricabile", packed != null)
	if packed == null:
		return
	var world: Node = packed.instantiate()
	root.add_child(world)
	for i: int in range(4):
		await process_frame
	_check("world: stato PLAYING dopo l'avvio", GameState.is_playing())
	_check("world: terreno registrato", EntityRegistry.has_entity(&"arena_ground"))
	_check("world: oggetti dell'arena registrati (>= 20)", EntityRegistry.ids_of_kind(&"prop").size() >= 20)
	_check("world: camera 3D attiva", root.get_viewport().get_camera_3d() != null)
	root.remove_child(world)
	world.free()
