extends SceneTree
## Joint range-of-motion test (owner 12-05: "a full rotation test ... all limbs, all segments, all actuations and
## joints ... usable on other characters or NPCs"). scripts/three_d/rig_rom.gd turns every bone of a rig through
## each local axis to its limit both ways and checks actuation, pivot, segment rigidity, skin follow, stray weights,
## bounded deformation and restore (see that file). Here:
##   1. the playable hero in game (warrior): every joint passes; the live sweep (F12 in game) poses the joints with
##      the clips and skeleton modifiers paused, turns the hero 360, and restores everything after
##   2. every rigged character model we ship: the 4 class heroes, the 8 rare / legendary outfits, the 15 Act I cast
## --out=<dir> also writes rom_<model>.png (each joint at both ends of each axis), rom_turn_<model>.png (8 angles)
## for the knight and one boss, and rom_frames/ (the live sweep, for a video).
const RIG_ROM := preload("res://scripts/three_d/rig_rom.gd")
const MODELS := [
	"res://models/higgsfield_pilot/knight_pilot_armed.glb", "res://models/higgsfield_mage/mage_pilot_armed.glb",
	"res://models/higgsfield_rogue/rogue_armed.glb", "res://models/higgsfield_cleric/cleric_armed.glb",
]
var out := ""
var fails := 0
var passes := 0
func check(ok: bool, why: String) -> void:
	if ok: passes += 1; print("PASS ", why)
	else: fails += 1; print("FAIL ", why)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	call_deferred("_run")
func _wait(s: float) -> void:
	await create_timer(s).timeout

func _all_models() -> Array:
	var list := MODELS.duplicate()
	for d in ["res://models/outfits/", "res://models/cast/"]:
		var names := []
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".glb"): names.append(d + f)
		names.sort()
		list.append_array(names)
	return list

func _report(tag: String, rep: Dictionary) -> void:
	var n := 0; var helpers := 0
	for j in rep["joints"]:
		n += 1
		if j["helper"]: helpers += 1
	check(rep["ok"], "%s: binds agree at rest (%.4f m), %d joints x 3 axes x 2 directions all actuate, stay rigid and move only their skin (%d helper joints, %d skin samples, %.2f m)%s" % [
		tag, rep.get("bind_m", -1.0), n, helpers, rep["sampled"], rep["height_m"], "" if rep["ok"] else "\n    " + "\n    ".join(rep["fails"].slice(0, 12))])

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	# 1. the playable hero, in game
	load("res://scripts/game/game_state.gd").new_character("warrior")
	var boot = load("res://scripts/game/game_boot.gd")
	boot.class_id = "warrior"; boot.new_game = true
	var lab = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(lab)
	for i in 12: await physics_frame
	lab.travel_to("crownsfall", [0, 0])
	await _wait(1.5)
	var p = lab.player
	var rep: Dictionary = RIG_ROM.analyse(p.body)
	print(RIG_ROM.summary(rep))
	check(rep["joints"].size() >= 24, "the playable hero's rig has %d joints, all tested" % rep["joints"].size())
	_report("playable hero (warrior, in game)", rep)
	var sk: Skeleton3D = RIG_ROM._find_skeleton(p.body)
	var anim: AnimationPlayer = p.body.find_child("AnimationPlayer", true, false)
	var mods_before := RIG_ROM._modifiers(sk).size()
	check(anim != null and anim.active, "the hero's clips are running again after the analysis")
	# live sweep (what F12 does)
	lab.toggle_rom_test()
	var drv = lab.rom_driver
	var face0: float = drv.pivot_rot if drv != null else 0.0
	check(drv != null and drv.running, "F12 starts the live joint sweep on the hero")
	await _wait(0.35)
	var b: int = drv.steps[drv.i][0]
	var q := sk.get_bone_pose_rotation(b)
	var rest := sk.get_bone_rest(b).basis.get_rotation_quaternion()
	check(not anim.active and q.angle_to(rest) > 0.2, "the live sweep turns %s with the clips paused (%.0f deg)" % [sk.get_bone_name(b), rad_to_deg(q.angle_to(rest))])
	check(RIG_ROM._modifiers(sk).size() == 0, "skeleton modifiers (foot IK, arm carry, flinch) are paused during the sweep")
	drv.i = drv.steps.size(); drv.t = 0.0          # skip to the 360 turn
	await _wait(1.0)
	var pivot: Node3D = sk.get_parent()
	check(absf(pivot.rotation.y - drv.pivot_rot) > 0.5, "the sweep ends with a full turn of the hero")
	lab.toggle_rom_test()
	await process_frame
	check(not is_instance_valid(drv) or not drv.running, "F12 again stops the sweep")
	check(anim.active and RIG_ROM._modifiers(sk).size() == mods_before and absf(pivot.rotation.y - face0) < 1e-3, "clips, modifiers and facing are restored after the sweep")
	lab.queue_free()
	await process_frame

	# 2. every rigged model
	for path in _all_models():
		var inst: Node3D = (load(path) as PackedScene).instantiate()
		root.add_child(inst)
		var r: Dictionary = RIG_ROM.analyse(inst, {"stride": 9})
		_report(path.get_file().get_basename(), r)
		inst.queue_free()
		await process_frame

	# 3. the test catches a broken rig: the left elbow's skin bound to the right elbow
	var bad: Node3D = (load(MODELS[0]) as PackedScene).instantiate()
	root.add_child(bad)
	var bsk := RIG_ROM._find_skeleton(bad)
	for mi in RIG_ROM.skinned_meshes(bad, bsk):
		var skn: Skin = (mi as MeshInstance3D).skin.duplicate()
		for bi in skn.get_bind_count():
			if skn.get_bind_name(bi) == &"LeftForeArm": skn.set_bind_name(bi, &"RightForeArm")
			elif skn.get_bind_name(bi) == &"RightForeArm": skn.set_bind_name(bi, &"LeftForeArm")
		(mi as MeshInstance3D).skin = skn
	var brep: Dictionary = RIG_ROM.analyse(bad, {"stride": 9})
	check(not brep["ok"], "a rig with the elbows' skin swapped fails the test (%s)" % (brep["fails"][0] if not brep["fails"].is_empty() else "no fault found"))
	bad.queue_free()

	if out != "":
		await _sheets("res://models/higgsfield_pilot/knight_pilot_armed.glb", "knight", true)
		await _sheets("res://models/cast/thornwarden.glb", "thornwarden", false)
	print("verify_rig_rom: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)

# ---------------- pictures ----------------
var vp: SubViewport
var cam: Camera3D
var cap: Label

func _stage(path: String) -> Node3D:
	vp = SubViewport.new()
	vp.size = Vector2i(300, 400)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.16, 0.15, 0.14)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.55, 0.6)
	vp.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-40, 30, 0); vp.add_child(sun)
	var floor := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(6, 6); floor.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.27, 0.25, 0.22); floor.material_override = fm
	vp.add_child(floor)
	var inst: Node3D = (load(path) as PackedScene).instantiate()
	vp.add_child(inst)
	var anim := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null: anim.stop(); anim.active = false
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.6
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(1.6, 1.5, 3.6), Vector3(0, 0.95, 0))
	cap = Label.new(); cap.position = Vector2(6, 4)
	cap.add_theme_font_size_override("font_size", 15)
	cap.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	vp.add_child(cap)
	return inst

