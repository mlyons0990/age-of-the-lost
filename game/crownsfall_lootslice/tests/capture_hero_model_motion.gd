extends SceneTree
## Renders real controller motion from the rig lab. Run with a graphical
## display and --out=<absolute directory>. Capture cadence is 20 Hz.

const LAB := preload("res://scripts/three_d/rig_lab.gd")
const FRAME_COUNT := 24

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			output = argument.trim_prefix("--out=")
	if output.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Motion review requires a graphical display and --out=<directory>.")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		push_error("Cannot create motion review directory: " + output)
		quit(1)
		return
	root.size = Vector2i(560, 560)
	for hero in ["warrior", "mage"]:
		var lab = LAB.new()
		lab.use_pilot_knight_candidate = hero == "warrior"
		lab.use_pilot_mage_candidate = hero == "mage"
		lab.pilot_camera_distance = 5.5
		root.add_child(lab)
		for frame in 40:
			await physics_frame
		var actor = lab.player
		if hero == "warrior":
			actor._attack("Slash", 0.72)
		elif not actor.cast_spell("Bolt"):
			push_error("Mage Bolt was not accepted by the controller.")
			quit(1)
			return
		print("%s runtime clip: %s" % [hero, actor.animation.current_animation])
		for frame in FRAME_COUNT:
			await RenderingServer.frame_post_draw
			var file := output.path_join("%s_%02d.jpg" % [hero, frame])
			if root.get_texture().get_image().save_jpg(file, 0.93) != OK:
				push_error("Failed to write " + file)
				quit(1)
				return
			for tick in 3:
				await physics_frame
		lab.queue_free()
		for frame in 5:
			await process_frame
	quit()
