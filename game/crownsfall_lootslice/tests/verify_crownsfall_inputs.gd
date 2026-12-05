extends SceneTree
## Pushes input events through the real HUD and game scene. Run with isolated user data.

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + description)

func _key(code: Key) -> void:
	for pressed in [true, false]:
		var input := InputEventKey.new()
		input.keycode = code
		input.pressed = pressed
		root.push_input(input, true)

func _click(at: Vector2) -> void:
	for pressed in [true, false]:
		var input := InputEventMouseButton.new()
		input.button_index = MOUSE_BUTTON_LEFT
		input.position = at
		input.global_position = at
		input.pressed = pressed
		root.push_input(input, true)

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

	_check(lab.game.zone_id() == "crownsfall", "A new Warrior opens Crownsfall")
	var inventory: Control = lab.game.ui.inv
	_key(KEY_I)
	_check(inventory.visible and inventory.position.x > root.size.x * 0.5,
		"I opens the inventory on the right")
	_key(KEY_I)
	_check(not inventory.visible, "I closes the inventory")

	_key(KEY_TAB)
	_check(lab.hud.overlay_map.shown, "Tab opens the overlay map")
	_key(KEY_TAB)
	_check(not lab.hud.overlay_map.shown, "Tab closes the overlay map")

	var origin: Vector3 = lab.player.global_position
	var screen := Vector2.INF
	for direction in 8:
		var offset := Vector2.RIGHT.rotated(TAU * direction / 8.0) * 2.4
		var target := Vector3(origin.x + offset.x, 0.0, origin.z + offset.y)
		var projected: Vector2 = lab.camera.unproject_position(target)
		if not Rect2(Vector2(root.size) * 0.2, Vector2(root.size) * 0.6).has_point(projected):
			continue
		var near_npc := false
		for npc in lab.game.npcs:
			if target.distance_to(npc.pos) < 4.0:
				near_npc = true
				break
		if not near_npc and lab.zone_line_clear(Vector2(origin.x, origin.z), Vector2(target.x, target.z)):
			screen = projected
			break
	_check(screen.is_finite(), "Found nearby clear ground for a mouse input")
	if screen.is_finite():
		_click(screen)
		await create_timer(0.6).timeout
		_check(lab.player.global_position.distance_to(origin) > 0.4, "Left click moves the hero")
		_key(KEY_SPACE)
		_check(lab.player.dodge_t > 0.0, "Space starts a dodge")

	await _verify_mira_dialogue(lab)
	await _verify_kingsroad_exit(lab)
	lab.queue_free()
	for frame in 3:
		await process_frame
	print("ACT 1 ENTRY RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _verify_mira_dialogue(lab: Node3D) -> void:
	var game = lab.get("game")
	var mira: Dictionary = {}
	for npc in game.npcs:
		if npc.id == "mira":
			mira = npc
			break
	_check(not mira.is_empty(), "Mira is present at the opening quest")
	if mira.is_empty():
		return

	# Start this interaction inside talk range to isolate dialogue input from navigation.
	var spot: Vector3 = mira.pos + Vector3.UP * 0.08
	lab.get("player").global_position = spot
	lab.set("zone_last_ok", spot)
	lab.set("zone_cam_focus", Vector3.INF)
	await process_frame
	var camera: Camera3D = lab.get("camera")
	_click(camera.unproject_position(mira.pos + Vector3.UP * 1.1))
	_check(game.ui.panel_kind == "dialogue" and game.talking_npc == "mira",
		"Clicking Mira opens her dialogue")
	if game.ui.panel_kind != "dialogue":
		return

	for frame in 3:
		await process_frame
	var response: Button = null
	for button in game.ui.panel.find_children("*", "Button", true, false):
		if button.text == "I'll find out.":
			response = button
			break
	_check(response != null, "Opening quest dialogue offers its response")
	if response == null:
		return
	var previous_gold: int = game.state.gold
	var button_centre := response.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = button_centre
	motion.global_position = button_centre
	root.push_input(motion, true)
	_click(button_centre)
	await process_frame
	_check(game.state.quest_state("Q_A01_01") == "done" and
		game.state.quest_state("Q_A01_02") == "active", "Clicking the response completes the quest and unlocks Kingsroad")
	_check(game.state.gold == previous_gold + int(game.quest_def("Q_A01_01").reward.gold),
		"Dialogue turn-in grants the expected gold once")

func _verify_kingsroad_exit(lab: Node3D) -> void:
	var game = lab.get("game")
	if game.state.quest_state("Q_A01_02") != "active":
		_check(false, "The first quest must unlock Kingsroad before the gate check")
		return
	while lab.get("player").dodge_t > 0.0:
		await physics_frame
	var approach: Vector3 = lab.call("zone_px_to_world", 6800.0, 5300.0)
	var threshold: Vector3 = lab.call("zone_px_to_world", 6825.0, 5724.0)
	var player = lab.get("player")
	# Begin on the authored return landing. Movement through the gate uses the real click path.
	player.global_position = approach + Vector3.UP * 0.08
	lab.set("zone_last_ok", player.global_position)
	lab.set("zone_cam_focus", Vector3.INF)
	await process_frame
	await physics_frame
	var camera: Camera3D = lab.get("camera")
	_click(camera.unproject_position(threshold))
	for frame in 360:
		await physics_frame
		if game.zone_id() == "kingsroad_fields" and not lab.get("zone_traveling"):
			break
	_check(game.zone_id() == "kingsroad_fields", "Clicking the gate walks the hero into Kingsroad")
	_check(game.state.quest_state("Q_A01_02") == "active", "Crossing the gate preserves the active quest")
