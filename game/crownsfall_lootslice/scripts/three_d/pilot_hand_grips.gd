extends SkeletonModifier3D
## Grip corrections for the current centimetre-scale Warrior and Mage exports.
## The host animations and source GLBs are shared resources. Keep corrections
## on this model instance and retain the animated staff orientation.

const STAFF_BONE := &"MAGE_Staff_Grip"
const SHARED_CAST_STAFF_LIMIT := deg_to_rad(42.0)
const STAFF_PALM := Vector3(0.5, 22.0, 2.0)
const SWORD_SHIFT := Vector3(0.0, 2.0, -2.5)
const TOME_SHIFT := Vector3(3.0, 11.0, 6.0)

var staff_bone := -1
var staff_palm := STAFF_PALM
var shared_cast_player: AnimationPlayer
## The exports bind individual fingers to the palm. Bend only the distal
## glove geometry into a carry pose, leaving the hand joint, cuff and
## retargeted arm animation intact. An empty hand uses the authored mesh.
var hand_mesh: MeshInstance3D
var open_hand: ArrayMesh
var closed_hand: ArrayMesh
var weapon_held := true
var offhand_held := false
var left_index := -1
var left_bind := Transform3D.IDENTITY
static var carry_meshes: Dictionary = {}
static var melee_carry_meshes: Dictionary = {}
static var left_carry_meshes: Dictionary = {}

## Returns socket offsets in bone units for the supported bundled props.
func configure(model: Node3D, skeleton: Skeleton3D, mage: bool, shared_body := false, shared_melee := false) -> Dictionary:
	_prepare_hand(model, skeleton, mage and not shared_body, shared_melee)
	if shared_melee:
		left_index = _bind_index(hand_mesh, skeleton, &"LeftHand")
		if left_index >= 0:
			left_bind = hand_mesh.skin.get_bind_pose(left_index)
	if mage:
		staff_bone = skeleton.find_bone(STAFF_BONE)
		if shared_body and staff_bone >= 0:
			staff_palm = skeleton.get_bone_rest(staff_bone).origin
			shared_cast_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var anchors := {}
		var tome := model.find_child("MAGE_Tome", true, false) as MeshInstance3D
		_shift_prop(tome, skeleton, &"LeftHand", TOME_SHIFT)
		var cover_center := contact_point(tome, skeleton, &"LeftHand")
		if cover_center.is_finite():
			anchors["offhand"] = cover_center
		return anchors

	var handle := model.find_child("WEAPON_Handle", true, false) as MeshInstance3D
	if handle == null:
		return {}
	for prop in model.find_children("WEAPON_*", "MeshInstance3D", true, false):
		_shift_prop(prop, skeleton, &"RightHand", SWORD_SHIFT)
	var grip := contact_point(handle, skeleton, &"RightHand")
	return {"weapon": grip} if grip.is_finite() else {}

func _process_modification() -> void:
	if staff_bone < 0:
		return
	var skeleton := get_skeleton()
	skeleton.set_bone_pose_position(staff_bone, staff_palm)
	if shared_cast_player == null or not shared_cast_player.current_animation.begins_with("Mage_"):
		return
	# Both the wrist and its child grip are blended into a cast. Their
	# combined rotation can tip the shaft farther than either authored pose.
	var grip := skeleton.get_bone_global_pose(staff_bone)
	var shaft := grip.basis.y.normalized()
	var tilt := shaft.angle_to(Vector3.UP)
	if tilt <= SHARED_CAST_STAFF_LIMIT:
		return
	var toward_up := Quaternion(shaft, Vector3.UP)
	var correction := Quaternion.IDENTITY.slerp(toward_up, (tilt - SHARED_CAST_STAFF_LIMIT) / tilt)
	var wrist := skeleton.get_bone_global_pose(skeleton.get_bone_parent(staff_bone))
	var local := wrist.basis.inverse() * Basis(correction) * grip.basis
	skeleton.set_bone_pose_rotation(staff_bone, local.orthonormalized().get_rotation_quaternion())

static func _bind_index(mesh: MeshInstance3D, skeleton: Skeleton3D, joint: StringName) -> int:
	if mesh == null or mesh.skin == null:
		return -1
	var bone := skeleton.find_bone(joint)
	if bone < 0:
		return -1
	for index in mesh.skin.get_bind_count():
		var name := mesh.skin.get_bind_name(index)
		if name == joint or (name == &"" and mesh.skin.get_bind_bone(index) == bone):
			return index
	return -1

static func contact_point(mesh: MeshInstance3D, skeleton: Skeleton3D, joint: StringName) -> Vector3:
	var index := _bind_index(mesh, skeleton, joint)
	if index < 0:
		return Vector3.INF
	return mesh.skin.get_bind_pose(index) * mesh.mesh.get_aabb().get_center()

