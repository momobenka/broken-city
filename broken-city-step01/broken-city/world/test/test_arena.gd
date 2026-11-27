extends Node3D
## Scena di test: terreno, ostacoli e oggetti fisici per validare scala (1 u = 1 m),
## illuminazione, collisioni e identificatori persistenti.
##
## Il contenuto è generato proceduralmente al caricamento; illuminazione e
## ambiente sono definiti in TestArena.tscn. Ogni corpo ha un `PersistentId`
## statico ("arena_*"). Layer: vedi `CollisionLayers`.
## Percorso di prova per il futuro controller: gradini 0.18 m, cordolo 0.15 m,
## blocchi 0.3/0.5/1.0 m, rampe 15°/30°/45°, varchi 0.9 e 2.0 m, slalom di pilastri.

const GRID_TILE_METERS: float = 4.0
const COLOR_CONCRETE: Color = Color(0.62, 0.64, 0.66)
const COLOR_BRICK: Color = Color(0.72, 0.42, 0.34)
const COLOR_SAND: Color = Color(0.86, 0.76, 0.55)
const COLOR_STEEL: Color = Color(0.42, 0.5, 0.58)
const COLOR_CRATE: Color = Color(0.8, 0.55, 0.25)
const COLOR_RAMP: Color = Color(0.9, 0.78, 0.3)
const COLOR_BARREL: Color = Color(0.25, 0.55, 0.72)
const STATIC_LAYERS: int = CollisionLayers.WORLD_STATIC | CollisionLayers.CAMERA_OCCLUDER

@export var ground_size: float = 240.0

var _material_cache: Dictionary = {}


func _ready() -> void:
	_build_ground()
	_build_buildings()
	_build_gate_wall()
	_build_step_course()
	_build_ramps()
	_build_pillars()
	_build_dynamic_props()
	_build_distance_markers()


# --- Terreno ---------------------------------------------------------------

func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.name = "Ground"
	CollisionLayers.apply(body, CollisionLayers.TERRAIN, 0)
	var plane := PlaneMesh.new()
	plane.size = Vector2(ground_size, ground_size)
	plane.material = _make_grid_material()
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = plane
	var shape := BoxShape3D.new()
	shape.size = Vector3(ground_size, 1.0, ground_size)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0.0, -0.5, 0.0)
	body.add_child(mesh_instance)
	body.add_child(collider)
	_attach_id(body, &"arena_ground", &"terrain")
	add_child(body)


func _make_grid_material() -> StandardMaterial3D:
	var size_px: int = 64
	var image := Image.create(size_px, size_px, true, Image.FORMAT_RGBA8)
	image.fill(Color(0.43, 0.55, 0.4))
	var line_color := Color(0.32, 0.42, 0.3)
	for i: int in range(size_px):
		for t: int in range(2):
			image.set_pixel(i, t, line_color)
			image.set_pixel(t, i, line_color)
	image.generate_mipmaps()
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.uv1_scale = Vector3(ground_size / GRID_TILE_METERS, ground_size / GRID_TILE_METERS, 1.0)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material.roughness = 1.0
	return material


# --- Ostacoli statici --------------------------------------------------------

func _build_buildings() -> void:
	_add_static_box("building_a", Vector3(12.0, 18.0, 10.0), Vector3(-32.0, 9.0, -20.0), COLOR_BRICK)
	_add_static_box("building_b", Vector3(14.0, 32.0, 12.0), Vector3(-12.0, 16.0, -40.0), COLOR_CONCRETE)
	_add_static_box("building_c", Vector3(9.0, 10.0, 9.0), Vector3(14.0, 5.0, -34.0), COLOR_SAND)
	_add_static_box("fence_low", Vector3(20.0, 1.2, 0.4), Vector3(0.0, 0.6, 30.0), COLOR_STEEL)


func _build_gate_wall() -> void:
	# Tre segmenti con due varchi: 0,9 m e 2,0 m.
	_add_static_box("wall_segment_1", Vector3(6.0, 4.0, 0.6), Vector3(-8.0, 2.0, -12.0), COLOR_CONCRETE)
	_add_static_box("wall_segment_2", Vector3(6.0, 4.0, 0.6), Vector3(-1.1, 2.0, -12.0), COLOR_CONCRETE)
	_add_static_box("wall_segment_3", Vector3(6.0, 4.0, 0.6), Vector3(6.9, 2.0, -12.0), COLOR_CONCRETE)


