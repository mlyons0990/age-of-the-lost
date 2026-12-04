extends SceneTree
## Side-by-side previews of real headgear and weapon items on the playable
## Warrior and Mage models. Run with --out=<absolute directory>.

const SKILLS := preload("res://scripts/game/skills.gd")
const APPEARANCE := preload("res://scripts/game/gear_visuals.gd")
const SOCKETS := preload("res://scripts/three_d/equipment_sockets3d.gd")
const GRIPS := preload("res://scripts/three_d/pilot_hand_grips.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var output := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			output = arg.trim_prefix("--out=")
	if output.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Appearance captures require a display and --out=<directory>.")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(1)
		return
	root.size = Vector2i(696, 696)
	var stage := WorldEnvironment.new()
	stage.environment = Environment.new()
	stage.environment.background_mode = Environment.BG_COLOR
	stage.environment.background_color = Color("#343235")
	stage.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	stage.environment.ambient_light_color = Color("#b6bcd1")
	stage.environment.ambient_light_energy = 0.72
	root.add_child(stage)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45.0, -28.0, 0.0)
	light.light_color = Color("#fff0d0")
	light.light_energy = 0.94
	root.add_child(light)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(camera)
	camera.make_current()

	for hero in ["warrior", "mage", "rogue", "cleric"]:
		var profile: ClassData = SKILLS.class_data(hero)
		var body := profile.hero_model.instantiate() as Node3D
		root.add_child(body)
		var animation := body.find_child("AnimationPlayer") as AnimationPlayer
		animation.play("Idle")
		animation.seek(0.0, true)
		animation.pause()
		var sockets := SOCKETS.new()
		body.add_child(sockets)
		var skeleton := body.find_children("*", "Skeleton3D")[0] as Skeleton3D
		var anchors := {}
		if hero in ["warrior", "mage"]:
			var grips := GRIPS.new()
			skeleton.add_child(grips)
			anchors = grips.configure(body, skeleton, hero == "mage")
			sockets.hand_grips = grips
		sockets.configure(body, anchors)
		var appearance := APPEARANCE.new()
		body.add_child(appearance)
		appearance.setup(body, profile, sockets)
		var gear := {"weapon": {"slot": "staff" if hero == "mage" else "weapon", "rarity": 0}}
		if hero in ["warrior", "cleric"]:
			gear["offhand"] = {"slot": "offhand", "rarity": 0}
		camera.size = 0.77
		var focus := Vector3(0.0, 1.57, 0.073)
		camera.look_at_from_position(focus + Vector3(0.57, 0.21, 1.0), focus)
		appearance.apply(gear)
		await _capture(output.path_join(hero + "_bare.jpg"))
		gear["helm"] = {"slot": "hood" if hero == "mage" else "helm", "rarity": 0}
		appearance.apply(gear)
		await _capture(output.path_join(hero + "_headgear.jpg"))

		if hero in ["warrior", "mage"]:
			camera.size = 2.08
			focus = Vector3(0.0, 0.9, 0.1)
			camera.look_at_from_position(focus + Vector3(0.96, 0.50, 1.0), focus)
			await _capture(output.path_join(hero + "_before.jpg"))
			gear["armor"] = {"slot": "robe" if hero == "mage" else "armor", "rarity": 2}
			if hero == "mage":
				gear["weapon"] = {"slot": "wand", "rarity": 0}
				gear["offhand"] = {"slot": "focus", "rarity": 0}
			appearance.apply(gear)
			await _capture(output.path_join(hero + "_after.jpg"))
		body.queue_free()
		await process_frame
	quit(0)

func _capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_jpg(path, 0.92) != OK:
		push_error("Failed to write " + path)
		quit(1)
