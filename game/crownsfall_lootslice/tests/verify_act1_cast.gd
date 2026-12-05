extends SceneTree
## Step 4 Act I cast (owner 12-05, "Approve all 661"): every cast model in data/cast_models.json loads with the shared
## clip set on a 24-bone Meshy rig; Crownsfall's key NPCs stand in 3D and talk; bosses, echoes and elites of a boss
## family fight as rigged 3D bodies (roar on aggro, attack on wind-up, hit, dead, then sink and free); types without a
## model keep their paintings. --out=<dir> also writes cast_lineup.png and cast_bosses.png.
const CAST := preload("res://scripts/game/cast_body.gd")
const CLIPS := ["Idle", "Walk", "Talk", "Stance", "Attack", "Hit", "Dead", "Roar"]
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

## A real monster type key painted with the given family art (the JSON-defined types).
func _type_with_art(art: String) -> String:
	var d: Dictionary = load("res://scripts/game/monster.gd").data_types()
	for k in d:
		if String(d[k].get("art", "")) == art: return String(k)
	return art

func _models() -> Array:
	var keys := {}
	var d: Dictionary = CAST.data()
	for sect in ["npcs", "monsters", "elite_families"]:
		for k in d[sect]:
			keys[String(CAST._spec(d[sect][k])["model"])] = true
	var out_keys := keys.keys(); out_keys.sort()
	return out_keys

func _save(path: String, focus: Vector3, frac: float) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var c: Vector2 = lab.camera.unproject_position(focus)
	c *= float(img.get_width()) / float(lab.camera.get_viewport().get_visible_rect().size.x)
	var w := int(img.get_width() * frac); var h := int(w * 0.5)
	var r := Rect2i(int(c.x) - w / 2, int(c.y) - h / 2, w, h)
	r.position = r.position.clamp(Vector2i.ZERO, Vector2i(img.get_width() - w, img.get_height() - h))
	img.get_region(r).save_png(path)