func _build_step_course() -> void:
	_add_static_box("curb_015", Vector3(6.0, 0.15, 0.4), Vector3(3.0, 0.075, 6.0), COLOR_CONCRETE)
	_add_static_box("block_030", Vector3(2.0, 0.3, 2.0), Vector3(7.0, 0.15, 6.0), COLOR_CRATE)
	_add_static_box("block_050", Vector3(2.0, 0.5, 2.0), Vector3(10.0, 0.25, 6.0), COLOR_CRATE)
	_add_static_box("block_100", Vector3(2.0, 1.0, 2.0), Vector3(13.0, 0.5, 6.0), COLOR_CRATE)
	_add_static_box("crate_1m", Vector3(1.0, 1.0, 1.0), Vector3(-6.0, 0.5, 6.0), COLOR_CRATE)
	_add_static_box("crate_2m", Vector3(2.0, 2.0, 2.0), Vector3(-3.0, 1.0, 8.0), COLOR_CRATE)
	_add_stairs("stairs_standard", Vector3(-20.0, 0.0, 8.0), 14, 0.18, 0.3, 3.0, COLOR_SAND)
	_add_stairs("stairs_steep", Vector3(-26.0, 0.0, 8.0), 14, 0.25, 0.25, 3.0, COLOR_SAND)


func _build_ramps() -> void:
	_add_ramp("ramp_15", 4.0, 10.0, 15.0, Vector2(26.0, -4.0), COLOR_RAMP)
	_add_ramp("ramp_30", 4.0, 8.0, 30.0, Vector2(36.0, -4.0), COLOR_RAMP)
	_add_ramp("ramp_45", 4.0, 5.0, 45.0, Vector2(46.0, -4.0), COLOR_RAMP)


func _build_pillars() -> void:
	for i: int in range(5):
		_add_static_cylinder("pillar_%d" % i, 0.5, 6.0, Vector3(-16.0 + 3.0 * float(i), 0.0, -4.0), COLOR_STEEL)


# --- Oggetti dinamici --------------------------------------------------------

func _build_dynamic_props() -> void:
	var index: int = 0
	for x: float in [18.0, 19.0, 20.0]:
		_add_dynamic_box("crate_dyn_%d" % index, Vector3(1.0, 1.0, 1.0), Vector3(x, 0.5, 14.0), COLOR_CRATE, 20.0)
		index += 1
	for x: float in [18.5, 19.5]:
		_add_dynamic_box("crate_dyn_%d" % index, Vector3(1.0, 1.0, 1.0), Vector3(x, 1.5, 14.0), COLOR_CRATE, 20.0)
		index += 1
	_add_dynamic_box("crate_dyn_%d" % index, Vector3(1.0, 1.0, 1.0), Vector3(19.0, 2.5, 14.0), COLOR_CRATE, 20.0)
	for i: int in range(4):
		_add_dynamic_cylinder("barrel_dyn_%d" % i, 0.4, 1.0, Vector3(24.0 + 1.1 * float(i), 0.5, 14.0), COLOR_BARREL, 30.0)


# --- Riferimenti di scala ----------------------------------------------------

func _build_distance_markers() -> void:
	var markers := Node3D.new()
	markers.name = "DistanceMarkers"
	add_child(markers)
	for meters: int in range(10, 61, 10):
		_add_marker(markers, "East%d" % meters, Vector3(float(meters), 0.0, 0.0), "%d m" % meters)
		_add_marker(markers, "North%d" % meters, Vector3(0.0, 0.0, -float(meters)), "%d m" % meters)


func _add_marker(parent: Node3D, marker_name: String, pos: Vector3, text: String) -> void:
	var marker := Node3D.new()
	marker.name = marker_name
	marker.position = pos
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.05
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.4
	pole_mesh.radial_segments = 8
	pole_mesh.rings = 1
	pole_mesh.material = _material_for(COLOR_STEEL)
	var pole := MeshInstance3D.new()
	pole.mesh = pole_mesh
	pole.position = Vector3(0.0, 1.2, 0.0)
	marker.add_child(pole)
	var label := Label3D.new()
	label.text = text
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.01
	label.font_size = 64
	label.outline_size = 16
	label.position = Vector3(0.0, 2.9, 0.0)
	marker.add_child(label)
	parent.add_child(marker)


# --- Costruzione primitive ---------------------------------------------------

