extends Node
## Non-destructive 3D equipment sockets for AOTL's articulated Warrior.
## Actual inventory systems can call equip_scene()/unequip() without modifying
## any baked animation, imported GLB, or skinned mesh. Runtime-only attachment.
## Armed heroes (12-05) carry authored grip frames, `SOCKET_weapon` / `SOCKET_offhand`, under their hand / forearm
## bones: origin in the fist (or on the forearm for a shield), +Y toward the tip, +X along the edge. Any held weapon
## GLB from tools/weapons/swap_hero_weapons.py (models/weapons/held/, grip at its origin, same axes) drops in at
## identity and is held exactly like the fitted original.

const SLOT_BONES := {
	"weapon": ["WeaponRoot", "HandR", "RightHand"],    # RightHand: pilot knight (right-handed, sword)
	"offhand": ["ShieldRoot", "HandL", "LeftHand"]     # LeftHand: pilot knight (shield)
}

var skeleton: Skeleton3D
var model_root: Node3D
var sockets: Dictionary = {}       # slot -> Node3D (authored grip frame, or a BoneAttachment3D on the hand)
var authored: Dictionary = {}      # slot -> true when the socket is an authored grip frame
var equipped: Dictionary = {}
var built_in: Dictionary = {}
var original_visibility: Dictionary = {}
var available: bool = false

static func belongs_to_slot(mesh_name: String, slot: String) -> bool:
	var s := mesh_name.to_lower()
	if s.contains("shield_grip"):
		return false                  # the leather bar inside the off-hand fist stays with the hand
	if slot == "weapon":
		return (s.contains("weapon_") and not s.contains("daggerl")) or s.contains("mage_staff")
	if slot == "offhand":
		return s.contains("shield_") or s.contains("weapon_daggerl")
	return false

func configure(imported_model: Node3D) -> bool:
	model_root = imported_model
	var candidates := model_root.find_children("*", "Skeleton3D", true, false)
	if candidates.is_empty():
		return false
	skeleton = candidates[0] as Skeleton3D
	if skeleton == null:
		return false
	for slot in ["weapon", "offhand"]:
		var frame := model_root.find_child("SOCKET_" + slot, true, false) as Node3D
		if frame != null:
			sockets[slot] = frame
			authored[slot] = true
			equipped[slot] = null
			built_in[slot] = []
			continue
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

func get_socket(slot: String) -> Node3D:
	return sockets.get(slot) as Node3D

func has_authored_grip(slot: String) -> bool:
	return authored.get(slot, false)

func get_equipped(slot: String) -> Node3D:
	var item = equipped.get(slot)
	return item as Node3D if is_instance_valid(item) else null

## Bone name the slot follows (the authored frame's BoneAttachment3D parent, or the socket itself).
func socket_bone(slot: String) -> String:
	var n: Node = get_socket(slot)
	while n != null and not n is BoneAttachment3D:
		n = n.get_parent()
	return (n as BoneAttachment3D).bone_name if n != null else ""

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
	item.transform = local_offset
	if authored.get(slot, false):
		preload("res://scripts/three_d/hero_toon.gd").apply(item)
	equipped[slot] = item
	_set_builtin_visibility(slot, false)
	return true

func unequip(slot: String) -> void:
	if not has_slot(slot):
		return
	var item: Node3D = equipped.get(slot) as Node3D
	if is_instance_valid(item):
		item.queue_free()
	equipped[slot] = null
	_set_builtin_visibility(slot, true)

func unequip_all() -> void:
	for slot in sockets:
		unequip(slot)

func _set_builtin_visibility(slot: String, restore: bool) -> void:
	for mesh in built_in.get(slot, []):
		if not is_instance_valid(mesh):
			continue
		var original := bool(original_visibility.get(mesh.get_instance_id(), true))
		mesh.visible = original if restore else false

func status() -> Dictionary:
	var out := {}
	for slot in ["weapon", "offhand"]:
		out[slot] = {
			"socket": socket_bone(slot) if has_slot(slot) else "",
			"authored": has_authored_grip(slot),
			"equipped": is_instance_valid(equipped.get(slot)),
			"builtin_mesh_count": (built_in[slot] as Array).size() if has_slot(slot) else 0
		}
	return out
