extends SceneTree
## Verifies queued artwork loads are consumed when a live game scene is freed.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var state = load("res://scripts/game/game_state.gd")
	var boot = load("res://scripts/game/game_boot.gd")
	state.new_character("warrior")
	boot.class_id = "warrior"
	boot.new_game = true
	var lab = load("res://scenes/game.tscn").instantiate()
	root.add_child(lab)
	for frame in 12:
		await physics_frame

	var built: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign_built.json"))
	lab.travel_to("hollowmere", built.hollowmere.exits[0].inside)
	await create_timer(1.6).timeout

	# Move the camera focus over an unloaded tile and free the scene in the same frame.
	for tile in lab.zone_tiles:
		if tile.state != 0:
			continue
		var centre: Vector2 = tile.rect.get_center()
		lab.zone_cam_focus = lab.zone_px_to_world(centre.x, centre.y)
		lab.zone_stream()
		break

	var pending: Array[String] = []
	for tile in lab.zone_tiles:
		if tile.state == 1:
			for key in ["image", "depth"]:
				if tile[key] != "" and not pending.has(tile[key]):
					pending.append(tile[key])
	if pending.is_empty():
		print("FAIL The test requires at least one pending tile request")
		lab.queue_free()
		quit(1)
		return

	lab.free()
	var remaining := 0
	for path in pending:
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			remaining += 1
	print(("PASS " if remaining == 0 else "FAIL ") +
		"%d/%d queued requests released on scene exit" % [pending.size() - remaining, pending.size()])
	quit(1 if remaining else 0)