func _add_static_box(body_name: String, size: Vector3, pos: Vector3, color: Color, rot_deg: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = pos
	body.rotation_degrees = rot_deg
	CollisionLayers.apply(body, STATIC_LAYERS, 0)
	body.add_child(_make_box_mesh(size, color))
	body.add_child(_make_box_collider(size))
	_attach_id(body, StringName("arena_" + body_name), &"prop")
	add_child(body)
	return body


func _add_static_cylinder(body_name: String, radius: float, height: float, base_pos: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = base_pos + Vector3(0.0, height * 0.5, 0.0)
	CollisionLayers.apply(body, STATIC_LAYERS, 0)
	body.add_child(_make_cylinder_mesh(radius, height, color))
	body.add_child(_make_cylinder_collider(radius, height))
	_attach_id(body, StringName("arena_" + body_name), &"prop")
	add_child(body)
	return body


func _add_dynamic_box(body_name: String, size: Vector3, pos: Vector3, color: Color, mass: float) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.name = body_name
	body.position = pos
	body.mass = mass
	body.sleeping = true
	CollisionLayers.apply(body, CollisionLayers.WORLD_DYNAMIC, CollisionLayers.MASK_DYNAMIC_PROP)
	body.add_child(_make_box_mesh(size, color))
	body.add_child(_make_box_collider(size))
	_attach_id(body, StringName("arena_" + body_name), &"prop")
	add_child(body)
	return body


func _add_dynamic_cylinder(body_name: String, radius: float, height: float, pos: Vector3, color: Color, mass: float) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.name = body_name
	body.position = pos
	body.mass = mass
	body.sleeping = true
	CollisionLayers.apply(body, CollisionLayers.WORLD_DYNAMIC, CollisionLayers.MASK_DYNAMIC_PROP)
	body.add_child(_make_cylinder_mesh(radius, height, color))
	body.add_child(_make_cylinder_collider(radius, height))
	_attach_id(body, StringName("arena_" + body_name), &"prop")
	add_child(body)
	return body


## Scala a blocchi pieni che sale verso -Z; il primo gradino è a `base_position`.
func _add_stairs(body_name: String, base_position: Vector3, step_count: int, rise: float, run: float, width: float, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = base_position
	CollisionLayers.apply(body, STATIC_LAYERS, 0)
	for i: int in range(step_count):
		var height: float = rise * float(i + 1)
		var size := Vector3(width, height, run)
		var step_pos := Vector3(0.0, height * 0.5, -run * float(i))
		var mesh_node := _make_box_mesh(size, color)
		mesh_node.position = step_pos
		var collider := _make_box_collider(size)
		collider.position = step_pos
		body.add_child(mesh_node)
		body.add_child(collider)
	_attach_id(body, StringName("arena_" + body_name), &"prop")
	add_child(body)


## Rampa con il bordo basso a livello del terreno (nessun gradino all'imbocco).
## Il lato basso è verso +Z, quello alto verso -Z.
func _add_ramp(body_name: String, width: float, length: float, angle_deg: float, ground_xz: Vector2, color: Color) -> void:
	var thickness: float = 0.5
	var angle: float = deg_to_rad(angle_deg)
	var center_y: float = (length * 0.5) * sin(angle) - (thickness * 0.5) * cos(angle)
	_add_static_box(body_name, Vector3(width, thickness, length), Vector3(ground_xz.x, center_y, ground_xz.y), color, Vector3(angle_deg, 0.0, 0.0))


func _make_box_mesh(size: Vector3, color: Color) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	box.material = _material_for(color)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = box
	return mesh_instance


func _make_box_collider(size: Vector3) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	return collider


func _make_cylinder_mesh(radius: float, height: float, color: Color) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 12
	cylinder.rings = 1
	cylinder.material = _material_for(color)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = cylinder
	return mesh_instance


func _make_cylinder_collider(radius: float, height: float) -> CollisionShape3D:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var collider := CollisionShape3D.new()
	collider.shape = shape
	return collider


func _material_for(color: Color) -> StandardMaterial3D:
	var cached: Variant = _material_cache.get(color)
	if cached != null:
		return cached as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	_material_cache[color] = material
	return material


func _attach_id(host: Node, entity_id: StringName, kind: StringName) -> void:
	var component := PersistentId.new()
	component.name = "PersistentId"
	component.kind = kind
	component.id = entity_id
	host.add_child(component)
