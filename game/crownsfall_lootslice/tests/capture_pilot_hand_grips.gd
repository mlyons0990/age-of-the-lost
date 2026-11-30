extends SceneTree
## Renders equipped grip close-ups from the actual pilot GLBs.
## Run with --out=<directory> and optionally --original for the direct import.
const GRIPS := preload("res://scripts/three_d/pilot_hand_grips.gd")
const SLOTS := preload("res://scripts/three_d/equipment_sockets3d.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var out := ""
	var original := false
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			out = argument.trim_prefix("--out=")
		elif argument == "--original":
			original = true
	if out.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Grip review requires a graphical display and --out=<directory>.")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(out) != OK:
		push_error("Cannot create grip review directory: " + out)
		quit(1)
		return
	root.size = Vector2i(560, 560)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#454650")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.7
	root.add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, -20, 0)
	light.light_energy = 0.9
	root.add_child(light)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 0.39
	root.add_child(camera)
	for id in ["warrior","mage"]:
		var model: Node3D = load("res://models/higgsfield_pilot/knight_pilot_armed.glb" if id == "warrior" else "res://models/higgsfield_mage/mage_pilot_armed.glb").instantiate()
		root.add_child(model)
		var anim: AnimationPlayer = model.find_child("AnimationPlayer")
		anim.play("Idle")
		anim.seek(0.0, true)
		anim.pause()
		var slots := SLOTS.new()
		model.add_child(slots)
		var sk: Skeleton3D = model.find_children("*", "Skeleton3D")[0]
		var grip_origins := {}
		if not original:
			var grip := GRIPS.new()
			sk.add_child(grip)
			grip_origins = grip.configure(model, sk, id == "mage")
		slots.configure(model, grip_origins)
		await process_frame
		await process_frame
		for slot in ["weapon","offhand"]:
			var bone := slots.skeleton.find_bone("RightHand" if slot == "weapon" else "LeftHand")
			var wrist: Vector3 = slots.skeleton.to_global(slots.skeleton.get_bone_global_pose(bone).origin)
			var eye := Vector3(-0.55 if slot == "weapon" else 0.55, 0.3, 0.7)
			for view in 3:
				camera.look_at_from_position(wrist + eye.rotated(Vector3.UP, view * TAU / 3.0), wrist + Vector3.DOWN * 0.07)
				await process_frame
				await RenderingServer.frame_post_draw
				var status := root.get_texture().get_image().save_jpg("%s/%s_%s_%s.jpg" % [out, id, slot, view], 0.91)
				if status != OK:
					quit(1)
					return
		model.queue_free()
		await process_frame
	quit()
