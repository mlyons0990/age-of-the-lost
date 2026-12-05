extends RefCounted
## Rig range-of-motion (ROM) test: turns every joint of a skinned character through each of its local axes and
## checks the rig really works there. Works on any Node3D holding a Skeleton3D and skinned MeshInstance3Ds (the
## heroes, the Act I cast, the outfits, anything rigged later), so a new character is checked by one call:
##
##     var report := RIG_ROM.analyse(character_root)     # numbers + pass / fail per joint and axis
##     RIG_ROM.Driver.new().start(character_root)         # live: the joints sweep one by one, then a 360 turn
##
## For each joint x axis x direction (to the joint's limit, both ways) it checks, by skinning a sample of the
## mesh on the CPU exactly as the GPU does:
##   actuation  the bone turns by the angle asked (the pose is applied)
##   pivot      the joint turns about itself (its origin stays put)
##   rigid      every bone below it keeps its length to the joint (segments do not stretch)
##   drives     the joint moves the skin it is weighted to (a joint with no skin is a "helper", e.g. head_end)
##   isolated   skin with no weight on the joint or anything below it does not move (no stray weights)
##   bounded    no vertex moves further than a rigid turn allows (no exploding / torn skin from bad bind poses)
##   restores   putting the joint back returns the skin exactly to rest
## In-game: F9 in the rig lab runs the live sweep on the player (rig_lab.gd). Test: tests/verify_rig_rom.gd.

## Range per joint in degrees, applied each way about each local axis (human-ish limits, generous for testing).
## Matched by bone name (Meshy / Mixamo style names); anything else gets DEFAULT_LIMIT.
const LIMITS := {
	"Hips": 30.0, "Spine02": 25.0, "Spine01": 25.0, "Spine": 25.0, "neck": 35.0, "Neck": 35.0, "Head": 45.0,
	"Shoulder": 20.0, "ForeArm": 75.0, "Arm": 85.0, "Hand": 55.0,
	"UpLeg": 70.0, "ToeBase": 30.0, "Leg": 75.0, "Foot": 35.0,
}
const DEFAULT_LIMIT := 30.0
## Leaf helper bones the auto-rigger adds with no skin of their own (end markers); they must still actuate.
const HELPERS := ["head_end", "headfront", "HeadTop_End", "head_end_end"]
const NAMES := {
	"Hips": "Pelvis (root)", "Spine02": "Lower spine", "Spine01": "Mid spine", "Spine": "Chest",
	"neck": "Neck", "Neck": "Neck", "Head": "Head", "head_end": "Head end (helper)", "headfront": "Head front (helper)",
	"Shoulder": "clavicle", "Arm": "shoulder", "ForeArm": "elbow", "Hand": "wrist",
	"UpLeg": "hip", "Leg": "knee", "Foot": "ankle", "ToeBase": "toes",
}
const AXES := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
const AXIS_NAMES := ["X", "Y", "Z"]

static func limit_for(bone_name: String) -> float:
	if LIMITS.has(bone_name): return LIMITS[bone_name]
	for side in ["Left", "Right", "L_", "R_"]:
		if bone_name.begins_with(side):
			var part := bone_name.substr(side.length())
			if LIMITS.has(part): return LIMITS[part]
	return DEFAULT_LIMIT

## Readable joint name: "Left elbow", "Chest", ...
static func label(bone_name: String) -> String:
	if NAMES.has(bone_name): return NAMES[bone_name]
	for side in ["Left", "Right"]:
		if bone_name.begins_with(side) and NAMES.has(bone_name.substr(side.length())):
			return "%s %s" % [side, NAMES[bone_name.substr(side.length())]]
	return bone_name

static func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.find_children("*", "Skeleton3D", true, false): return c
	return null

## Skinned meshes driven by this skeleton.
static func skinned_meshes(root: Node, sk: Skeleton3D) -> Array:
	var out := []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or m.skin == null: continue
		if m.get_node_or_null(m.skeleton) != sk: continue
		out.append(m)
	return out

## Joints to test: every bone (helpers included), in skeleton order.
static func joints(sk: Skeleton3D) -> Array:
	var out := []
	for b in sk.get_bone_count(): out.append(b)
	return out

static func _subtree(sk: Skeleton3D, bone: int) -> Dictionary:
	var s := {bone: true}
	var stack := [bone]
	while not stack.is_empty():
		var b: int = stack.pop_back()
		for c in sk.get_bone_children(b):
			s[c] = true; stack.append(c)
	return s

