extends SceneTree
## Waypoints + portals: town waypoint open from the start; Whisperwood's shrine waypoint unlocks on arrival; the
## waypoint window teleports to town and back; unlocks persist; zone exits carry a blue/gold portal aura.
var checks := 0
var failures := 0
var out := ""
func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok: failures += 1
	print(("PASS " if ok else "FAIL ") + why)
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	call_deferred("_run")
func _shot(name: String) -> void:
	if out == "": return
	await process_frame; await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [out, name])
func _wait(cond: Callable, secs: float) -> float:
	var t := 0.0
	while not cond.call() and t < secs:
		await physics_frame; t += 1.0 / 60.0
	return t
func _click_waypoint(lab) -> void:
	var w: Dictionary = lab.zone_waypoints[0]
	lab.handle_click(lab.camera.unproject_position(w["pos"]))
var shrine_rot := 0.0
func _run() -> void:
	for f in ["user://aotl_save.cfg", "user://aotl_save.cfg.bak", "user://aotl_waypoints.cfg"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	root.size = Vector2i(1920, 1080)
	var lab: Node3D = (load("res://scenes/pilot_knight_combat_lab.tscn") as PackedScene).instantiate()
	root.add_child(lab)
	for i in 10: await physics_frame
	var a = lab.player
	var net = lab.waypoint_net
	check(net.is_unlocked("crownsfall_town") and not net.is_unlocked("whisperwood_shrine"), "Town waypoint open from the start; Whisperwood locked")
	var portals := get_nodes_in_group("zone_portal").filter(func(p): return not p.has_meta("passage"))
	check(portals.size() == 2 and portals.all(func(p): return p.find_children("*", "CPUParticles3D", true, false).size() == 2 and p.find_child("Mist", true, false) != null and p.find_children("*", "OmniLight3D", true, false).size() == 1), "Both plaza exits have a glowing portal aura (curtain, sparks, mist, light)")
	await create_timer(0.4).timeout
	_click_waypoint(lab)
	await _wait(func(): return lab.waypoint_panel != null and is_instance_valid(lab.waypoint_panel), 6.0)
	check(lab.waypoint_panel != null and is_instance_valid(lab.waypoint_panel), "Clicking the town waypoint walks there and opens the waypoint window")
	if lab.waypoint_panel != null and is_instance_valid(lab.waypoint_panel):
		var wp = lab.waypoint_panel
		var more = wp.find_child("Undiscovered", true, false)
		check(not wp.buttons.has("whisperwood_shrine") and more != null and "to discover" in more.text, "Locked waypoints are not choosable; the window counts them instead (%s)" % (more.text if more != null else "none"))
		await process_frame
		var vs: Vector2 = root.get_visible_rect().size
		check(wp.panel.position.y >= 0.0 and wp.panel.get_global_rect().end.y <= vs.y, "The waypoint window fits on screen (%s)" % str(wp.panel.get_global_rect()))
		check(wp.buttons.keys().all(func(k): return int(wp.net.get_entry(k)["act"]) == 1 or wp.net.get_entry(k)["town"]), "The window lists the current act's waypoints only")
		await _shot("waypoint_town_panel")
		lab.waypoint_panel.close()
	# walk out through the portal to Whisperwood
	lab.zone_move_to(lab.zone_px_to_world(900, 560))
	await create_timer(2.5).timeout
	await _shot("portal_plaza")
	lab.zone_move_to(lab.zone_px_to_world(6250, 135))
	await _wait(func(): return lab.painted_zone == "highward_steps", 25.0)
	while lab.zone_traveling: await process_frame
	check(lab.painted_zone == "highward_steps", "Portal at the top of the grand stairs leads to Highward Steps")
	# the shrine-waypoint checks use the legacy painted Whisperwood, reached directly
	lab.travel_to("whisperwood", [720, 636])
	await _wait(func(): return lab.painted_zone == "whisperwood" and not lab.zone_traveling, 12.0)
	var wnode: Node3D = lab.zone_waypoints[0]["node"]
	check((wnode.get_node("Platform") as MeshInstance3D).material_override.albedo_texture.resource_path.ends_with("waypoint_wp3.png") and not (wnode.get_node("Beam") as MeshInstance3D).visible and not (wnode.get_node("Label") as Label3D).visible, "Undiscovered waypoint is dormant: no light, no label, no \"locked\" text")
	check(lab.zone_walkable(lab.zone_waypoints[0]["pos"]), "Shrine ruins are walkable (waypoint area open)")
	a.command_move(lab.zone_px_to_world(1480, 820))
	await create_timer(3.0).timeout
	await _shot("waypoint_dormant")
	var unlocked := [false]
	lab.waypoint_unlocked.connect(func(_id): unlocked[0] = true)
	_click_waypoint(lab)
	await _wait(func(): return lab.waypoint_panel != null and is_instance_valid(lab.waypoint_panel), 10.0)
	check(unlocked[0] and net.is_unlocked("whisperwood_shrine"), "Reaching the shrine waypoint unlocks it")
	check((wnode.get_node("Beam") as MeshInstance3D).visible, "Unlocked waypoint lights up")
	check((wnode.get_node("Platform") as MeshInstance3D).material_override.albedo_texture.resource_path.ends_with("waypoint_wp4_lit.png"), "Discovered waypoint switches to the glowing WP4 painting")
	await create_timer(0.5).timeout
	await _shot("waypoint_shrine_panel")
	# the waypoint's visual centre (its basin) must land on the centre of the ruins it sits in
	var wdef: Dictionary = lab.zone["waypoints"][0]
	var rc: Vector2 = lab.camera.unproject_position(lab.zone_px_to_world(float(wdef["centre_of"][0]), float(wdef["centre_of"][1])))
	var bc: Vector2 = lab.camera.unproject_position(wnode.global_position)
	print("ruins centre on screen %s, waypoint centre %s" % [rc, bc])
	check(rc.distance_to(bc) < 10.0, "Waypoint centre sits on the centre of the ruins (%.1f px off)" % rc.distance_to(bc))
	# measured in the render: centroid of the glowing sigil (painted art, beam hidden) vs the ruins centre
	(wnode.get_node("Beam") as Node3D).visible = false
	lab.waypoint_panel.visible = false
	for n in lab.get_children():
		if n is CanvasLayer: n.visible = false
	await process_frame; await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var sx := 0.0; var sy := 0.0; var cnt := 0
	for y in range(int(rc.y) - 120, int(rc.y) + 120):
		for x in range(int(rc.x) - 200, int(rc.x) + 200):
			var c := img.get_pixel(x, y)
			if c.b > 0.85 and c.b - c.r > 0.25: sx += x; sy += y; cnt += 1
	var glow := Vector2(sx, sy) / maxf(1.0, float(cnt))
	# the glowing basin is on the raised platform: compare with the ruins centre lifted to the basin's height
	rc = lab.camera.unproject_position((wnode.get_node("Rune") as Node3D).global_position)
	print("glow centroid %s from %d px; ruins centre at basin height %s" % [glow, cnt, rc])
	if not ResourceLoader.exists(lab.WAYPOINT_SPRITE_LIT):
		print("NOTE rendered-glow check waits for the painted glowing waypoint (WP4); drawn stand-in glow is faint")
	else: check(cnt > 200 and absf(glow.x - rc.x) < 8.0 and absf(glow.y - rc.y) < 8.0, "Rendered glowing centre lands on the ruins centre (dx %.1f, dy %.1f px)" % [glow.x - rc.x, glow.y - rc.y])
	# the bottom star point faces the stream
	(wnode.get_node("Beam") as Node3D).visible = true
	lab.waypoint_panel.visible = true
	for n in lab.get_children():
		if n is CanvasLayer: n.visible = true
	check(lab.waypoint_panel != null and is_instance_valid(lab.waypoint_panel), "Waypoint window opens at the shrine")
	# teleport to town
	lab.waypoint_panel.buttons["crownsfall_town"].pressed.emit()
	await _wait(func(): return lab.painted_zone == "crownsfall" and not lab.zone_traveling, 6.0)
	await create_timer(0.8).timeout
	var tdef: Dictionary = lab.zone["waypoints"][0]
	var trc: Vector2 = lab.camera.unproject_position(lab.zone_px_to_world(float(tdef["centre_of"][0]), float(tdef["centre_of"][1])))
	var tbc: Vector2 = lab.camera.unproject_position((lab.zone_waypoints[0]["node"] as Node3D).global_position)
	check(trc.distance_to(tbc) < 10.0, "Town waypoint centre sits on the compass rose centre (%.1f px off)" % trc.distance_to(tbc))
	check(lab.painted_zone == "crownsfall" and lab.zone_world_to_px(a.global_position).distance_to(Vector2(6640, 3070)) < 120.0, "Teleported to town, standing at the town waypoint")
	# and back to the newly unlocked waypoint
	_click_waypoint(lab)
	await _wait(func(): return lab.waypoint_panel != null and is_instance_valid(lab.waypoint_panel), 6.0)
	var back: Button = lab.waypoint_panel.buttons["whisperwood_shrine"] if lab.waypoint_panel != null and is_instance_valid(lab.waypoint_panel) else null
	check(back != null and not back.disabled, "From town the unlocked shrine waypoint can be chosen")
	if back != null: back.pressed.emit()
	await _wait(func(): return lab.painted_zone == "whisperwood" and not lab.zone_traveling, 6.0)
	await create_timer(0.8).timeout
	check(lab.painted_zone == "whisperwood" and lab.zone_world_to_px(a.global_position).distance_to(Vector2(1995, 1001)) < 120.0, "Teleported back to the shrine waypoint")
	var fresh = load("res://scripts/three_d/waypoints.gd").new()
	check(fresh.is_unlocked("whisperwood_shrine"), "Unlocked waypoints persist (saved)")
	await _shot("waypoint_back_at_shrine")
	print("AOTL WAYPOINT RESULT %d checks; %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
