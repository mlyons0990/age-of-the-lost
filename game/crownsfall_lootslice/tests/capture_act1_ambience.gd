extends SceneTree
## Compare the same authored viewpoints with the preview off and on.

var output := ""

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--out="):
			output = argument.substr(6)
	call_deferred("_run")

func _run() -> void:
	if DisplayServer.get_name() == "headless" or output.is_empty():
		push_error("Use a graphical Godot session and supply --out")
		quit(1)
		return
	root.size = Vector2i(1920, 1080)
	var state = load("res://scripts/game/game_state.gd")
	var boot = load("res://scripts/game/game_boot.gd")
	state.new_character("warrior")
	boot.class_id = "warrior"
	boot.new_game = true
	var lab = load("res://scenes/game.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	var controller = lab.get_node("LivingWorldController")
	lab.set_physics_process(false)
	var views := [{"label": "plaza", "at": Vector2(7210, 3030)}, {"label": "citadel_falls", "at": Vector2(11420, 1725)}]
	if "--chapel" in OS.get_cmdline_user_args():
		await lab.travel_to("sunken_chapel", [760, 1866])
		for monster in lab.game.monsters:
			monster.set_physics_process(false)
		views = [{"label": "chapel_basin", "at": Vector2(9030, 5140)}, {"label": "chapel_altar", "at": Vector2(9414, 1564)}]
	for view in views:
		var point: Vector3 = lab.zone_px_to_world(view.at.x, view.at.y)
		if not lab.zone_walkable(point):
			push_error("Capture viewpoint is outside the walkable area: " + view.label)
			lab.queue_free()
			quit(1)
			return
		lab.player.global_position = point + Vector3.UP * 0.08
		lab.zone_last_ok = point
		lab.zone_cam_focus = Vector3.INF
		await process_frame
		lab.zone_stream(true)
		controller.configure(0, false)
		await _capture(view.label + "_off")
		controller.configure(3, false)
		await create_timer(0.95).timeout
		await _capture(view.label + "_on")
		await create_timer(0.32).timeout
		await _capture(view.label + "_later")
	lab.queue_free()
	await process_frame
	quit()

func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var result := img.save_png(output.path_join(label + ".png"))
	print("CAPTURE ", label, " ", img.get_size(), " result=", result)
