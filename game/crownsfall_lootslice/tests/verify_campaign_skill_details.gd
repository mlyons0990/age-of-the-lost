extends SceneTree
## Run against the hydrated campaign with disposable XDG data. Pass 720 or 1080 and an optional JPEG path.
const BOOT := preload("res://scripts/game/game_boot.gd")
const GAME := preload("res://scenes/game.tscn")
const SKILLS := preload("res://scripts/game/skills.gd")
const STATE := preload("res://scripts/game/game_state.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + detail)

func _layout() -> void:
	for frame in 4:
		await process_frame

func _labels(node: Node) -> String:
	var copy := ""
	for label in node.find_children("*", "Label", true, false):
		copy += label.text + "\n"
	for label in node.find_children("*", "RichTextLabel", true, false):
		copy += label.get_parsed_text() + "\n"
	return copy

func _select(ui: Node, id: String) -> void:
	var node := ui.sk_box.get_node("node_" + id) as TextureButton
	node.pressed.emit()
	await _layout()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1280, 720) if args.has("720") else Vector2i(1920, 1080)
	var starting := STATE.new_character("mage")
	starting.level = 8
	starting.unlock_skills()
	starting.skill_points = SKILLS.MOD_RANK - 1
	starting.save()
	BOOT.class_id = "mage"
	BOOT.new_game = true
	var lab := GAME.instantiate()
	root.add_child(lab)
	for frame in 12:
		await physics_frame
	var ui: Node = lab.game.ui
	var state = lab.game.state
	var key := InputEventKey.new()
	key.physical_keycode = KEY_K
	key.pressed = true
	root.push_input(key)
	await _layout()
	_check(ui.sk_panel.visible and ui.blocking(), "K opens the campaign Skills panel")
	if not ui.sk_panel.visible:
		quit(1)
		return
	var view := root.get_visible_rect()
	var panel_rect: Rect2 = ui.sk_panel.get_global_rect()
	_check(view.encloses(panel_rect) and ui.over_ui(panel_rect.get_center()), "Skills panel and input bounds fit the viewport")
	await _select(ui, "cinder_thread")
	var card: Node = ui.sk_detail.get_node("SkillDetailCard")
	var card_text := _labels(card)
	var spell: Dictionary = lab.game.skill_def("cinder_thread")
	var hit: Vector2i = lab.game.skill_damage_range(spell, "cinder_thread")
	_check("Fire" in card_text and "%s – %s" % [hit.x, hit.y] in card_text, "The Fire card shows the live combat damage range")
	_check("Mana Cost" in card_text and "Cooldown" in card_text, "The card shows mana and cooldown")
	_check(card.pointer.is_empty() and card.bezel.get_global_rect().position.y < card.panel.get_global_rect().position.y,
		"The embedded card uses the projecting icon and stays anchored in its pane")
	var scroller: ScrollContainer = ui.sk_detail_scroll
	var scrollbar := scroller.get_v_scroll_bar()
	_check(scrollbar.visible and scrollbar.max_value > scrollbar.page, "Rank and modifier controls can scroll into view")
	for i in SKILLS.MOD_RANK - 1:
		var rank_button: Button = ui.sk_detail.get_node("rank_up")
		_check(not rank_button.disabled, "Rank up is available with a point")
		rank_button.pressed.emit()
		await _layout()
	_check(state.rank("cinder_thread") == SKILLS.MOD_RANK and state.skill_points == 0, "Ranking up spends points and updates the skill")
	_check("Rank %d / %d" % [SKILLS.MOD_RANK, SKILLS.MAX_RANK] in _labels(ui.sk_detail.get_node("SkillDetailCard")),
		"The card reflects the new rank")
	var kindle: Button
	for child in ui.sk_detail.get_children():
		if child is Button and child.text.begins_with("Kindle"):
			kindle = child
			break
	_check(kindle != null and not kindle.disabled, "Kindle is available at the modifier rank")
	if kindle != null and not kindle.disabled:
		scroller.ensure_control_visible(kindle)
		await _layout()
		_check(scroller.scroll_vertical > 0, "The modifier is reachable by scrolling")
		kindle.pressed.emit()
		await _layout()
		_check(state.skill_mod("cinder_thread") == "kindle", "Selecting Kindle updates the live spell")
		_check("Burning" in _labels(ui.sk_detail.get_node("SkillDetailCard")), "Kindle adds the Burning detail")
	scroller.scroll_vertical = 0
	await _layout()
	var upgraded_card: Node = ui.sk_detail.get_node("SkillDetailCard")
	_check(scroller.get_global_rect().encloses(upgraded_card.panel.get_global_rect()),
		"The upgraded spell card fits in the pane before scrolling to modifiers")
	for arg in args:
		if arg.begins_with("--shot=") and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			_check(root.get_texture().get_image().save_jpg(arg.trim_prefix("--shot="), .87) == OK, "Captured the Skills panel")
	await _select(ui, "ashen_ward")
	_check("Damage\n" not in _labels(ui.sk_detail.get_node("SkillDetailCard")), "Ward omits a hit damage roll")
	await _select(ui, "winter_crown")
	_check(state.rank("winter_crown") == 0 and "Unlocks at level" in _labels(ui.sk_detail), "Locked skills retain their unlock requirement")
	_check(ui.sk_detail.get_node("rank_up").disabled and scroller.scroll_vertical == 0,
		"Locked skills cannot rank up and selection returns to the card")
	root.push_input(key)
	await _layout()
	_check(not ui.sk_panel.visible, "K closes the campaign Skills panel")
	print("CAMPAIGN SKILLS RESULT %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
