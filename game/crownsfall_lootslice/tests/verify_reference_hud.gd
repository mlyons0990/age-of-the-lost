extends SceneTree
## Isolated Crownsfall HUD layout test. Pass 720 or 1080 and optionally --shot=/path.jpg.
const STATE := preload("res://scripts/game/game_state.gd")
const BOOT := preload("res://scripts/game/game_boot.gd")
const GAME := preload("res://scenes/game.tscn")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + text)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1280, 720) if args.has("720") else Vector2i(1920, 1080)
	var starting := STATE.new_character("mage")
	starting.level = 25
	starting.unlock_skills()
	starting.save()
	BOOT.class_id = "mage"
	BOOT.new_game = true
	var lab = GAME.instantiate()
	root.add_child(lab)
	for frame in 12:
		await physics_frame
	var hud = lab.hud
	var bounds := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	_check(hud.bar_slots.size() == 5 and hud.potion_slots.size() == 5, "Five skill and five flask wells show in the bottom bar")
	_check(hud.skill_loadout.size() == 8 and hud.mouse_skill_buttons.size() == 3, "All eight skill assignments remain available")
	_check(bounds.encloses(hud.hp_label.get_global_rect()) and bounds.encloses(hud.mp_label.get_global_rect()),
		"Both framed value plates fit the viewport")
	_check(hud.potion_slots[4].rect.end.x < hud.xp_rect.position.x
		and hud.xp_rect.end.x < hud.bar_slots[0].rect.position.x,
		"The central XP track fits between the two bars")
	_check(bounds.encloses(hud.xp_rect) and bounds.encloses(hud.level_label.get_global_rect()),
		"The XP track and level badge fit the viewport")
	for i in 5:
		var tile: Rect2 = hud.bar_slots[i].rect
		var footer: Label = hud.key_labels[hud.SLOT_ACTIONS[i]]
		_check(bounds.encloses(tile) and is_equal_approx(tile.size.x, tile.size.y)
			and hud.skill_icons[i].size.is_equal_approx(tile.size), "Square skill tile %d fills the artwork well" % (i + 1))
		_check(bounds.encloses(footer.get_global_rect()) and footer.position.y > tile.end.y,
			"Dedicated skill footer %d sits below the artwork" % (i + 1))
	_check(hud.utility_button.is_visible_in_tree() and bounds.encloses(hud.utility_button.get_global_rect()),
		"Handy inventory tile fits beside the potion belt")
	hud.utility_button.pressed.emit()
	_check(lab.game.ui.inv.visible, "Inventory tile opens the existing inventory panel")
	lab.game.ui.toggle_inventory()
	hud.toggle_bind_menu()
	_check(hud.mouse_skill_buttons.values().all(func(button): return button.is_visible_in_tree()),
		"Mouse skill assignments are reachable in key bindings")
	hud.toggle_bind_menu()
	lab.player.hp = lab.player.max_hp * .5
	lab.player.mana = lab.player.max_mana * .25
	await process_frame
	await process_frame
	_check(absf(hud.hp_frac - .5) < .025 and absf(hud.mp_frac - .25) < .025,
		"The existing drain shaders still receive live life and mana ratios")
	_check(hud._group_number(3420) == "3,420" and hud._group_number(1280) == "1,280",
		"Value plates use the reference thousands grouping")
	lab.player.hp = lab.player.max_hp
	lab.player.mana = lab.player.max_mana
	lab.game.state.xp = int(lab.game.state.xp_need() * .62)
	for arg in args:
		if arg.begins_with("--shot=") and DisplayServer.get_name() != "headless":
			await process_frame
			await RenderingServer.frame_post_draw
			_check(root.get_texture().get_image().save_jpg(arg.trim_prefix("--shot="), .80) == OK, "Captured live Crownsfall HUD")
	print("REFERENCE HUD: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
