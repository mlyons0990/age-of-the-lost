extends SceneTree
## Tests the same body with the existing Rogue and Cleric weapon move contracts.
## Pass the folder with both shared melee GLBs after --.

const LAB := preload("res://scripts/three_d/rig_lab.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
const GEAR := preload("res://scripts/game/gear_visuals.gd")
const STATE := preload("res://scripts/game/game_state.gd")
const REVIEW := preload("res://scripts/game/shared_melee_review.gd")
const READY := preload("res://scripts/three_d/shared_melee_ready.gd")
var checks := 0
var failures := 0
var shots := ""
var outfit_directory := ""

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
	for arg in args.slice(1):
		if arg.begins_with("--outfits="):
			outfit_directory = arg.trim_prefix("--outfits=")
		elif DisplayServer.get_name() != "headless":
			shots = arg
	if not shots.is_empty():
		root.size = Vector2i(1280, 720)
		if DirAccess.make_dir_recursive_absolute(shots) != OK:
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
	var base: ClassData = SKILLS.class_data(class_id)
	var profile := REVIEW.profile_with_gear(base, pack, outfit_directory)
	_check(profile != null, class_id + ": review profile builds both hand props from the armed donor")
	if profile == null:
		return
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
	var state := STATE.new_character(class_id)
	var appearance := GEAR.new()
	actor.add_child(appearance)
	appearance.setup(actor.body, profile, actor.equipment_sockets)
	appearance.apply(state.gear)
	if not outfit_directory.is_empty():
		_verify_outfit(actor, appearance, state, base, profile)
	var models: Dictionary = actor.equipment_sockets.inventory_models
	var grips: Node = actor.equipment_sockets.hand_grips
	var rogue := class_id == "rogue"
	_check(state.gear.has("offhand") != rogue and models.has("weapon") and models.has("offhand"),
		class_id + ": both visuals mount using existing starter inventory")
	_check(grips.weapon_held and grips.offhand_held and grips.hand_mesh.mesh != grips.closed_hand,
		class_id + ": both gloves use the carry geometry")
	if not models.has("weapon") or not models.has("offhand"):
		lab.queue_free()
		await process_frame
		return
	var weapon_uid := String(state.gear["weapon"]["uid"])
	var offhand_uid := "" if rogue else String(state.gear["offhand"]["uid"])
	var removed: String = state.unequip("weapon")
	appearance.apply(state.gear)
	_check(removed.is_empty() and not models.has("weapon") and models.has("offhand") != rogue,
		class_id + ": unequipping the main hand removes the correct props")
	_check(not grips.weapon_held and grips.offhand_held != rogue, class_id + ": removed gear opens its glove")
	_check(state.equip(weapon_uid).is_empty(), class_id + ": re-equips the original weapon")
	appearance.apply(state.gear)
	if not rogue:
		removed = state.unequip("offhand")
		appearance.apply(state.gear)
		_check(removed.is_empty() and not models.has("offhand") and models.has("weapon"),
			class_id + ": the shield can be unequipped independently")
		_check(not grips.offhand_held and grips.hand_mesh.mesh == grips.closed_hand,
			class_id + ": removing the shield only opens the left glove")
		_check(state.equip(offhand_uid).is_empty(), class_id + ": re-equips the shield")
		appearance.apply(state.gear)
	_check(_palms(actor), class_id + ": mounts bind to both palm origins at metre scale")
	var target = lab.targets[0]
	await _verify_ready_transitions(actor, rig, class_id)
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
			events["palms"] = _palms(actor)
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
		_check(events.get("palms", false), label + ": both props track the palms at impact")
		await _wait_for_ready(actor)
		_check(_ready_alignment(rig, class_id), label + ": recovers into the class stance")
	if not shots.is_empty():
		await _capture_poses(lab, class_id)
	lab.queue_free()
	await create_timer(.2).timeout

func _verify_ready_transitions(actor: Node, rig: Skeleton3D, class_id: String) -> void:
	await _wait_for_ready(actor)
	var label := class_id + ": "
	_check(actor.animation.current_animation == "Shared_Ready" and _ready_alignment(rig, class_id),
		label + "idle has the class's two armed hand directions")
	var source: Animation = actor.animation.get_animation("Idle")
	var ready: Animation = actor.animation.get_animation("Shared_Ready")
	var kept_foot_tracks := ready.length == source.length and ready.loop_mode == source.loop_mode
	for track in source.get_track_count():
		var joint := source.track_get_path(track).get_subname(0)
		if joint not in [&"Hips", &"LeftFoot", &"RightFoot"]:
			continue
		for key in source.track_get_key_count(track):
			kept_foot_tracks = kept_foot_tracks and source.track_get_key_value(track, key) == ready.track_get_key_value(track, key)
	_check(kept_foot_tracks, label + "keeps the original loop and stationary foot tracks")
	var start: Vector3 = actor.global_position
	actor.click_to_move = true
	actor.command_move(start + actor.last_face * 2.0)
	for frame in 15:
		await physics_frame
	_check(actor.global_position.distance_to(start) > .2 and actor.arm_carry.influence > .5 and _palms(actor),
		label + "walk engages the carry pose with both props attached")
	actor.stop_moving()
	await _wait_for_ready(actor)
	_check(_ready_alignment(rig, class_id), label + "walk settles back to the class stance")
	actor.aim_point = actor.global_position + actor.last_face * 5.0
	actor.dodge_toward_aim()
	var dodged: bool = actor.animation.current_animation == "Roll_Dodge"
	var mounted := true
	while actor.dodge_t > 0.0:
		await physics_frame
		mounted = mounted and _palms(actor)
	await _wait_for_ready(actor)
	_check(dodged and mounted and _ready_alignment(rig, class_id), label + "dodge keeps both props and recovers to the class stance")
	actor.click_to_move = false
	actor.global_position = start
	actor.velocity = Vector3.ZERO

func _wait_for_ready(actor: Node) -> void:
	for frame in 18:
		await physics_frame
		if actor.animation.current_animation == "Shared_Ready" and actor.animation.current_animation_position > .20:
			return

func _ready_alignment(rig: Skeleton3D, class_id: String) -> bool:
	var directions := READY.ROGUE if class_id == "rogue" else READY.CLERIC
	for side in directions:
		var hand := rig.find_bone(side + "Hand")
		var pose := rig.get_bone_global_pose(hand)
		var prop_axis: Vector3 = directions[side][2]
		var goal: Vector3 = directions[side][3]
		if (pose.basis * prop_axis).normalized().dot(goal.normalized()) < .94:
			return false
	return true

func _verify_outfit(actor: Node, appearance: Node, state: RefCounted, base: ClassData, profile: ClassData) -> void:
	var label := String(profile.id)
	var body := actor.body.find_child("char1", true, false) as MeshInstance3D
	var material := body.get_surface_override_material(0) as BaseMaterial3D
	var outfit: ItemVisual = profile.outfit
	_check(profile.outfit != base.outfit and material != null and material.albedo_texture == outfit.albedo,
		label + ": candidate albedo applies to a private class profile")
	if material == null:
		return
	_check(material.roughness_texture == outfit.metallic_roughness
		and material.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		and material.metallic_texture == outfit.metallic_roughness
		and material.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE,
		label + ": candidate finish uses the glTF roughness and metallic channels")
	var sys := preload("res://scripts/systems.gd")
	var armor := sys.make_item(1, 0.0, "armor", label)
	armor["rarity"] = 2
	_check(state.add_item(armor) and state.equip(armor["uid"]).is_empty(), label + ": normal inventory equips the rare armor")
	appearance.apply(state.gear)
	var rarity_material := body.get_surface_override_material(0) as ShaderMaterial
	_check(rarity_material != null and rarity_material.get_shader_parameter("albedo_tex") == outfit.albedo
		and rarity_material.get_shader_parameter("metallic_roughness") == outfit.metallic_roughness,
		label + ": rare armor shading preserves the class artwork")
	_check(state.unequip("armor").is_empty(), label + ": normal inventory removes the armor")
	appearance.apply(state.gear)
	var restored := body.get_surface_override_material(0) as BaseMaterial3D
	_check(restored != null and restored.albedo_texture == outfit.albedo, label + ": removing armor restores the class outfit")

func _palms(actor: Node) -> bool:
	var sockets: Node = actor.equipment_sockets
	for slot in ["weapon", "offhand"]:
		var item := sockets.inventory_models.get(slot, {}).get("node") as Node3D
		if item == null or not item.is_visible_in_tree():
			return false
		var socket: BoneAttachment3D = sockets.get_socket(slot)
		var local: Vector3 = REVIEW.RIGHT_PALM if slot == "weapon" else REVIEW.LEFT_PALM
		if not item.global_position.is_equal_approx(socket.to_global(local)):
			return false
		if not item.global_transform.basis.get_scale().is_equal_approx(Vector3.ONE):
			return false
	return true

func _capture_poses(lab: Node, class_id: String) -> void:
	await create_timer(.75).timeout
	lab.set_process(false)
	var actor = lab.player
	actor.set_physics_process(false)
	for target in lab.targets:
		target.hide()
	for layer in lab.find_children("*", "CanvasLayer", true, false):
		layer.hide()
	if not outfit_directory.is_empty():
		_add_outfit_review_floor(lab)
	var camera: Camera3D = lab.camera
	var aim: Vector3 = actor.global_position + Vector3.UP * 1.05
	var zone: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/zones/crownsfall.json"))
	var pitch := deg_to_rad(float(zone["pitch"]))
	var direction := Vector3(0.0, sin(pitch), cos(pitch))
	var gameplay_size := 1080.0 * 1.75 * cos(pitch) / float(zone["hero_px_1080"])
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	for pose in ["Idle", "Move_Slash", "Move_Cleave"]:
		var animation: AnimationPlayer = actor.animation
		var clip: String = actor.clip_names["Idle"] if pose == "Idle" else pose
		animation.stop(true)
		animation.play(clip, 0.0)
		animation.advance(0.0)
		var phase: float = 0.0 if pose == "Idle" else actor.weapon_moves[pose.trim_prefix("Move_")]["phase"]
		animation.seek(animation.get_animation(clip).length * phase, true)
		animation.pause()
		for angle in ["game", "front", "rear"]:
			camera.size = gameplay_size if angle == "game" else 2.65
			var view := direction if angle == "game" else Vector3(0.45, 0.34, -1.0 if angle == "front" else 1.0).normalized()
			camera.look_at_from_position(aim + view * 10.0, aim)
			await process_frame
			await RenderingServer.frame_post_draw
			var filename := "%s_%s_%s.jpg" % [class_id, pose, angle]
			var frame := root.get_texture().get_image()
			var crop := Rect2i((frame.get_size() - Vector2i(510, 640)) / 2, Vector2i(510, 640))
			if angle == "game":
				crop = Rect2i((frame.get_size() - Vector2i(320, 220)) / 2, Vector2i(320, 220))
			_check(frame.get_region(crop).save_jpg(shots.path_join(filename), 0.88) == OK, "rendered " + filename)

func _add_outfit_review_floor(lab: Node) -> void:
	# Neutral stage makes the cloth colours readable in the captured review.
	# The lab collisions, camera definition and combat test stay in place.
	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(45.0, 45.0)
	floor.mesh = plane
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color("#45454c")
	finish.roughness = .95
	floor.material_override = finish
	floor.position.y = .022
	lab.add_child(floor)
