extends SceneTree
## Weapon swap system (12-05): authored grip sockets on every armed hero, held weapon GLBs that drop into them.
##   xvfb-run godot --path . --rendering-driver opengl3 -s tests/verify_weapon_swap.gd -- [--out=/tmp/w]
var out := ""
var passed := 0
var failed := 0
var cam: Camera3D

func _ok(c: bool, what: String) -> void:
	if c: passed += 1; print("PASS ", what)
	else: failed += 1; print("FAIL ", what)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	call_deferred("_run")

func _shot(p, yaw_deg: float, tag: String, dist := 2.4) -> void:
	if out == "": return
	var f: Vector3 = p.last_face if p.last_face.length() > 0.1 else Vector3(0, 0, 1)
	var d := f.rotated(Vector3.UP, deg_to_rad(yaw_deg))
	var tgt: Vector3 = p.global_position + Vector3.UP * 0.9
	cam.global_position = tgt + d * dist + Vector3.UP * 0.3
	cam.look_at(tgt, Vector3.UP)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var c: Vector2 = cam.unproject_position(tgt)
	img = img.get_region(Rect2i(Vector2i(c) - Vector2i(300, 380), Vector2i(600, 760)))
	img.save_png("%s/swap_%s.png" % [out, tag])

func _visible_builtin(p, slot: String) -> int:
	var n := 0
	for m in p.equipment_sockets.built_in[slot]:
		if m.visible: n += 1
	return n

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var own := {"warrior": ["a1_relic_longsword", "a2_relic_knight_shield"], "cleric": ["a5_relic_mace", "a6_relic_sun_shield"],
		"rogue": ["b4_rift_dagger", "b4_rift_dagger"], "mage": ["c3_echo_staff", ""]}
	var lab = null
	for cls in ["warrior", "cleric", "rogue", "mage"]:
		if lab != null: lab.queue_free(); await process_frame
		load("res://scripts/game/game_state.gd").new_character(cls, "Aldric")
		var boot = load("res://scripts/game/game_boot.gd"); boot.class_id = cls; boot.new_game = true
		lab = (load("res://scenes/game.tscn") as PackedScene).instantiate(); root.add_child(lab)
		for i in 12: await physics_frame
		lab.travel_to("whisperwood", [0, 0]); await create_timer(1.4).timeout
		var p = lab.player
		p.global_position = lab.zone_px_to_world(5900, 1650) + Vector3.UP * 0.08; lab.zone_last_ok = p.global_position
		for m in lab.game.monsters.duplicate():
			if is_instance_valid(m) and m.global_position.distance_to(p.global_position) < 20.0:
				lab.game.monsters.erase(m); lab.targets.erase(m); m.queue_free()
		if out != "" and cam == null: cam = Camera3D.new(); cam.fov = 40.0; root.add_child(cam); cam.current = true
		elif cam != null: cam.get_parent().remove_child(cam); root.add_child(cam); cam.current = true
		await create_timer(0.6).timeout
		var es = p.equipment_sockets
		_ok(p.equipment_sockets_available and es.has_authored_grip("weapon"), "%s: authored weapon grip socket (%s)" % [cls, es.socket_bone("weapon")])
		if own[cls][1] != "":
			_ok(es.has_authored_grip("offhand"), "%s: authored off-hand socket (%s)" % [cls, es.socket_bone("offhand")])
		_ok(_visible_builtin(p, "weapon") > 0, "%s: fitted weapon visible before a swap" % cls)
		# the held copy of his own weapon lands where the fitted one is
		var before: Dictionary = p.blade_segment()
		_ok(p.equip_held("weapon", "res://models/weapons/held/%s_held.glb" % own[cls][0]), "%s: equip held %s" % [cls, own[cls][0]])
		await process_frame
		_ok(_visible_builtin(p, "weapon") == 0, "%s: fitted weapon hidden while a held one is equipped" % cls)
		var item: Node3D = es.get_equipped("weapon")
		_ok(item != null and item.is_visible_in_tree(), "%s: held weapon in the hand" % cls)
		var after: Dictionary = p.blade_segment()
		if cls == "warrior":           # the only hero with an exact fitted blade (crossguard / tip meshes)
			var d := maxf(before["hilt"].distance_to(after["hilt"]), before["tip"].distance_to(after["tip"]))
			_ok(d < 0.05, "%s: held copy matches the fitted sword (hilt/tip within %.3f m)" % [cls, d])
		else:
			_ok(not after.is_empty(), "%s: held weapon gives a hit segment" % cls)
		# the item follows the hand through animation
		var sk := p.body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var hb := sk.find_bone(es.socket_bone("weapon"))
		var rel0: Transform3D = (sk.global_transform * sk.get_bone_global_pose(hb)).affine_inverse() * item.global_transform
		p.attack_t = 0.0; p.attack_cd = 0.0
		if cls == "mage": p._mage_or("Bolt", "Slash", 0.72)
		else: p._attack("Slash", 0.72)
		await create_timer(0.3).timeout
		var rel1: Transform3D = (sk.global_transform * sk.get_bone_global_pose(hb)).affine_inverse() * item.global_transform
		var dang := rad_to_deg(rel0.basis.get_rotation_quaternion().angle_to(rel1.basis.get_rotation_quaternion()))
		_ok(rel0.origin.distance_to(rel1.origin) < 0.005 and dang < 0.5, "%s: held weapon rigid in the hand during an attack (%.4f m, %.2f°)" % [cls, rel0.origin.distance_to(rel1.origin), dang])
		await create_timer(1.6).timeout
		await _shot(p, 0.0, cls + "_own_front"); await _shot(p, -70.0, cls + "_own_side")
		# swap to something else
		var other := "a5_relic_mace" if cls == "warrior" else "a1_relic_longsword"
		p.equip_held("weapon", "res://models/weapons/held/%s_held.glb" % other); await process_frame
		_ok(es.get_equipped("weapon") != null and String(es.get_equipped("weapon").scene_file_path).contains(other), "%s: swapped to %s" % [cls, other])
		if cls == "warrior":
			_ok(p.equip_held("offhand", "res://models/weapons/held/a6_relic_sun_shield_held.glb"), "warrior: swapped shield to the sun shield")
			await process_frame
			_ok(_visible_builtin(p, "offhand") == 0, "warrior: fitted shield hidden")
		if cls == "rogue":
			_ok(p.equip_held("offhand", "res://models/weapons/held/a5_relic_mace_held.glb"), "rogue: mace in the off hand")
		await _shot(p, 0.0, cls + "_swapped_front"); await _shot(p, -70.0, cls + "_swapped_side")
		p.equip_held("weapon", ""); p.equip_held("offhand", ""); await process_frame
		_ok(_visible_builtin(p, "weapon") > 0 and es.get_equipped("weapon") == null, "%s: unequip restores the fitted weapon" % cls)
		print("held weapons for weapon slot: ", p.held_weapons("weapon").size(), ", off-hand: ", p.held_weapons("offhand").size())
	print("weapon swap: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
