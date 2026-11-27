class_name CollisionLayers
extends RefCounted
## Collision layer 3D del progetto (bitmask) e maschere predefinite.
##
## I nomi dei layer sono anche impostati in project.godot ([layer_names]);
## i due elenchi DEVONO restare allineati (verificato da tests/run_foundation_tests.gd).
## Layer N di Godot = bit (N-1). Un oggetto appartiene ai layer in `collision_layer`
## e "vede" gli oggetti dei layer in `collision_mask`.

const TERRAIN: int = 1 << 0          # layer 1  - terreno, strade
const WORLD_STATIC: int = 1 << 1     # layer 2  - edifici, arredo urbano fisso
const WORLD_DYNAMIC: int = 1 << 2    # layer 3  - oggetti fisici mobili (casse, bidoni)
const PLAYER: int = 1 << 3           # layer 4
const NPC: int = 1 << 4              # layer 5
const VEHICLE: int = 1 << 5          # layer 6
const ANIMAL: int = 1 << 6           # layer 7
const PROJECTILE: int = 1 << 7       # layer 8
const INTERACTABLE: int = 1 << 8     # layer 9  - aree/raggi per l'interazione
const TRIGGER: int = 1 << 9          # layer 10 - aree di innesco (zone, missioni)
const SENSOR: int = 1 << 10          # layer 11 - vista/udito IA, testimoni
const CAMERA_OCCLUDER: int = 1 << 11 # layer 12 - ciò che può oscurare la camera

const MASK_SOLID_WORLD: int = TERRAIN | WORLD_STATIC | WORLD_DYNAMIC
const MASK_PLAYER_MOVEMENT: int = MASK_SOLID_WORLD | VEHICLE | NPC | ANIMAL
const MASK_NPC_MOVEMENT: int = MASK_SOLID_WORLD | PLAYER | NPC | VEHICLE | ANIMAL
const MASK_ANIMAL_MOVEMENT: int = MASK_SOLID_WORLD | PLAYER | NPC | VEHICLE | ANIMAL
const MASK_VEHICLE: int = MASK_SOLID_WORLD | PLAYER | NPC | VEHICLE | ANIMAL
const MASK_PROJECTILE: int = MASK_SOLID_WORLD | PLAYER | NPC | VEHICLE | ANIMAL
const MASK_DYNAMIC_PROP: int = MASK_SOLID_WORLD | PLAYER | NPC | VEHICLE | ANIMAL | PROJECTILE
const MASK_INTERACTION_QUERY: int = INTERACTABLE
const MASK_LINE_OF_SIGHT: int = TERRAIN | WORLD_STATIC | VEHICLE
const MASK_CAMERA_OCCLUSION: int = CAMERA_OCCLUDER
const MASK_TRIGGER_DETECTS: int = PLAYER | NPC | VEHICLE | ANIMAL

const NAMES: Dictionary = {
	TERRAIN: "terrain",
	WORLD_STATIC: "world_static",
	WORLD_DYNAMIC: "world_dynamic",
	PLAYER: "player",
	NPC: "npc",
	VEHICLE: "vehicle",
	ANIMAL: "animal",
	PROJECTILE: "projectile",
	INTERACTABLE: "interactable",
	TRIGGER: "trigger",
	SENSOR: "sensor",
	CAMERA_OCCLUDER: "camera_occluder",
}


## Imposta layer e maschera di un oggetto di collisione.
static func apply(body: CollisionObject3D, layers: int, mask: int) -> void:
	body.collision_layer = layers
	body.collision_mask = mask


## Elenco dei bit dei layer, in ordine di numero di layer.
static func all_layers() -> Array[int]:
	var result: Array[int] = []
	for layer_bit: int in NAMES.keys():
		result.append(layer_bit)
	return result


## Descrizione testuale di una bitmask (per debug).
static func describe(bits: int) -> String:
	var parts: PackedStringArray = []
	for layer_bit: int in NAMES.keys():
		if (bits & layer_bit) != 0:
			parts.append(String(NAMES[layer_bit]))
	if parts.is_empty():
		return "(nessuno)"
	return " | ".join(parts)
