extends SceneTree
## Test the actual Mage controller with the shared-body candidate in the rig lab.
## Arguments after -- are the candidate GLB, outfit directory, and optional capture directory.

const LAB := preload("res://scripts/three_d/rig_lab.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
const APPEARANCE := preload("res://scripts/game/gear_visuals.gd")
const STAFF_MESH := preload("res://models/higgsfield_mage/mage_staff.glb")
const SPELLS := ["Bolt", "Lance", "Nova", "Judgment"]

var checks := 0
var failures := 0
var output := ""

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + message)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		push_error("Pass the shared Mage GLB and the directory containing the two Mage atlas PNGs.")
		quit(1)
		return
	output = args[2] if args.size() > 2 else ""
	if not output.is_empty() and (DisplayServer.get_name() == "headless" or DirAccess.make_dir_recursive_absolute(output) != OK):
		quit(1)
		return

	var document := GLTFDocument.new()
	var data := GLTFState.new()
	if document.append_from_file(args[0], data) != OK:
		quit(1)
		return
	var model := document.generate_scene(data)
	var pack := PackedScene.new()
	var packed := pack.pack(model) == OK
	model.free()
	_check(packed, "Candidate opens as a Godot PackedScene")
	if not packed:
		quit(1)
		return

	var outfit := ItemVisual.new()
	outfit.slot = "armor"
	outfit.albedo = _texture(args[1].path_join("AOTL_Shared_Mage_Albedo.png"))
	outfit.metallic_roughness = _texture(args[1].path_join("AOTL_Shared_Mage_Metallic_Roughness.png"))
	_check(outfit.albedo != null and outfit.metallic_roughness != null, "Mage outfit and material map loaded")
	if outfit.albedo == null or outfit.metallic_roughness == null:
		quit(1)
		return
	var staff_visual := ItemVisual.new()
	staff_visual.slot = "weapon"
	staff_visual.id = "shared_mage_staff"
	staff_visual.model = STAFF_MESH
	var profile: ClassData = SKILLS.class_data("mage").duplicate()
	profile.hero_model = pack
	profile.outfit = outfit
	# Keep this fixture's loadout out of the cached playable profile.
	var maps: Dictionary[String, ItemVisual] = {}
	maps.assign(profile.gear_appearances)
	maps["staff"] = staff_visual
	profile.gear_appearances = maps

	var lab = LAB.new()
	lab.use_pilot_mage_candidate = true
	lab.hero_profile_override = profile
	lab.radiant_spell_fx = true
	root.add_child(lab)
	await physics_frame
	await physics_frame
	var actor = lab.player
	var sockets = actor.equipment_sockets
	var rig: Skeleton3D = sockets.skeleton
	var grip := rig.find_bone("MAGE_Staff_Grip")
	_check(actor.is_pilot_mage() and actor.body.find_child("SharedHero", true, false) != null, "Normal pilot controller selected the shared Mage candidate")
	_check(rig.get_bone_count() == 25 and grip >= 0 and rig.get_bone_name(rig.get_bone_parent(grip)) == "RightHand", "Shared 24-joint body with one non-deforming staff socket")
	_check(actor.terrain_ik_available, "Foot IK resolves the shared Mage legs")
	var appearance := APPEARANCE.new()
	actor.add_child(appearance)
	appearance.setup(actor.body, profile, sockets)
	appearance.apply({"weapon": {"slot": "staff", "rarity": 0}})
	var staff := sockets.inventory_models.get("weapon", {}).get("node") as Node3D
	var socket: BoneAttachment3D = sockets.get_socket("weapon")
	var wrist := rig.find_bone("RightHand")
	_check(staff != null and staff.is_visible_in_tree() and socket.bone_name == &"MAGE_Staff_Grip", "The equipped staff follows the new grip socket")
	if staff == null or grip < 0:
		quit(1)
		return
	await process_frame
	_check(staff.global_basis.get_scale().is_equal_approx(Vector3.ONE), "Staff retains its authored metre scale")

	if not output.is_empty():
		_frame_actor(lab, actor)
		await _capture("staff_idle")

	var target = lab.targets[0]
	for spell in SPELLS:
		while actor.attack_t > 0.0 or actor.attack_cd > 0.0:
			await physics_frame
		actor.mana = 100.0
		target.global_position = actor.global_position + actor.last_face * 2.0
		target.hp = 100.0
		target.inactive_t = 0.0
		var spec: Dictionary = actor.MAGE_SPELLS[spell]
		var started := Engine.get_physics_frames()
		var release := {"frame": -1, "count": 0, "phase": -1.0}
		var note_impact := func(_at: Vector3, _kind: String, _direction: Vector3) -> void:
			release.frame = Engine.get_physics_frames()
			release.phase = actor.animation.current_animation_position / actor.animation.current_animation_length
			release.count += 1
		actor.impact.connect(note_impact)
		var launched: bool = actor.cast_spell(spell)
		_check(launched and actor.animation.current_animation == "Mage_" + spell, spell + ": normal controller starts the distinct retargeted clip")
		_check(is_equal_approx(actor.mana, 100.0 - float(spec.cost)), spell + ": charges the established mana cost")
		var up := 1.0
		var grip_error := 0.0
		var captured_release := false
		var frame := 0
		var next_sample := 0.0
		var palm_distance := rig.get_bone_rest(grip).origin.length() * 0.01
		while actor.attack_t > 0.0:
			await physics_frame
			up = minf(up, staff.global_basis.y.normalized().dot(Vector3.UP))
			var wrist_global := rig.to_global(rig.get_bone_global_pose(wrist).origin)
			grip_error = maxf(grip_error, absf(wrist_global.distance_to(staff.global_position) - palm_distance))
			if not output.is_empty() and release.count > 0 and not captured_release:
				captured_release = true
				await _capture(spell)
			if not output.is_empty() and frame < 9 and float(spec.time) - actor.attack_t >= next_sample:
				await _capture("%s_%02d" % [spell, frame])
				frame += 1
				next_sample += float(spec.time) / 9.0
		actor.impact.disconnect(note_impact)
		var emitted := float(int(release.frame) - started) / Engine.physics_ticks_per_second
		var expected := float(spec.time) * float(spec.phase)
		var phase_error := absf(float(release.phase) - float(spec.phase))
		_check(release.count == 1 and absf(emitted - expected) < 0.065 and phase_error < 0.035,
			"%s: one impact at %.3f s (expected %.3f s), phase %.3f" % [spell, emitted, expected, release.phase])
		_check(target.hp < 100.0, spell + ": the training target receives the existing combat hit")
		_check(up > 0.69, "%s: staff shaft stays head-up throughout the cast (%.3f)" % [spell, up])
		_check(grip_error < 0.035, "%s: staff remains within %.3f m of its grip distance (maximum error %.4f m)" % [spell, .035, grip_error])
		if float(spec.cd) > 0:
			while actor.attack_cd > 0.0:
				await physics_frame
			_check(not actor.cast_spell(spell), spell + ": cooldown denies an immediate recast")

	lab.queue_free()
	await process_frame
	print("SHARED MAGE CASTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _frame_actor(lab: Node3D, actor: Node3D) -> void:
	root.size = Vector2i(560, 560)
	lab.set_process(false)
	for node in lab.get_children():
		if node is CanvasLayer or node is MeshInstance3D:
			node.hide()
		elif node is WorldEnvironment:
			node.environment.background_color = Color("#38353d")
			node.environment.ambient_light_energy = 0.52
		elif node is DirectionalLight3D:
			node.rotation_degrees = Vector3(-43, 31, 12)
	for dummy in lab.get("targets"):
		dummy.hide()
	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(26, 26)
	floor.mesh = plane
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color("#47424c")
	surface.roughness = 0.94
	floor.material_override = surface
	floor.position.y = -0.02
	lab.add_child(floor)
	var camera: Camera3D = lab.get("camera")
	var focus := actor.global_position + Vector3(0, .95, 0)
	var forward: Vector3 = actor.get("last_face")
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.0
	camera.look_at_from_position(focus + forward * 2.9 + forward.cross(Vector3.UP) * 2.25 + Vector3.UP * 1.1, focus)

func _texture(path: String) -> ImageTexture:
	var image := Image.load_from_file(path)
	if image == null:
		return null
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_jpg(output.path_join(label + ".jpg"), .88) != OK:
		failures += 1
