extends SceneTree
## In-game close-ups of each hero holding their weapons (visual QA for the 12-04 weapon fit): idle front, idle
## three-quarter from the shield side, guard (fight idle), walking, and the contact moment of the first attack.
##   xvfb-run godot --path . --rendering-driver opengl3 -s tests/capture_hero_weapons.gd -- --out=/tmp/w
var out := "/tmp"
var cam: Camera3D

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a == "--toon=0": load("res://scripts/three_d/hero_toon.gd").enabled = false
	call_deferred("_run")

func _shot(p, yaw_deg: float, tag: String, dist := 2.6) -> void:
	var f: Vector3 = p.last_face if p.last_face.length() > 0.1 else Vector3(0, 0, 1)
	var d := f.rotated(Vector3.UP, deg_to_rad(yaw_deg))
	var tgt: Vector3 = p.global_position + Vector3.UP * 0.95
	cam.global_position = tgt + d * dist + Vector3.UP * 0.35
	cam.look_at(tgt, Vector3.UP)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var c: Vector2 = cam.unproject_position(tgt)
	img = img.get_region(Rect2i(Vector2i(c) - Vector2i(300, 380), Vector2i(600, 760)))
	img.save_png("%s/hero_%s.png" % [out, tag])

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var lab = null
	for cls in ["warrior", "mage", "rogue", "cleric"]:
		if lab != null: lab.queue_free(); await process_frame
		load("res://scripts/game/game_state.gd").new_character(cls, "Aldric")
		var boot = load("res://scripts/game/game_boot.gd")
		boot.class_id = cls; boot.new_game = true
		lab = (load("res://scenes/game.tscn") as PackedScene).instantiate()
		root.add_child(lab)
		for i in 12: await physics_frame
		lab.travel_to("whisperwood", [0, 0])
		await create_timer(1.6).timeout
		var p = lab.player
		p.global_position = lab.zone_px_to_world(5900, 1650) + Vector3.UP * 0.08; lab.zone_last_ok = p.global_position
		for m in lab.game.monsters.duplicate():
			if is_instance_valid(m) and m.global_position.distance_to(p.global_position) < 20.0:
				lab.game.monsters.erase(m); lab.targets.erase(m); m.queue_free()
		# the real gameplay camera first (how the hero reads on the painted zone), cropped around him
		await create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		var gcam := root.get_viewport().get_camera_3d()
		var gimg := root.get_texture().get_image()
		var gc: Vector2 = gcam.unproject_position(p.global_position + Vector3.UP * 0.9)
		gimg.get_region(Rect2i(Vector2i(gc) - Vector2i(240, 200), Vector2i(480, 400))).save_png("%s/hero_%s_9_gamecam.png" % [out, cls])
		cam = Camera3D.new(); cam.fov = 40.0; root.add_child(cam); cam.current = true
		await create_timer(1.0).timeout
		await _shot(p, 0.0, cls + "_0_idle_front")
		await _shot(p, 60.0, cls + "_1_idle_shieldside")
		await _shot(p, -60.0, cls + "_2_idle_weaponside")
		if "combat_t" in p:
			p.combat_t = 30.0
			await create_timer(0.8).timeout
			await _shot(p, 35.0, cls + "_3_guard")
			p.combat_t = 0.0
		var target = lab.game._spawn_monster("brute", 3, false, false, p.global_position + p.last_face * 1.7)
		target.state = "recover"; target.wind_left = 999.0; target.max_hp = 99999.0; target.hp = 99999.0
		p.aim_point = target.global_position
		p.attack_t = 0.0; p.attack_cd = 0.0
		p._attack("Slash", 0.72)
		var dur: float = p.attack_duration
		while dur - p.attack_t < dur * 0.55: await physics_frame
		await _shot(p, 50.0, cls + "_4_attack")
		cam.queue_free()
		print("captured ", cls)
	quit(0)
