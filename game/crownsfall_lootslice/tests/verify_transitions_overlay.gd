extends SceneTree
## Owner 11-28: area transitions (misty threshold portal + destination plate on hover / when near, PoE style) and the
## Tab overlay map (explored walkable outline, exits, waypoint, quests, hero) on a painted Act I zone.
## usage: godot --path . -s tests/verify_transitions_overlay.gd -- --out=<dir>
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
func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var lab: Node3D = (load("res://scenes/pilot_knight_combat_lab.tscn") as PackedScene).instantiate()
	root.add_child(lab)
	for i in 10: await physics_frame
	var a = lab.player
	var z: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/zones/kingsroad_fields.json"))
	var ex: Dictionary = z["exits"][0]
	for e2 in z["exits"]:
		if e2["to"] == "crownsfall": ex = e2          # the west (side) exit: checks the glow at a side edge
	lab.travel_to("kingsroad_fields", ex["arrive"])
	while lab.painted_zone != "kingsroad_fields" or lab.zone_traveling: await process_frame
	await create_timer(2.5).timeout                      # tiles stream in
	check(lab.zone_walkable(a.global_position), "Arrives on Kingsroad Fields' walkable ground beside the %s exit" % ex["name"])
	var portals := get_nodes_in_group("zone_portal")
	check(portals.size() == z["exits"].size(), "Every exit has a portal (%d)" % portals.size())
	var mist := 0
	for p in portals:
		if p.find_child("Mist", true, false) != null: mist += 1
	check(mist == portals.size(), "Every painted exit has its mist bank")
	var plates_hidden := true
	for l in get_nodes_in_group("zone_exit_label"):
		if l.visible: plates_hidden = false
	check(plates_hidden, "3D labels hidden: the HUD draws the destination plate on hover / when near")
	var ov = lab.hud.overlay_map
	check(ov != null and not ov.shown, "Overlay map exists, closed by default")
	await _shot("transition_near_exit")
	# explore the zone (walk-equivalent reveal) so the overlay has an outline to show
	var wm = lab.hud.world_map
	for poly in z["map_outline"]:
		for p in poly: wm.reveal("kingsroad_fields", Vector2(float(p[0]), float(p[1])), 900.0)
	ov.toggle()
	await process_frame
	ov._ensure_outline()
	check(ov.shown and ov.outline.size() >= 1, "Tab opens the overlay; outline loaded (%d loops)" % ov.outline.size())
	# walk toward the centre so the overlay shows the hero mid-zone
	lab.zone_move_to(lab.zone_px_to_world(float(z["waypoints"][0]["at"][0]), float(z["waypoints"][0]["at"][1])))
	await create_timer(4.0).timeout
	await _shot("overlay_map_tab")
	ov.toggle()
	check(not ov.shown, "Tab again closes the overlay")
	print("AOTL TRANSITIONS RESULT %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
