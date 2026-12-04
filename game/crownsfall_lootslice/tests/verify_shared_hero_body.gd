extends SceneTree
## Compare both GLBs through the same Godot importer.
## Pass the candidate's local GLB path after --.

const KNIGHT := "res://models/higgsfield_pilot/knight_pilot_armed.glb"
const APPEARANCE := preload("res://scripts/game/gear_visuals.gd")
const SOCKETS := preload("res://scripts/three_d/equipment_sockets3d.gd")
const SKILLS := preload("res://scripts/game/skills.gd")

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + message)

func _read(path: String) -> Node3D:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(path, state) != OK:
		return null
	var model := document.generate_scene(state) as Node3D
	if model != null:
		root.add_child(model)
	return model

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("Pass the candidate GLB path after --.")
		quit(1)
		return
	var candidate := _read(args[0])
	var donor := _read(ProjectSettings.globalize_path(KNIGHT))
	_check(candidate != null and donor != null, "Candidate and donor opened through GLTFDocument")
	if candidate == null or donor == null:
		quit(1)
		return
	var meshes := candidate.find_children("*", "MeshInstance3D")
	var rigs := candidate.find_children("*", "Skeleton3D")
	_check(meshes.size() == 1 and rigs.size() == 1, "One mesh and one skeleton without baked props")
	if meshes.size() != 1 or rigs.size() != 1:
		quit(1)
		return

	var model := meshes[0] as MeshInstance3D
	var body := model.mesh
	var source := donor.find_children("*", "Skeleton3D")[0] as Skeleton3D
	var rig := rigs[0] as Skeleton3D
	_check(model.skin != null and body.get_surface_count() == 1, "One skinned surface and atlas")
	var rests_match := rig.get_bone_count() == source.get_bone_count()
	for joint in source.get_bone_count():
		var index := rig.find_bone(source.get_bone_name(joint))
		if index < 0:
			rests_match = false
			continue
		var a := source.global_transform * source.get_bone_global_rest(joint)
		var b := rig.global_transform * rig.get_bone_global_rest(index)
		rests_match = rests_match and a.is_equal_approx(b)
	_check(rests_match, "Joint names, bind transforms and world scale match")

	var original := donor.find_child("AnimationPlayer") as AnimationPlayer
	var player := candidate.find_child("AnimationPlayer") as AnimationPlayer
	var clips := original.get_animation_list()
	_check(clips.size() == 11 and clips == player.get_animation_list(), "All 11 authored clip IDs are retained")
	for clip in clips:
		_check(_same_clip(clip, original, source, player, rig), clip + ": all joint transforms match at 11 samples")

	var sockets := SOCKETS.new()
	candidate.add_child(sockets)
	_check(sockets.configure(candidate) and sockets.sockets.size() == 4, "All four visible gear mounts resolve")
	var appearance := APPEARANCE.new()
	candidate.add_child(appearance)
	appearance.setup(candidate, SKILLS.class_data("warrior"), sockets)
	for class_id in SKILLS.playable():
		appearance.class_data = SKILLS.class_data(class_id)
		var items := {"helm": {"slot": "hood" if class_id == "mage" else "helm", "rarity": 0}}
		if class_id == "mage":
			items["weapon"] = {"slot": "wand", "rarity": 0}
		appearance.apply(items)
		var head := sockets.inventory_models.get("helm", {}).get("node") as Node3D
		_check(head != null and head.is_visible_in_tree() and model.mesh == body,
			class_id + ": mounts class headgear on the same mesh and skeleton")
	appearance.apply({"boots": {"slot": "boots"}, "gloves": {"slot": "gloves"}, "legs": {"slot": "legs"}})
	_check(sockets.inventory_models.is_empty(), "Stats-only slots leave the candidate clear of gear")

	candidate.queue_free()
	donor.queue_free()
	await process_frame
	print("SHARED HERO BODY: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _same_clip(clip: String, original: AnimationPlayer, source: Skeleton3D,
		candidate: AnimationPlayer, rig: Skeleton3D) -> bool:
	if not candidate.has_animation(clip):
		return false
	var duration := original.get_animation(clip).length
	if not is_equal_approx(duration, candidate.get_animation(clip).length):
		return false
	for sample in 11:
		var position := duration * sample / 10.0
		_sample(original, source, clip, position)
		_sample(candidate, rig, clip, position)
		for joint in source.get_bone_count():
			var index := rig.find_bone(source.get_bone_name(joint))
			if index < 0:
				return false
			var a := source.global_transform * source.get_bone_global_pose(joint)
			var b := rig.global_transform * rig.get_bone_global_pose(index)
			if not a.is_equal_approx(b):
				return false
	return true

func _sample(player: AnimationPlayer, rig: Skeleton3D, clip: String, at: float) -> void:
	player.stop()
	rig.reset_bone_poses()
	player.play(clip, 0)
	player.advance(0)
	player.seek(at, true)
	rig.force_update_all_bone_transforms()