func _run() -> void:
	root.size = Vector2i(2560, 1440)
	# 1. every model: loads, 24-bone rig, skinned mesh, the shared clip set
	var models := _models()
	check(models.size() == 15, "15 cast models referenced (%d): %s" % [models.size(), ", ".join(models)])
	for k in models:
		var path: String = CAST.MODEL_DIR + k + ".glb"
		check(ResourceLoader.exists(path), "%s exists" % path)
		if not ResourceLoader.exists(path): continue
		var inst: Node3D = (load(path) as PackedScene).instantiate()
		var sk := inst.find_child("Skeleton3D", true, false) as Skeleton3D
		var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var mis := inst.find_children("*", "MeshInstance3D", true, false)
		check(sk != null and sk.get_bone_count() >= 24, "%s has the Meshy rig (%d bones)" % [k, sk.get_bone_count() if sk else 0])
		check(mis.size() > 0 and (mis[0] as MeshInstance3D).skin != null, "%s mesh is skinned" % k)
		var missing := []
		for c in CLIPS:
			if ap == null or not ap.has_animation(c): missing.append(c)
		check(missing.is_empty(), "%s has all %d clips%s" % [k, CLIPS.size(), "" if missing.is_empty() else " (missing %s)" % ", ".join(missing)])
		inst.free()

	# 2. Crownsfall: the key NPCs are 3D cast bodies; the talk clip plays
	load("res://scripts/game/game_state.gd").new_character("warrior")
	var boot = load("res://scripts/game/game_boot.gd")
	boot.class_id = "warrior"; boot.new_game = true
	lab = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	root.add_child(lab)
	for i in 12: await physics_frame
	g = lab.game
	lab.travel_to("crownsfall", [0, 0])
	await _wait(1.8)
	var seen := {}
	for n in g.npcs:
		seen[String(n["name"])] = n
	for nm in ["Mira Thorne", "Captain Ralden", "Quartermaster Ysolde"]:
		var n: Dictionary = seen.get(nm, {})
		var c = n.get("cast")
		check(c != null, "%s stands as a 3D cast body" % nm)
		if c != null:
			check(c.current == "Idle" and c.anim.is_playing(), "%s idles (%s)" % [nm, c.current])
			check(n.get("sprite") == null, "%s has no painted stand-in" % nm)
	var mira = seen.get("Mira Thorne", {}).get("cast")
	if mira != null:
		var mid := ""
		for n in g.npcs:
			if String(n["name"]) == "Mira Thorne": mid = String(n["id"])
		g.talk(mid)
		await _wait(0.4)
		check(mira.current == "Talk" and mira.anim.is_playing(), "Mira's talk clip plays")
		g.ui.close_panel()
		g.talking_npc = ""

	# 3. Whisperwood: a boss, an elite of a boss family, an echo, a plain painted type
	lab.travel_to("whisperwood", [0, 0])
	await _wait(1.8)
	var p = lab.player
	var at: Vector3 = p.global_position
	var boss = g._spawn_monster("whisperwood_forest_boss", 3, false, true, at + Vector3(4.5, 0, 0))
	var bandit_key := _type_with_art("bandit"); var rat_key := _type_with_art("rat")
	var elite = g._spawn_monster(bandit_key, 3, true, false, at + Vector3(-3.0, 0, 1.5))
	var echo = g._spawn_monster("silverroot_grove_echo", 3, false, false, at + Vector3(-3.0, 0, -2.0))
	var plain = g._spawn_monster(rat_key, 3, false, false, at + Vector3(0, 0, 4.0))
	var elite_plain = g._spawn_monster(rat_key, 3, true, false, at + Vector3(1.5, 0, 4.0))
	for m in [boss, elite, echo, plain, elite_plain]:
		m.state = "idle"
	await _wait(0.4)
	check(boss.body != null and String(boss.body.spec["model"]) == "thornwarden", "the Thornwarden boss is the 3D thornwarden")
	check(boss.body != null and not boss.sprite.visible, "the boss painting is hidden behind its 3D body")
	check(elite.body != null and String(elite.body.spec["model"]) == "varro", "an elite bandit wears the Varro boss model")
	check(elite.body != null and elite.body.base_glow.a > 0.0, "the elite carries an affix glow")
	check(echo.body != null and String(echo.body.spec["model"]) == "rowan" and echo.body.base_glow.a > 0.5, "the Echo of Hennick is a spectral 3D Rowan")
	check(plain.body == null and plain.sprite.visible, "a plain rat keeps its painting")
	check(elite_plain.body == null, "an elite rat (no boss model for its family) keeps its painting")
	if boss.body != null:
		var h: float = boss.body.model.scale.y * CAST.RIG_HEIGHT_M
		check(absf(h - minf(boss.height_m, boss.BODY_MAX_M)) < 0.05, "the boss body is drawn at the boss height, capped at %.1f m (%.2f m)" % [boss.BODY_MAX_M, h])
		boss.aggro()
		for i in 8: await physics_frame
		check(boss.body.current == "Roar", "the boss roars on aggro (%s)" % boss.body.current)
		if out != "":
			await _wait(0.9)
			await _save(out + "/cast_bosses.png", at + Vector3(0.5, 1.2, 0.5), 0.5)
		boss.state = "wind"; boss.wind_left = 0.5; boss.roared = true
		boss.body.current = ""
		for i in 4: await process_frame
		check(boss.body.current in ["Attack", "Hit"], "a wind-up plays the attack clip (%s)" % boss.body.current)
		boss.state = "chase"; boss.wind_left = 0.0; boss.slam_cd = 99.0; boss.atk_cd = 99.0
		boss.hit(1.0)
		var seen_hit := false
		for i in 6:
			await process_frame
			if boss.body.current == "Hit": seen_hit = true; break
		check(seen_hit or boss.body.current == "Hit", "a hit plays the hit clip (%s)" % boss.body.current)
		boss.hit(boss.hp + 1.0)
		for i in 3: await physics_frame
		check(boss.state == "dead" and boss.body.current == "Dead", "death plays the dead clip")
		await _wait(2.8)
		check(not is_instance_valid(boss), "the dead boss sinks and is freed")
	for m in [elite, echo, plain, elite_plain]:
		if is_instance_valid(m):
			g.monsters.erase(m); lab.targets.erase(m); m.queue_free()

	# 4. lineup of all 15 models, toon shaded as in game, on a plain stage
	if out != "":
		var vp := SubViewport.new()
		vp.size = Vector2i(2400, 560); vp.own_world_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var env := WorldEnvironment.new(); env.environment = Environment.new()
		env.environment.background_mode = Environment.BG_COLOR
		env.environment.background_color = Color(0.16, 0.15, 0.14)
		env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color = Color(0.6, 0.6, 0.62)
		vp.add_child(env)
		var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-40, 25, 0); vp.add_child(sun)
		var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 3.6
		vp.add_child(cam)
		cam.look_at_from_position(Vector3(0, 1.4, 8.0), Vector3(0, 0.95, 0))
		var i := 0
		for k in models:
			var b = CAST.new(); vp.add_child(b)
			b.build({"model": k}, 1.8)
			b.anim.stop()
			b.position = Vector3(-7.0 + i * 1.0, 0, 0)
			b.face(Vector3(0.25, 0, 1)); i += 1
			var lb := Label3D.new(); lb.text = k; lb.font_size = 40; lb.position = b.position + Vector3(0, -0.12, 0.5)
			lb.modulate = Color(0.95, 0.85, 0.55); vp.add_child(lb)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png(out + "/cast_lineup.png")
		vp.queue_free()
	print("verify_act1_cast: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