## CPU skinning cache: per sampled vertex, its (skeleton bone, weight, bind-space position) influences.
class SkinSample:
	var inf_bone := PackedInt32Array()     # flat, 4 per vertex (-1 = none)
	var inf_w := PackedFloat32Array()
	var inf_p := PackedVector3Array()
	var count := 0
	var per := 4
	var bind_err := 0.0                    # skeleton units: how far the binds disagree at rest (see build)
	var bind_worst := ""

	func build(meshes: Array, sk: Skeleton3D, stride: int) -> void:
		for mi in meshes:
			var m := mi as MeshInstance3D
			var skin := m.skin
			var bind_to_bone := PackedInt32Array()
			for bi in skin.get_bind_count():
				var bn := skin.get_bind_name(bi)
				bind_to_bone.append(sk.find_bone(bn) if bn != &"" else skin.get_bind_bone(bi))
			# bind consistency: with the skeleton at rest, rest_global(bone) * bind(bone) is the same mesh placement for
			# every bound bone; a wrong bind pose, or skin bound to the wrong bone, breaks the agreement
			var box := m.mesh.get_aabb()
			var ref := Transform3D()
			var have_ref := false
			for bi in skin.get_bind_count():
				if bind_to_bone[bi] < 0: continue
				var mt := sk.get_bone_global_pose(bind_to_bone[bi]) * skin.get_bind_pose(bi)
				if not have_ref: ref = mt; have_ref = true; continue
				for c in 8:
					var d := (mt * box.get_endpoint(c) - ref * box.get_endpoint(c)).length()
					if d > bind_err: bind_err = d; bind_worst = sk.get_bone_name(bind_to_bone[bi])
			for s in m.mesh.get_surface_count():
				var arr := m.mesh.surface_get_arrays(s)
				var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var bones = arr[Mesh.ARRAY_BONES]
				var w = arr[Mesh.ARRAY_WEIGHTS]
				if bones == null or w == null or v.is_empty(): continue
				var p: int = bones.size() / v.size()
				for i in range(0, v.size(), stride):
					var used := 0
					for k in p:
						var wt: float = w[i * p + k]
						if wt <= 0.0 or used >= per: continue
						var bi: int = bones[i * p + k]
						inf_bone.append(bind_to_bone[bi]); inf_w.append(wt)
						inf_p.append(skin.get_bind_pose(bi) * v[i]); used += 1
					for k in range(used, per):
						inf_bone.append(-1); inf_w.append(0.0); inf_p.append(Vector3.ZERO)
					count += 1

	## Skinned positions (skeleton space) for the skeleton's current pose.
	func deform(sk: Skeleton3D) -> PackedVector3Array:
		var g: Array[Transform3D] = []
		for b in sk.get_bone_count(): g.append(sk.get_bone_global_pose(b))
		var out := PackedVector3Array(); out.resize(count)
		for i in count:
			var acc := Vector3.ZERO
			for k in per:
				var b := inf_bone[i * per + k]
				if b < 0: continue
				acc += inf_w[i * per + k] * (g[b] * inf_p[i * per + k])
			out[i] = acc
		return out

	## Weight each sampled vertex takes from a set of bones.
	func weight_on(bones: Dictionary) -> PackedFloat32Array:
		var out := PackedFloat32Array(); out.resize(count)
		for i in count:
			var s := 0.0
			for k in per:
				var b := inf_bone[i * per + k]
				if b >= 0 and bones.has(b): s += inf_w[i * per + k]
			out[i] = s
		return out

