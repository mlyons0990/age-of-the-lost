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

	lab.queue_free()
	for frame in 3:
		await process_frame
	print("CROWNSFALL INPUT RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