func _grab() -> Image:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return vp.get_texture().get_image()

func _sheets(path: String, tag: String, frames: bool) -> void:
	var inst := _stage(path)
	var sk := RIG_ROM._find_skeleton(inst)
	var cw := 150; var ch := 200
	var bones := RIG_ROM.joints(sk)
	var sheet := Image.create(cw * 6, ch * bones.size(), false, Image.FORMAT_RGBA8)
	var row := 0
	for b in bones:
		var bn := sk.get_bone_name(b)
		var lim := RIG_ROM.limit_for(bn)
		var rq := sk.get_bone_rest(b).basis.get_rotation_quaternion()
		for col in 6:
			sk.reset_bone_poses()
			var ai := col / 2; var dir := 1.0 if col % 2 == 0 else -1.0
			sk.set_bone_pose_rotation(b, rq * Quaternion(RIG_ROM.AXES[ai], deg_to_rad(lim) * dir))
			cap.text = "%s\n%s %s%d" % [RIG_ROM.label(bn), RIG_ROM.AXIS_NAMES[ai], "+" if dir > 0 else "-", int(lim)]
			var img := await _grab()
			img.resize(cw, ch, Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(img, Rect2i(0, 0, cw, ch), Vector2i(col * cw, row * ch))
		row += 1
	sk.reset_bone_poses()
	sheet.save_png("%s/rom_%s.png" % [out, tag])
	# turntable: 8 angles at rest
	var turn := Image.create(cw * 8, ch, false, Image.FORMAT_RGBA8)
	for k in 8:
		inst.rotation.y = k * TAU / 8.0
		cap.text = "%d deg" % (k * 45)
		var img := await _grab()
		img.resize(cw, ch, Image.INTERPOLATE_LANCZOS)
		turn.blit_rect(img, Rect2i(0, 0, cw, ch), Vector2i(k * cw, 0))
	inst.rotation.y = 0.0
	turn.save_png("%s/rom_turn_%s.png" % [out, tag])
	if frames:
		# the live sweep, 30 fps, 0.6 s per joint axis, for ffmpeg
		DirAccess.make_dir_recursive_absolute(out + "/rom_frames")
		var drv = RIG_ROM.Driver.new()
		drv.start(inst, 0.6, [], false)
		drv.step.connect(func(t: String) -> void: cap.text = t)
		drv._announce()
		var f := 0
		while drv.advance(1.0 / 30.0):
			var img := await _grab()
			img.save_jpg("%s/rom_frames/f%05d.jpg" % [out, f], 0.88)
			f += 1
		print("rom frames: ", f)
	vp.queue_free()
	await process_frame