## Full ROM report for one character. opts: stride (vertex sampling, default 5), only (Array of bone names).
## Leaves the skeleton at rest. Returns {ok, joints: [{bone, name, label, limit, helper, skin_verts, ok,
## axes: [{axis, dir, angle_deg, turned_deg, pivot_m, stretch_m, moved_m, stray_m, bound_ok, restore_m, ok,
## fails: [...]}]}], height_m, sampled, fails: [...]}.
static func analyse(root: Node3D, opts := {}) -> Dictionary:
	var sk := _find_skeleton(root)
	var rep := {"ok": false, "joints": [], "fails": [], "sampled": 0, "height_m": 0.0}
	if sk == null:
		rep["fails"].append("no Skeleton3D"); return rep
	var meshes := skinned_meshes(root, sk)
	if meshes.is_empty():
		rep["fails"].append("no skinned mesh on the skeleton"); return rep
	var anim := root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var anim_was := anim.active if anim != null else false
	if anim != null: anim.active = false
	var mods := _modifiers(sk)
	for m in mods: m.active = false
	sk.reset_bone_poses()
	var ss := SkinSample.new()
	ss.build(meshes, sk, int(opts.get("stride", 5)))
	rep["sampled"] = ss.count
	var p0 := ss.deform(sk)
	var lo := INF; var hi := -INF
	for p in p0: lo = minf(lo, p.y); hi = maxf(hi, p.y)
	var unit := sk.global_transform.basis.get_scale().x / maxf(1e-6, root.global_transform.basis.get_scale().x)
	var h := (hi - lo)                       # skeleton units
	rep["height_m"] = h * unit
	var g0: Array[Transform3D] = []
	for b in sk.get_bone_count(): g0.append(sk.get_bone_global_pose(b))
	# bind: at rest the skinned mesh must sit where the modelled mesh is (a wrong bind pose or a joint bound to the
	# wrong bone shows up here, before any joint turns)
	var bind_err := ss.bind_err
	rep["bind_m"] = bind_err * unit
	if bind_err > 0.01 * h: rep["fails"].append("bind poses disagree at rest by %.3f m (worst %s): bad bind or skin on the wrong bone" % [bind_err * unit, ss.bind_worst])
	var only: Array = opts.get("only", [])
	for b in joints(sk):
		var bn := sk.get_bone_name(b)
		if not only.is_empty() and not bn in only: continue
		var sub := _subtree(sk, b)
		var wsub := ss.weight_on(sub)
		var wown := ss.weight_on({b: true})
		var skin_verts := 0
		for w in wown: if w > 0.0: skin_verts += 1
		var helper := bn in HELPERS or (skin_verts == 0 and sk.get_bone_children(b).is_empty())
		var lim := limit_for(bn)
		var pivot0 := g0[b].origin
		var rmax := 0.0
		for i in ss.count:
			if wsub[i] > 0.0: rmax = maxf(rmax, (p0[i] - pivot0).length())
		var j := {"bone": b, "name": bn, "label": label(bn), "limit": lim, "helper": helper, "skin_verts": skin_verts,
			"ok": true, "axes": []}
		if skin_verts == 0 and not helper:
			# a joint with skin below it but none of its own still moves that skin; only flag one that drives nothing
			var any := false
			for w in wsub: if w > 0.0: any = true; break
			if not any:
				j["ok"] = false; rep["fails"].append("%s drives no skin" % bn)
		var rest_q := sk.get_bone_pose_rotation(b)
		for ai in 3:
			for dir in [1.0, -1.0]:
				var ang: float = deg_to_rad(lim) * dir
				sk.set_bone_pose_rotation(b, rest_q * Quaternion(AXES[ai], ang))
				var p1 := ss.deform(sk)
				var g1 := sk.get_bone_global_pose(b)
				var turned := rad_to_deg((g0[b].basis.inverse() * g1.basis).get_rotation_quaternion().get_angle())
				var pivot := (g1.origin - pivot0).length()
				var stretch := 0.0
				for c in sub:
					if c == b: continue
					var d0 := (g0[c].origin - pivot0).length()
					var d1 := (sk.get_bone_global_pose(c).origin - g1.origin).length()
					stretch = maxf(stretch, absf(d1 - d0))
				var moved := 0.0; var stray := 0.0; var worst := 0.0
				for i in ss.count:
					var d := (p1[i] - p0[i]).length()
					worst = maxf(worst, d)
					if wsub[i] > 0.5: moved = maxf(moved, d)
					elif wsub[i] <= 0.0: stray = maxf(stray, d)
				var chord := 2.0 * sin(absf(ang) * 0.5) * rmax
				sk.set_bone_pose_rotation(b, rest_q)
				var p2 := ss.deform(sk)
				var back := 0.0
				for i in ss.count: back = maxf(back, (p2[i] - p0[i]).length())
				var a := {"axis": AXIS_NAMES[ai], "dir": "+" if dir > 0 else "-", "angle_deg": lim * dir,
					"turned_deg": turned, "pivot_m": pivot * unit, "stretch_m": stretch * unit, "moved_m": moved * unit,
					"stray_m": stray * unit, "worst_m": worst * unit, "chord_m": chord * unit, "restore_m": back * unit,
					"fails": []}
				var tag := "%s %s%s" % [bn, a["axis"], a["dir"]]
				if absf(turned - lim) > 0.5: a["fails"].append("turned %.1f deg, asked %.1f" % [turned, lim])
				if pivot > 1e-4 * h: a["fails"].append("pivot drifted %.4f m" % (pivot * unit))
				if stretch > 1e-3 * h: a["fails"].append("segment stretched %.4f m" % (stretch * unit))
				if not helper and skin_verts > 0 and moved < 0.002 * h: a["fails"].append("skin did not follow (%.4f m)" % (moved * unit))
				if stray > 1e-4 * h: a["fails"].append("unweighted skin moved %.4f m (stray weights)" % (stray * unit))
				if worst > chord + 1e-3 * h: a["fails"].append("skin moved %.3f m, more than a rigid turn allows (%.3f m)" % [worst * unit, chord * unit])
				if back > 1e-5 * h: a["fails"].append("did not restore (%.5f m)" % (back * unit))
				a["ok"] = a["fails"].is_empty()
				if not a["ok"]:
					j["ok"] = false
					for f in a["fails"]: rep["fails"].append("%s: %s" % [tag, f])
				j["axes"].append(a)
		rep["joints"].append(j)
	sk.reset_bone_poses()
	for m in mods: m.active = true
	if anim != null: anim.active = anim_was
	rep["ok"] = rep["fails"].is_empty()
	return rep

