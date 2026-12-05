extends SkeletonModifier3D
## Procedural hit reaction for the hero: a quick backward snap of the spine and head that settles in ~0.3 s.
## Layered after the clip, so it works over idle, locomotion and attacks without a dedicated hit clip.

var spine_bones: PackedInt32Array = []
var axis := Vector3.RIGHT      # skeleton-space axis; positive angle tips the chest backward
var t := 1.0
var strength := 0.0
var hold := -1.0               # tests: freeze the reaction at this time instead of advancing it
const DURATION := 0.32
const MAX_ANGLE := 0.36        # radians at the peak, spread over the spine chain

func setup(sk: Skeleton3D) -> void:
	for n in ["Spine", "Spine01", "Spine02", "neck"]:
		var b := sk.find_bone(n)
		if b >= 0: spine_bones.append(b)
	var fwd := sk.get_bone_global_pose(sk.find_bone("LeftToeBase")).origin - sk.get_bone_global_pose(sk.find_bone("LeftFoot")).origin
	fwd.y = 0.0
	if fwd.length() > 0.001:
		axis = fwd.normalized().cross(Vector3.UP).normalized()   # rotating about fwd x up tips the top backward
	influence = 1.0

func kick(amount: float) -> void:
	t = 0.0
	strength = amount

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or (t >= DURATION and hold < 0.0):
		return
	if hold >= 0.0: t = hold
	else: t += sk.get_process_delta_time() if sk.is_inside_tree() else 0.016
	var k := clampf(t / DURATION, 0.0, 1.0)
	# fast attack (first 20%), eased recovery
	var env := (k / 0.2) if k < 0.2 else pow(1.0 - (k - 0.2) / 0.8, 2.0)
	var ang := MAX_ANGLE * strength * env / maxf(1.0, float(spine_bones.size()))
	for b in spine_bones:
		# local rotations stack down the chain (global sets would let each child undo its parent's turn)
		var parent_basis := sk.get_bone_global_pose(sk.get_bone_parent(b)).basis.orthonormalized()
		var local_axis := (parent_basis.inverse() * axis).normalized()
		sk.set_bone_pose_rotation(b, Quaternion(local_axis, ang) * sk.get_bone_pose_rotation(b))
