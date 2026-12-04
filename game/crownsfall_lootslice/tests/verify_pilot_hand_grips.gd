extends SceneTree
## Runs both shipped GLBs through the real rig controller and equipment API.

const LAB := preload("res://scripts/three_d/rig_lab.gd")
const GRIPS := preload("res://scripts/three_d/pilot_hand_grips.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + label)

func _run() -> void:
	for hero in ["warrior", "mage"]:
		await _verify_hero(hero)
	print("PILOT HAND GRIPS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _verify_hero(hero: String) -> void:
	var lab = LAB.new()
	lab.use_pilot_knight_candidate = hero == "warrior"
	lab.use_pilot_mage_candidate = hero == "mage"
	root.add_child(lab)
	await physics_frame
	await process_frame
	var actor = lab.player
	var sockets = actor.equipment_sockets
	var grips: SkeletonModifier3D = sockets.hand_grips
	_check(is_instance_valid(grips) and grips.closed_hand != null, hero + ": grip pose built from the imported hand mesh")
	if not is_instance_valid(grips) or grips.closed_hand == null:
		lab.queue_free()
		await process_frame
		return
	var before: ArrayMesh = grips.open_hand
	var after: ArrayMesh = grips.closed_hand
	var hand: MeshInstance3D = grips.hand_mesh
	_check(hand.mesh == after and after.get_surface_count() == before.get_surface_count(), hero + ": equipped hand uses its carry pose")
	var original := before.surface_get_arrays(0)
	var corrected := after.surface_get_arrays(0)
	_check(original[Mesh.ARRAY_INDEX] == corrected[Mesh.ARRAY_INDEX]
		and original[Mesh.ARRAY_TEX_UV] == corrected[Mesh.ARRAY_TEX_UV]
		and original[Mesh.ARRAY_BONES] == corrected[Mesh.ARRAY_BONES],
		hero + ": triangle order, UVs and bone indices are preserved")
	var original_lods: Array = RenderingServer.mesh_get_surface(before.get_rid(), 0).get("lods", [])
	var corrected_lods: Array = RenderingServer.mesh_get_surface(after.get_rid(), 0).get("lods", [])
	_check(original_lods == corrected_lods, hero + ": imported LOD index buffers stay intact")
	var moved := 0
	var largest := 0.0
	for vertex in original[Mesh.ARRAY_VERTEX].size():
		var point: Vector3 = original[Mesh.ARRAY_VERTEX][vertex]
		var distance := point.distance_to(corrected[Mesh.ARRAY_VERTEX][vertex])
		if distance > 0.0001:
			moved += 1
			largest = maxf(largest, distance)
	_check(moved > 20 and moved < 950 and largest > 0.015 and largest < 0.14,
		hero + ": correction stays localized (%d vertices, %.3f m max)" % [moved, largest])

	var stock := actor.blade_segment() as Dictionary
	_check(not stock.is_empty() if hero == "warrior" else stock.is_empty(), hero + ": bundled sword alone exposes swept-blade geometry")
	sockets.set_builtin_equipped("weapon", false)
	_check(hand.mesh == before and actor.blade_segment().is_empty(), hero + ": empty hand opens and clears stock blade samples")
	var replacement := Node3D.new()
	sockets.equip_node("weapon", replacement, Transform3D(Basis.IDENTITY, Vector3(0, 0.2, 0)))
	await process_frame
	var replacement_scale := replacement.global_basis.get_scale()
	var mount: BoneAttachment3D = sockets.get_socket("weapon")
	var origin_in_bone: Transform3D = sockets.mount_frames["weapon"]
	var mount_position := mount.to_global(origin_in_bone.origin)
	_check(replacement_scale.is_equal_approx(Vector3.ONE)
		and absf(replacement.global_position.distance_to(mount_position) - 0.2) < 0.001,
		hero + ": replacement scale and 0.20 m offset stay in metres")
	_check(hand.mesh == after and actor.blade_segment().is_empty(), hero + ": replacement closes the hand without exposing the stock sword")
	sockets.unequip("weapon")
	_check(hand.mesh == before, hero + ": removing the replacement reopens the empty hand")
	sockets.set_builtin_equipped("weapon", true)
	_check(hand.mesh == after, hero + ": inventory re-equip restores the carry pose")

	if hero == "mage":
		_check(actor.cast_spell("Bolt"), "mage: Bolt still starts")
		await physics_frame
		await process_frame
		var skeleton: Skeleton3D = sockets.skeleton
		var wrist := skeleton.find_bone("RightHand")
		var world_wrist := skeleton.to_global(skeleton.get_bone_global_pose(wrist).origin)
		var reach := mount.global_position.distance_to(world_wrist)
		_check(reach > 0.19 and reach < 0.25, "mage: staff socket tracks the hand during Bolt (%.3f m from wrist joint)" % reach)
	lab.queue_free()
	await process_frame
