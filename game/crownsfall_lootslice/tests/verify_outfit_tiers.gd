extends SceneTree
## Step 3 outfit tiers (owner 12-05, "Approve all 344"): rare body armour puts on the class's T2 Veteran outfit,
## legendary the T3 Relic, common / magic keep the base body. The swap only replaces the body mesh: the skeleton,
## clips and weapons stay, and the new body follows the clips. --out=<dir> also writes outfit_<class>_t<n>.png.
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

var lab
var g
func _start(cls: String) -> void:
	if lab != null: lab.queue_free(); await process_frame
	load("res://scripts/game/game_state.gd").new_character(cls)
	var boot = load("res://scripts/game/game_boot.gd")
	boot.class_id = cls; boot.new_game = true
	lab = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(lab)
	for i in 12: await physics_frame
	g = lab.game
	lab.travel_to("whisperwood", [0, 0])
	await _wait(1.6)

func _body(p) -> MeshInstance3D:
	for mi in p.body.find_children("char*", "MeshInstance3D", true, false): return mi
	return null

## Height of the skinned body as drawn (bone-deformed vertices), so a broken skin binding shows up.
func _drawn_height(mi: MeshInstance3D) -> float:
	var sk := mi.get_node(mi.skeleton) as Skeleton3D
	var arr := mi.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var w: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / v.size()
	var lo := INF; var hi := -INF
	var skin := mi.skin
	for i in range(0, v.size(), 37):
		var acc := Vector3.ZERO
		for k in per:
			var wt := w[i * per + k]
			if wt <= 0.0: continue
			var b := bones[i * per + k]
			var bone := sk.find_bone(skin.get_bind_name(b)) if skin.get_bind_name(b) != &"" else skin.get_bind_bone(b)
			acc += wt * (sk.get_bone_global_pose(bone) * skin.get_bind_pose(b) * v[i])
		var y := (sk.global_transform * acc).y
		lo = minf(lo, y); hi = maxf(hi, y)
	return hi - lo

func _save(p, path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var c: Vector2 = lab.camera.unproject_position(p.global_position + Vector3(0, 0.9, 0))
	c *= float(img.get_width()) / float(lab.camera.get_viewport().get_visible_rect().size.x)
	var w := int(img.get_width() * 0.08); var h := int(w * 1.3)
	var r := Rect2i(int(c.x) - w / 2, int(c.y) - h / 2, w, h)
	r.position = r.position.clamp(Vector2i.ZERO, Vector2i(img.get_width() - w, img.get_height() - h))
	img.get_region(r).save_png(path)

const CLASSES := {"warrior": "knight", "mage": "mage", "rogue": "rogue", "cleric": "cleric"}

func _run() -> void:
	root.size = Vector2i(2560, 1440)
	for cls in CLASSES:
		await _start(cls)
		var p = lab.player
		var gv = g.gear_visuals
		var mi := _body(p)
		check(mi != null, "%s has a body mesh" % cls)
		var sk_path: NodePath = mi.skeleton
		var base_mesh: Mesh = mi.mesh
		var binds: int = mi.skin.get_bind_count()
		var clips: int = p.animation.get_animation_list().size()
		var weapons: int = p.body.find_children("WEAPON_*", "MeshInstance3D", true, false).size() + p.body.find_children("MAGE_*", "MeshInstance3D", true, false).size()
		var h1 := _drawn_height(mi)
		var arm: Dictionary = g.state.gear.get("armor", {}) if g.state.gear.get("armor") != null else {"slot": "armor", "name": "Test Mail"}
		for rar in [0, 2, 3, 1]:
			var item := arm.duplicate(); item["rarity"] = rar
			g.state.gear["armor"] = item
			g.apply_stats()
			await physics_frame
			var tier := 2 if rar == 2 else (3 if rar == 3 else 1)
			var want := "" if tier == 1 else "%s_t%d" % [CLASSES[cls], tier]
			check(gv.applied.get("outfit", "") == want, "%s armour rarity %d wears %s (wearing '%s')" % [cls, rar, want if want != "" else "the base body", gv.applied.get("outfit", "")])
			mi = _body(p)
			check((mi.mesh == base_mesh) == (tier == 1), "%s rarity %d body mesh %s" % [cls, rar, "is the base" if tier == 1 else "is swapped"])
			check(mi.skeleton == sk_path and mi.skin != null and mi.skin.get_bind_count() == binds, "%s T%d stays on the hero's skeleton (%d bones bound)" % [cls, tier, mi.skin.get_bind_count()])
			check(p.animation.get_animation_list().size() == clips, "%s T%d keeps all %d clips" % [cls, tier, clips])
			var wn: int = p.body.find_children("WEAPON_*", "MeshInstance3D", true, false).size() + p.body.find_children("MAGE_*", "MeshInstance3D", true, false).size()
			check(wn == weapons, "%s T%d keeps its weapons (%d)" % [cls, tier, wn])
			for k in 30: await physics_frame        # let Idle play on the new body
			var h := _drawn_height(mi)
			check(h > 1.4 and h < 2.1 and absf(h - h1) < 0.35, "%s T%d body is drawn on the skeleton (%.2f m vs base %.2f m)" % [cls, tier, h, h1])
			var toon := mi.get_surface_override_material(0)
			var shaded: bool = toon is ShaderMaterial or mi.material_override is ShaderMaterial
			check(shaded, "%s T%d body is toon shaded" % [cls, tier])
			if tier > 1:
				var mo = mi.material_override
				check(mo == null or not (mo is ShaderMaterial and (mo as ShaderMaterial).get_shader_parameter("cloth") != null), "%s T%d keeps its own paint (no cloth / metal recolour)" % [cls, tier])
			if out != "" and rar != 1:
				p.last_face = Vector3(0.35, 0, 1).normalized()
				for k in 20: await physics_frame
				await _save(p, "%s/outfit_%s_t%d.png" % [out, CLASSES[cls], tier])
	print("verify_outfit_tiers: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
