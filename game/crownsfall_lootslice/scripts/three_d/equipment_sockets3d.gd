extends Node
## Non-destructive 3D equipment sockets for AOTL's articulated heroes.
## Actual inventory systems can call equip_scene()/unequip() without modifying
## any baked animation, imported GLB, or skinned mesh. Runtime-only attachment.

const SLOT_BONES := {
	"weapon": ["WeaponRoot", "MAGE_Staff_Grip", "HandR", "RightHand"],    # RightHand: pilot knight (right-handed, sword)
	"offhand": ["ShieldRoot", "HandL", "LeftHand"]     # LeftHand: pilot knight (shield)
}

var skeleton: Skeleton3D
var model_root: Node3D
var sockets: Dictionary = {}
var equipped: Dictionary = {}
var built_in: Dictionary = {}
var original_visibility: Dictionary = {}
var available: bool = false
var mount_frames: Dictionary = {}
var hand_grips: Node
var inventory_equipped: Dictionary = {}

static func belongs_to_slot(mesh_name: String, slot: String) -> bool:
	var s := mesh_name.to_lower()
	if slot == "weapon":
		return s.contains("weapon_") or s.begins_with("mage_staff")
	if slot == "offhand":
		return s.contains("shield_") or s.begins_with("mage_tome")
	return false

func configure(imported_model: Node3D, grip_origins: Dictionary = {}) -> bool:
	model_root = imported_model
	var candidates := model_root.find_children("*", "Skeleton3D", true, false)
	if candidates.is_empty():
		return false
	skeleton = candidates[0] as Skeleton3D
	if skeleton == null:
		return false
	# Replacement meshes and offsets are authored in metres. The two pilot
	# skeletons have imported centimetre units below the model root.
	var model_to_skeleton := Transform3D.IDENTITY
	var ancestor: Node = skeleton
	while ancestor != model_root:
		if ancestor is Node3D:
			model_to_skeleton = ancestor.transform * model_to_skeleton
		ancestor = ancestor.get_parent()
	var skeleton_scale := model_to_skeleton.basis.get_scale().abs()
	var mount_basis := Basis.from_scale(Vector3.ONE / skeleton_scale)
	for slot in ["weapon", "offhand"]:
		var bone_name := ""
		for option in SLOT_BONES[slot]:
			if skeleton.find_bone(option) >= 0:
				bone_name = option
				break
		if bone_name.is_empty():
			continue
		var socket := BoneAttachment3D.new()
		socket.name = "EquipmentSocket_" + slot
		socket.bone_name = bone_name
		socket.override_pose = false
		skeleton.add_child(socket)
		sockets[slot] = socket
		equipped[slot] = null
		mount_frames[slot] = Transform3D(mount_basis, grip_origins.get(slot, Vector3.ZERO))
		built_in[slot] = []
	for candidate in model_root.find_children("*", "MeshInstance3D", true, false):
		var mesh := candidate as MeshInstance3D
		for slot in sockets:
			if belongs_to_slot(mesh.name, slot):
				built_in[slot].append(mesh)
				original_visibility[mesh.get_instance_id()] = mesh.visible
	available = not sockets.is_empty()
	return available

func has_slot(slot: String) -> bool:
	return sockets.has(slot)

func get_socket(slot: String) -> BoneAttachment3D:
	return sockets.get(slot) as BoneAttachment3D

func equip_scene(slot: String, scene: PackedScene, local_offset: Transform3D = Transform3D.IDENTITY) -> bool:
	if not has_slot(slot) or scene == null:
		return false
	var instance := scene.instantiate()
	var item := instance as Node3D
	if item == null:
		instance.free()
		return false
	if not equip_node(slot, item, local_offset):
		item.free()
		return false
	return true

func equip_node(slot: String, item: Node3D, local_offset: Transform3D = Transform3D.IDENTITY) -> bool:
	if not has_slot(slot) or item == null or item.get_parent() != null:
		return false
	unequip(slot)
	var socket := get_socket(slot)
	socket.add_child(item)
	item.transform = mount_frames[slot] * local_offset
	equipped[slot] = item
	_sync_builtin_visibility(slot)
	return true

func unequip(slot: String) -> void:
	if not has_slot(slot):
		return
	var item: Node3D = equipped.get(slot) as Node3D
	if is_instance_valid(item):
		item.hide()
		item.queue_free()
	equipped[slot] = null
	_sync_builtin_visibility(slot)

func unequip_all() -> void:
	for slot in sockets:
		unequip(slot)

## Inventory controls whether the model's baked item is eligible to show.
## A socket attachment takes precedence until it is removed.
func set_builtin_equipped(slot: String, present: bool) -> void:
	inventory_equipped[slot] = present
	_sync_builtin_visibility(slot)

func _sync_builtin_visibility(slot: String) -> void:
	var attached := is_instance_valid(equipped.get(slot))
	var show := bool(inventory_equipped.get(slot, true)) and not attached
	if slot == "weapon" and is_instance_valid(hand_grips):
		hand_grips.set_weapon_held(attached or show)
	for mesh in built_in.get(slot, []):
		if not is_instance_valid(mesh):
			continue
		var original := bool(original_visibility.get(mesh.get_instance_id(), true))
		mesh.visible = original and show

func status() -> Dictionary:
	var out := {}
	for slot in ["weapon", "offhand"]:
		out[slot] = {
			"socket": get_socket(slot).bone_name if has_slot(slot) else "",
			"equipped": is_instance_valid(equipped.get(slot)),
			"builtin_mesh_count": (built_in[slot] as Array).size() if has_slot(slot) else 0
		}
	return out