static func _modifiers(sk: Skeleton3D) -> Array:
	var out := []
	for c in sk.get_children():
		if c is SkeletonModifier3D and (c as SkeletonModifier3D).active: out.append(c)
	return out

## One line per joint, for logs.
static func summary(rep: Dictionary) -> String:
	var lines := []
	for j in rep["joints"]:
		var moved := 0.0
		for a in j["axes"]: moved = maxf(moved, a["moved_m"])
		lines.append("%-14s %-22s +-%2d deg x3 axes  %s  skin %5d  max move %.3f m" % [j["name"], j["label"], int(j["limit"]),
			"ok  " if j["ok"] else "FAIL", j["skin_verts"], moved])
	return "\n".join(lines)

## Live sweep: every joint in turn swings to +limit, -limit and back on X, then Y, then Z, and finally the whole
## character turns 360 degrees. The clips and skeleton modifiers are paused while it runs and restored after.
## Signals step(label) on each new joint / axis and finished() at the end; stop() ends it early.
class Driver extends Node:
	signal step(text: String)
	signal finished
	var root: Node3D
	var sk: Skeleton3D
	var anim: AnimationPlayer
	var anim_was := false
	var mods := []
	var steps := []            # [bone, axis index]
	var seconds_per_axis := 1.2
	var turn_seconds := 4.0
	var i := 0
	var t := 0.0
	var pivot: Node3D
	var pivot_rot := 0.0
	var running := false
	var R: GDScript
	var done := false

	## live = false: nothing plays by itself; call advance(dt) to step it (offline capture).
	func start(character: Node3D, per_axis := 1.2, only := [], live := true) -> void:
		R = load("res://scripts/three_d/rig_rom.gd")
		root = character
		sk = R._find_skeleton(character)
		if sk == null: finished.emit(); queue_free(); return
		seconds_per_axis = per_axis
		anim = character.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim != null: anim_was = anim.active; anim.active = false
		mods = R._modifiers(sk)
		for m in mods: m.active = false
		sk.reset_bone_poses()
		for b in sk.get_bone_count():
			if not only.is_empty() and not sk.get_bone_name(b) in only: continue
			for ai in 3: steps.append([b, ai])
		pivot = sk.get_parent() as Node3D
		pivot_rot = pivot.rotation.y if pivot != null else 0.0
		if get_parent() == null: character.add_child(self)
		running = live
		_announce()

	func _announce() -> void:
		if i < steps.size():
			var b: int = steps[i][0]
			step.emit("%s  %s axis  +-%d deg" % [R.label(sk.get_bone_name(b)), R.AXIS_NAMES[steps[i][1]], int(R.limit_for(sk.get_bone_name(b)))])
		else:
			step.emit("Full turn 360 deg")

	## Pose for progress u in [0, 1] of the current step: 0 -> +limit -> -limit -> 0.
	func pose_at(u: float) -> void:
		if i < steps.size():
			var b: int = steps[i][0]
			var ai: int = steps[i][1]
			sk.reset_bone_poses()
			var ang: float = deg_to_rad(R.limit_for(sk.get_bone_name(b))) * sin(u * TAU)
			sk.set_bone_pose_rotation(b, sk.get_bone_rest(b).basis.get_rotation_quaternion() * Quaternion(R.AXES[ai], ang))
		elif pivot != null:
			sk.reset_bone_poses()
			pivot.rotation.y = pivot_rot + u * TAU

	## Advance by dt; returns false once done (used by the live _process and by offline frame capture).
	func advance(dt: float) -> bool:
		t += dt
		var dur := seconds_per_axis if i < steps.size() else turn_seconds
		if t >= dur:
			t -= dur; i += 1
			if i > steps.size():
				done = true; stop(); return false
			_announce()
			dur = seconds_per_axis if i < steps.size() else turn_seconds
		pose_at(clampf(t / dur, 0.0, 1.0))
		return true

	func _process(delta: float) -> void:
		if running: advance(delta)

	func stop() -> void:
		if steps.is_empty() and not running: return
		running = false
		if is_instance_valid(sk): sk.reset_bone_poses()
		if is_instance_valid(pivot): pivot.rotation.y = pivot_rot
		for m in mods: if is_instance_valid(m): m.active = true
		if is_instance_valid(anim): anim.active = anim_was
		steps = []
		finished.emit()
		if get_parent() != null: queue_free()
