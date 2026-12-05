extends SceneTree
## Step 2 skill moves, for the owner: each skill with its own clip, shot in three frames (wind-up, contact,
## follow-through) from a close three-quarter camera, with two test dummies to the hero's right.
## --out=<dir> (required) writes move3_<class>_<skill>_<n>.png.
var out := ""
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
	g.state.add_xp(40000); g.state.unlock_skills(); g.apply_stats()

const MOVES := {
	"warrior": ["charge", "rally", "hammer", "reprisal"],
	"mage": ["arcane_fold", "winter_crown"],
	"rogue": ["twin_cut", "shadowstep", "smoke_veil", "blade_dance", "death_mark"],
	"cleric": ["sanctuary", "prayer", "dawnfall", "consecrate"],
}

## Crop around the hero (and the dummies to the right) from a 4K frame of the real game camera.
func _save(p, path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var c: Vector2 = lab.camera.unproject_position(p.global_position + Vector3(1.0, 1.0, 0))
	c *= float(img.get_width()) / float(lab.camera.get_viewport().get_visible_rect().size.x)
	var w := int(img.get_width() * 0.34); var h := int(w * 0.75)
	var r := Rect2i(int(c.x) - w / 2, int(c.y) - h / 2, w, h)
	r.position = r.position.clamp(Vector2i.ZERO, Vector2i(img.get_width() - w, img.get_height() - h))
	img.get_region(r).save_png(path)

func _run() -> void:
	root.size = Vector2i(2560, 1440)
	for cls in MOVES:
		await _start(cls)
		var p = lab.player
		for id in MOVES[cls]:
			for m in g.monsters.duplicate():
				if is_instance_valid(m): g.monsters.erase(m); lab.targets.erase(m); m.queue_free()
			p.global_position = lab.zone_px_to_world(5900, 1500) + Vector3.UP * 0.08; lab.zone_last_ok = p.global_position
			await physics_frame
			var dist := 6.0 if id in ["charge", "blade_dance"] else (4.0 if id in ["arcane_fold", "shadowstep"] else 1.9)
			var ms := []
			for i in 2:
				var m = g._spawn_monster("brute", 3, false, false, p.global_position + Vector3(dist, 0, -0.7 + 1.4 * i))
				m.state = "recover"; m.wind_left = 999.0; m.max_hp = 99999.0; m.hp = 99999.0
				ms.append(m)
			var aim: Vector3 = p.global_position + Vector3(dist, 0, 0)
			if id in ["arcane_fold", "shadowstep"]: aim = p.global_position + Vector3(2.0, 0, 0)
			p.click_to_move = false                # aim comes from here, not the (absent) cursor
			p.aim_point = aim; p.attack_target = null; p.last_face = Vector3.RIGHT
			var mm := InputEventMouseMotion.new()     # the game aims at the real cursor every frame
			mm.position = lab.camera.unproject_position(aim); mm.global_position = mm.position
			root.push_input(mm)
			Input.warp_mouse(mm.position)
			p.attack_t = 0.0; p.dodge_t = 0.0; p.attack_cd = 0.0; p.mana = p.max_mana
			g.skill_cds.erase(id)
			for k in 20: await physics_frame
			var start: Vector3 = p.global_position
			if not g.use_skill(id): print("did not start ", id); continue
			var key: String = "Skill_" + id
			var dur: float = p.attack_duration
			var ph: float = float(p.weapon_moves[key]["phase"])
			var marks := [ph * 0.45, ph + 0.02, minf(0.9, ph + (1.0 - ph) * 0.55)]
			var t := 0.0; var n := 0
			while n < 3 and t < dur + 0.5:
				await process_frame
				t += 1.0 / 60.0
				var cp: float = p.animation.current_animation_position / maxf(0.01, p.animation.current_animation_length) if p.animation.current_animation == "Move_" + key else 1.0
				if cp >= marks[n]:
					await _save(p, "%s/move3_%s_%s_%d.png" % [out, cls, id, n])
					n += 1
			print("shot ", cls, " ", id, " ", n)
			Engine.time_scale = 1.0
			for k in 30: await physics_frame
	quit(0)
