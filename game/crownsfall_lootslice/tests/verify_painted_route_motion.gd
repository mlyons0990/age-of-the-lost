extends SceneTree
## Starts at an authored Kingsroad arrival and follows a real detour through gameplay physics.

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

	var origin_px := Vector2(6687, 5108)
	var goal_px := Vector2(2209, 3488)
	if "--crownsfall-arrival" in OS.get_cmdline_user_args():
		origin_px = Vector2(760, 1527)
		goal_px = Vector2(12116, 4408)
	lab.travel_to("kingsroad_fields", [origin_px.x, origin_px.y])
	await create_timer(1.6).timeout
	for monster in lab.game.monsters:
		monster.set_physics_process(false)
	var origin: Vector3 = lab.player.global_position
	var goal: Vector3 = lab.zone_px_to_world(goal_px.x, goal_px.y)
	var begin := Vector2(origin.x, origin.z)
	var end := Vector2(goal.x, goal.z)
	if lab.zone_line_clear(begin, end):
		_fail(lab, "Expected a blocked direct segment in Kingsroad")
		return

	var started := Time.get_ticks_usec()
	lab.zone_move_to(goal)
	var micros := Time.get_ticks_usec() - started
	var corners: int = lab.zone_route.size() + 1
	if not lab.player.move_target.is_finite() or corners < 2:
		_fail(lab, "The route must issue a detour with multiple corners")
		return
	print("PASS Issued Kingsroad detour with ", corners, " corners in ", micros, " us")

	var walked := 0.0
	var previous := begin
	for frame in 3600:
		await physics_frame
		var position: Vector3 = lab.player.global_position
		if not lab.zone_walkable(position):
			_fail(lab, "Hero stepped outside the walkable painting")
			return
		var current := Vector2(position.x, position.z)
		walked += previous.distance_to(current)
		previous = current
		if current.distance_to(end) < 0.45 and lab.zone_route.is_empty():
			print("PASS Hero followed the detour to the goal on walkable ground (", snappedf(walked, 0.1), " m)")
			lab.free()
			quit()
			return
	_fail(lab, "Hero did not reach the goal: distance=" + str(previous.distance_to(end)))

func _fail(lab: Node, message: String) -> void:
	print("FAIL ", message)
	lab.free()
	quit(1)