static func _shift_prop(mesh: MeshInstance3D, skeleton: Skeleton3D, joint: StringName, offset: Vector3) -> void:
	var index := _bind_index(mesh, skeleton, joint)
	if index < 0:
		return
	var skin := mesh.skin.duplicate() as Skin
	var bind := skin.get_bind_pose(index)
	bind.origin += offset
	skin.set_bind_pose(index, bind)
	mesh.skin = skin

func set_weapon_held(held: bool) -> void:
	weapon_held = held
	_sync_hands()

func set_offhand_held(held: bool) -> void:
	if left_index >= 0:
		offhand_held = held
		_sync_hands()

func _sync_hands() -> void:
	if hand_mesh != null and closed_hand != null:
		var mesh := closed_hand if weapon_held else open_hand
		if offhand_held:
			if not left_carry_meshes.has(mesh):
				left_carry_meshes[mesh] = _make_carry_mesh(mesh, left_bind, left_index, Vector2(-1.4, 10.5), 3.9, -1.0, 2.05)
			mesh = left_carry_meshes[mesh]
		hand_mesh.mesh = mesh

func _prepare_hand(model: Node3D, skeleton: Skeleton3D, mage: bool, shared_melee: bool) -> void:
	hand_mesh = model.find_child("char1", true, false) as MeshInstance3D
	var index := _bind_index(hand_mesh, skeleton, &"RightHand")
	if index < 0:
		return
	open_hand = hand_mesh.mesh as ArrayMesh
	if open_hand == null or open_hand.get_blend_shape_count() > 0:
		return
	var cache := melee_carry_meshes if shared_melee else carry_meshes
	if not cache.has(open_hand):
		var knuckle := Vector2(0.0, 26.0) if mage else Vector2(1.4, 10.5)
		var radius := 3.9 if shared_melee else (4.6 if mage else 5.1)
		var bind := hand_mesh.skin.get_bind_pose(index)
		cache[open_hand] = _make_carry_mesh(open_hand, bind, index, knuckle, radius, 1.0, 2.05 if shared_melee else 1.65)
	closed_hand = cache[open_hand]
	set_weapon_held(true)

static func _make_carry_mesh(source: ArrayMesh, bind: Transform3D, hand_index: int, knuckle: Vector2, radius: float,
		curl_sign: float, angle_limit: float) -> ArrayMesh:
	var result := ArrayMesh.new()
	var inverse := bind.affine_inverse()
	var rotation := bind.basis.orthonormalized()
	var inverse_rotation := rotation.inverse()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var influences := int(bones.size() / vertices.size())
		for vertex in vertices.size():
			var hand_weight := 0.0
			for joint in influences:
				var flat_index := vertex * influences + joint
				if bones[flat_index] == hand_index:
					hand_weight += weights[flat_index]
			if hand_weight < 0.8:
				continue
			var point := bind * vertices[vertex]
			var distance := point.y - knuckle.y
			if distance <= 0.0:
				continue
			var angle := minf(distance / radius, angle_limit)
			var local_x := (point.x - knuckle.x) * curl_sign
			point.x = knuckle.x + curl_sign * (radius * (1.0 - cos(angle)) + local_x * cos(angle))
			point.y = knuckle.y + (radius - local_x) * sin(angle)
			vertices[vertex] = inverse * point
			var curl := inverse_rotation * Basis(Vector3.FORWARD, angle * curl_sign) * rotation
			if vertex < normals.size():
				normals[vertex] = (curl * normals[vertex]).normalized()
			var tangent_index := vertex * 4
			if tangent_index + 3 < tangents.size():
				var tangent := curl * Vector3(tangents[tangent_index], tangents[tangent_index + 1], tangents[tangent_index + 2])
				tangents[tangent_index] = tangent.x
				tangents[tangent_index + 1] = tangent.y
				tangents[tangent_index + 2] = tangent.z
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_TANGENT] = tangents
		var flags := source.surface_get_format(surface) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		result.add_surface_from_arrays(source.surface_get_primitive_type(surface), arrays, [], _surface_lods(source, surface, vertices.size()), flags)
		result.surface_set_material(surface, source.surface_get_material(surface))
		result.surface_set_name(surface, source.surface_get_name(surface))
	return result

## Preserve the importer's LOD thresholds and packed index order.
static func _surface_lods(source: ArrayMesh, surface: int, vertex_count: int) -> Dictionary:
	var data := RenderingServer.mesh_get_surface(source.get_rid(), surface)
	var packed: Array = data.get("lods", [])
	var result := {}
	for lod in packed:
		var bytes: PackedByteArray = lod["index_data"]
		if vertex_count > 65536:
			result[lod["edge_length"]] = bytes.to_int32_array()
		else:
			var indices := PackedInt32Array()
			indices.resize(bytes.size() >> 1)
			for index in indices.size():
				indices[index] = bytes.decode_u16(index * 2)
			result[lod["edge_length"]] = indices
	return result
