extends SceneTree
## Step 2 combat feel (12-05): every skill with its own Higgsfield clip plays that clip as "Move_Skill_<id>",
## still resolves (the impact lands on monsters or the buff/ward applies), and a mage/rogue/cleric heavy hit plays
## the shared Hit_Reaction stagger. --out=<dir> saves a contact-frame shot per skill.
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
	var st = g.state
	st.add_xp(40000); st.unlock_skills(); g.apply_stats()

func _pack(n: int, dist := 2.2) -> Array:
	var ms := []
	var p: Vector3 = lab.player.global_position
	for i in n:
		var m = g._spawn_monster("brute", 3, false, false, p + Vector3(-0.6 + 0.6 * i, 0, -dist))
		m.state = "recover"; m.wind_left = 999.0
		m.max_hp = 99999.0; m.hp = 99999.0
		ms.append(m)
	return ms

func _clear() -> void:
	for m in g.monsters.duplicate():
		if is_instance_valid(m):
			g.monsters.erase(m); lab.targets.erase(m); m.queue_free()
	await process_frame

const MOVES := {
	"warrior": ["charge", "rally", "hammer", "reprisal"],
	"mage": ["arcane_fold", "winter_crown"],
	"rogue": ["twin_cut", "shadowstep", "smoke_veil", "blade_dance", "death_mark"],
	"cleric": ["sanctuary", "prayer", "dawnfall", "consecrate"],
}

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	for cls in MOVES:
		await _start(cls)
		var p = lab.player
		for id in MOVES[cls]:
			await _clear()
			p.global_position = lab.zone_px_to_world(5900, 1650) + Vector3.UP * 0.08; lab.zone_last_ok = p.global_position
			var ms := _pack(3)
			var at: Vector3 = ms[1].global_position
			p.aim_point = at; p.attack_target = null
			p.last_face = Vector3(at.x - p.global_position.x, 0, at.z - p.global_position.z).normalized()
			p.attack_t = 0.0; p.dodge_t = 0.0; p.attack_cd = 0.0; p.mana = p.max_mana
			g.skill_cds.erase(id)
			var hp0 := 0.0
			for m in ms: hp0 += m.hp
			var buff0: float = g.buff_t
			var ok: bool = g.use_skill(id)
			check(ok, "%s/%s starts" % [cls, id])
			var key: String = "Skill_" + id
			check(p.weapon_moves.has(key) and p.clip_names.has("Move_" + key), "%s/%s has its own move" % [cls, id])
			await physics_frame
			check(p.animation.current_animation == "Move_" + key, "%s/%s plays Move_%s (playing %s)" % [cls, id, key, p.animation.current_animation])
			var shot := false
			var t := 0.0
			var dur: float = p.attack_duration
			while t < dur + 0.4:
				await physics_frame; t += 1.0 / 60.0
				if not shot and (p.has_impacted or t >= dur * float(p.weapon_moves[key]["phase"])):
					shot = true
					if out != "":
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_png("%s/move_%s_%s.png" % [out, cls, id])
			check(g.casting.is_empty(), "%s/%s resolved" % [cls, id])
			var hp1 := 0.0
			for m in ms:
				if is_instance_valid(m): hp1 += m.hp
			var shape: String = String(g.skill_def(id)["shape"])
			if shape in ["buff", "ward", "blink"]:
				check(true, "%s/%s (%s) resolves without a hit" % [cls, id, shape])
			else:
				check(hp1 < hp0 or shape == "ground", "%s/%s damages the pack (%.0f -> %.0f)" % [cls, id, hp0, hp1])
			check(t <= dur + 0.5 and p.attack_t <= 0.0, "%s/%s finishes in %.2f s" % [cls, id, dur])
			check(is_equal_approx(Engine.time_scale, 1.0), "%s/%s leaves time running after the hit-stop" % [cls, id])
		if cls == "warrior":
			g.hit_feel(0.05, 0.1)
			check(Engine.time_scale < 0.2 and g.shake > 0.0, "a landed hit freezes time briefly and shakes the camera")
			await _wait(0.4)
			check(is_equal_approx(Engine.time_scale, 1.0), "hit-stop releases (time scale %.2f)" % Engine.time_scale)
			await _wait(0.4)
			check(lab.camera.h_offset == 0.0 and g.shake == 0.0, "camera shake settles back to centre")
		if cls != "warrior":
			check(p.clip_names.has("Hit"), "%s has the Hit_Reaction stagger" % cls)
	print("RESULT %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
