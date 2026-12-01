extends RefCounted
## Pose directions in shared skeleton space. +Z is forward and -X is character right.
## Arms drive the existing sockets; the source idle keeps its breathing and foot positions.

const ROGUE := {
	"Right": [Vector3(-.30, -.95, .09), Vector3(-.15, -.32, .94),
		Vector3(-.4725, .6163, .63), Vector3(-.54, -.26, .80)],
	"Left": [Vector3(.30, -.94, .16), Vector3(.29, -.12, .95),
		Vector3(.5819, .5674, .5826), Vector3(.58, .12, .80)]
}
const CLERIC := {
	"Right": [Vector3(-.38, -.92, .09), Vector3(-.18, .39, .90),
		Vector3(-.2484, -.4276, .8692), Vector3(-.16, .96, .22)],
	"Left": [Vector3(.32, -.89, .32), Vector3(.20, .22, .96),
		Vector3(-.6684, .5099, .5414), Vector3(.18, .04, .98)]
}

static func make_clip(source: Animation, rig: Skeleton3D, class_id: String) -> Animation:
	if source == null or source.get_track_count() == 0:
		return null
	var clip := source.duplicate() as Animation
	var stance := ROGUE if class_id == "rogue" else CLERIC
	var rotations := {}
	for side in stance:
		rotations.merge(_arm(rig, side, stance[side]))
	if rotations.size() != 6:
		return null
	var skeleton_path := clip.track_get_path(0).get_concatenated_names()
	# Imported Idle has no keys for unchanged bones. Explicit bind tracks make
	# the mixer release joints that were posed by the preceding attack or roll.
	for bone in rig.get_bone_count():
		var path := NodePath("%s:%s" % [skeleton_path, rig.get_bone_name(bone)])
		var rest := rig.get_bone_rest(bone)
		_add_bind_tracks(clip, path, rest)
	for joint in rotations:
		var path := NodePath("%s:%s" % [skeleton_path, joint])
		var track := clip.find_track(path, Animation.TYPE_ROTATION_3D)
		var correction: Quaternion = rotations[joint]
		for key in clip.track_get_key_count(track):
			var authored: Quaternion = clip.track_get_key_value(track, key)
			clip.track_set_key_value(track, key, (correction * authored).normalized())
	return clip

static func _add_bind_tracks(clip: Animation, path: NodePath, rest: Transform3D) -> void:
	if clip.find_track(path, Animation.TYPE_POSITION_3D) < 0:
		var track := clip.add_track(Animation.TYPE_POSITION_3D)
		clip.track_set_path(track, path)
		clip.position_track_insert_key(track, 0.0, rest.origin)
	if clip.find_track(path, Animation.TYPE_ROTATION_3D) < 0:
		var track := clip.add_track(Animation.TYPE_ROTATION_3D)
		clip.track_set_path(track, path)
		clip.rotation_track_insert_key(track, 0.0, rest.basis.get_rotation_quaternion())
	if clip.find_track(path, Animation.TYPE_SCALE_3D) < 0:
		var track := clip.add_track(Animation.TYPE_SCALE_3D)
		clip.track_set_path(track, path)
		clip.scale_track_insert_key(track, 0.0, rest.basis.get_scale())

static func _arm(rig: Skeleton3D, side: String, directions: Array) -> Dictionary:
	var arm_name := StringName(side + "Arm")
	var forearm_name := StringName(side + "ForeArm")
	var hand_name := StringName(side + "Hand")
	var arm := rig.find_bone(arm_name)
	var forearm := rig.find_bone(forearm_name)
	var hand := rig.find_bone(hand_name)
	if arm < 0 or forearm < 0 or hand < 0:
		return {}
	var shoulder := rig.get_bone_parent(arm)
	if shoulder < 0 or rig.get_bone_parent(forearm) != arm or rig.get_bone_parent(hand) != forearm:
		return {}
	var shoulder_basis := rig.get_bone_global_rest(shoulder).basis.orthonormalized()
	var arm_rest := rig.get_bone_rest(arm)
	var forearm_rest := rig.get_bone_rest(forearm)
	var hand_rest := rig.get_bone_rest(hand)
	var arm_world := _aim(shoulder_basis * arm_rest.basis, forearm_rest.origin, directions[0])
	var forearm_world := _aim(arm_world * forearm_rest.basis, hand_rest.origin, directions[1])
	var hand_world := _aim(forearm_world * hand_rest.basis, directions[2], directions[3])
	return {
		arm_name: _correction(shoulder_basis, arm_world, arm_rest.basis),
		forearm_name: _correction(arm_world, forearm_world, forearm_rest.basis),
		hand_name: _correction(forearm_world, hand_world, hand_rest.basis)
	}

static func _aim(basis: Basis, local_axis: Vector3, direction: Vector3) -> Basis:
	var start := (basis * local_axis).normalized()
	return (Basis(Quaternion(start, direction.normalized())) * basis).orthonormalized()

static func _correction(parent: Basis, goal: Basis, rest: Basis) -> Quaternion:
	return (parent.inverse() * goal * rest.inverse()).orthonormalized().get_rotation_quaternion()
