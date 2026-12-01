extends SceneTree
## Tests the same body with the existing Rogue and Cleric weapon move contracts.
## Pass the folder with both shared melee GLBs after --.

const LAB := preload("res://scripts/three_d/rig_lab.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + note)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	for class_id in ["rogue", "cleric"]:
		await _review(class_id, args[0])
	print("SHARED MELEE MOVES: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _review(class_id: String, folder: String) -> void:
	var gltf := GLTFDocument.new()
	var data := GLTFState.new()
	var file := folder.path_join("shared_%s_moves_v1.glb" % class_id)
	var loaded := gltf.append_from_file(file, data) == OK
	_check(loaded, class_id + ": candidate imports")
	if not loaded:
		return
	var scene := gltf.generate_scene(data)
	var pack := PackedScene.new()
	var packed := pack.pack(scene) == OK
	scene.free()
	_check(packed, class_id + ": candidate packs as a class scene")
	if not packed:
		return
	var profile: ClassData = SKILLS.class_data(class_id).duplicate()
	profile.hero_model = pack
	var lab = LAB.new()
	lab.hero_profile_override = profile
	lab.use_pilot_knight_candidate = true
	root.add_child(lab)
	await physics_frame
	await physics_frame
	var actor = lab.player
	var rig: Skeleton3D = actor.equipment_sockets.skeleton
	_check(actor.body.find_child("SharedHero", true, false) != null and rig.get_bone_count() == 24,
		class_id + ": actual controller loads the 24-joint shared body")
	_check(actor.terrain_ik_available and actor.weapon_moves.size() == 2, class_id + ": shared IK and current class move data resolve")
	var target = lab.targets[0]
	for move in ["Slash", "Cleave"]:
		while actor.attack_t > 0.0 or actor.attack_cd > 0.0:
			await physics_frame
		target.hp = 100.0
		target.inactive_t = 0.0
		target.global_position = actor.global_position + actor.last_face * 1.25
		var events := {"phase": -1.0, "count": 0}
		var on_impact := func(_p: Vector3, _kind: String, _d: Vector3) -> void:
			events.phase = actor.animation.current_animation_position / actor.animation.current_animation_length
			events.count += 1
		actor.impact.connect(on_impact)
		actor._attack(move, .7)
		var label := "%s %s" % [class_id, move]
		_check(actor.animation.current_animation == "Move_" + move, label + ": starts the class-specific trim")
		var give_up := Engine.get_physics_frames() + 180
		while actor.attack_t > 0.0 and Engine.get_physics_frames() < give_up:
			await physics_frame
		actor.impact.disconnect(on_impact)
		var spec: Dictionary = profile.weapon_moves[move]
		_check(events.count == 1 and absf(float(events.phase) - float(spec.phase)) < .06, label + ": single impact on the existing contact phase")
		_check(target.hp < 100.0, label + ": hits the target through the regular lab damage path")
	lab.queue_free()
	await create_timer(.2).timeout
