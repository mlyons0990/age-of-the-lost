extends SceneTree
## Run with a display and --out=<absolute directory>. Renders the default GLBs'
## idle pose under the same neutral lighting and camera framing for art review.

const MODELS := {
	"warrior": "res://models/higgsfield_pilot/knight_pilot_armed.glb",
	"mage": "res://models/higgsfield_mage/mage_pilot_armed.glb"
}
const VIEWS := {
	"front": Vector3(0.0, 0.24, 1.0),
	"side": Vector3(1.0, 0.24, 0.0),
	"back": Vector3(0.0, 0.24, -1.0),
	"three_quarter": Vector3(0.75, 0.35, 1.0)
}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			output = argument.trim_prefix("--out=")
	if output.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Model review requires a graphical display and --out=<directory>.")
		quit(1)
		return

	var status := DirAccess.make_dir_recursive_absolute(output)
	if status != OK:
		push_error("Cannot create model review directory: " + output)
		quit(1)
		return
	root.size = Vector2i(720, 720)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#30333a")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("#c6c9d1")
	world.environment.ambient_light_energy = 0.62
	root.add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, 28.0, 0.0)
	key.light_energy = 0.9
	root.add_child(key)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.55
	root.add_child(camera)
	camera.make_current()
	var focus := Vector3.UP * 1.04

	for hero in MODELS:
		var model := (load(MODELS[hero]) as PackedScene).instantiate() as Node3D
		root.add_child(model)
		var player := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		player.play("Idle")
		player.seek(0.0, true)
		player.pause()
		for view in VIEWS:
			camera.look_at_from_position(focus + (VIEWS[view] as Vector3).normalized() * 5.0, focus)
			await process_frame
			await RenderingServer.frame_post_draw
			var file := output.path_join("%s_%s.jpg" % [hero, view])
			if root.get_texture().get_image().save_jpg(file, 0.94) != OK:
				push_error("Failed to write " + file)
				quit(1)
				return
			print("Saved " + file)
		model.queue_free()
		await process_frame
	quit()
