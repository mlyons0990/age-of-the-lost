extends SceneTree
## Test the portrait-free Character screen and hover-only Skills views against the hydrated campaign.
const BOOT := preload("res://scripts/game/game_boot.gd")
const GAME := preload("res://scenes/game.tscn")
const STATE := preload("res://scripts/game/game_state.gd")
const SKILLS := preload("res://scripts/game/skills.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print(("PASS " if ok else "FAIL ") + detail)

func _frames() -> void:
	for frame in 4:
		await process_frame

func _texts(node: Node) -> String:
	if not is_instance_valid(node):
		return ""
	var result: PackedStringArray = []
	for label in node.find_children("*", "Label", true, false):
		result.append(label.text)
	for label in node.find_children("*", "RichTextLabel", true, false):
		result.append(label.get_parsed_text())
	return "\n".join(result)

func _button(node: Node, text: String) -> Button:
	for child in node.find_children("*", "Button", true, false):
		if child.text.begins_with(text):
			return child
	return null

func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)

func _pointer(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	root.push_input(motion, true)

func _capture(flag: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with(flag):
			await RenderingServer.frame_post_draw
			_check(root.get_texture().get_image().save_jpg(arg.trim_prefix(flag), .86) == OK, "Captured " + flag)

func _run() -> void:
	var starting := STATE.new_character("mage")
	starting.level = 8
	starting.unlock_skills()
	starting.skill_points = 3
	starting.xp = 60
	starting.save()
	BOOT.class_id = "mage"
	BOOT.new_game = true
	var lab := GAME.instantiate()
	root.add_child(lab)
	for frame in 12:
		await physics_frame
	var ui: Node = lab.game.ui
	var view := root.get_visible_rect()
	_key(KEY_C)
	await _frames()
	_check(ui.char_win.visible and view.encloses(ui.char_win.get_global_rect()), "C opens a fully visible Character screen")
	_check(ui.char_page.find_children("*", "TextureRect", true, false).is_empty(), "Character contains no portraits or skill imagery")
	var stats := _texts(ui.char_page)
	_check("Level 8 Mage" in stats and "Experience" in stats and "Strength" in stats and "Critical chance" in stats,
		"Character shows the live level, experience, attributes and offensive stats")
	_button(ui.char_page, "Defence").pressed.emit()
	await _frames()
	_check("Damage reduction" in _texts(ui.char_page), "Defence shows damage reduction")
	_button(ui.char_page, "Journey").pressed.emit()
	await _frames()
	_check("Quests completed" in _texts(ui.char_page), "Journey shows quest stats")
	_button(ui.char_page, "Offense").pressed.emit()
	_key(KEY_I)
	await _frames()
	_check(ui.inv.visible and ui.char_win.visible and not ui.inv.get_global_rect().intersects(ui.char_win.get_global_rect()),
		"Inventory opens independently beside Character")
	await _capture("--character=")
	_key(KEY_K)
	await _frames()
	_check(ui.sk_panel.visible and view.encloses(ui.sk_panel.get_global_rect()), "K opens a fully visible Skills panel")
	_check(ui.skill_hover == null and ui.sk_mode == "spellbook", "Spellbook opens with no tooltip")
	var cinder := ui.sk_box.find_child("spell_cinder_thread", true, false) as BaseButton
	_pointer(cinder.get_global_rect().get_center())
	await _frames()
	var card: Node = ui.skill_hover
	var hit: Vector2i = lab.game.skill_damage_range(lab.game.skill_def("cinder_thread"), "cinder_thread")
	_check("Cinder Thread" in _texts(card) and "%s – %s" % [hit.x, hit.y] in _texts(card),
		"Spellbook mouse hover shows the spell's live combat damage")
	_check(is_instance_valid(card) and view.encloses(card.panel.get_global_rect()) and view.encloses(card.bezel.get_global_rect()),
		"The hover card stays inside the viewport")
	await _capture("--spellbook=")
	_pointer(Vector2(20, 20))
	await _frames()
	_check(ui.skill_hover == null, "Moving off the spell dismisses its tooltip")
	_button(ui.sk_tabs, "Talent Tree").pressed.emit()
	await _frames()
	_check(ui.skill_hover == null and ui.sk_mode == "talents", "Talent Tree opens without a tooltip")
	var node := ui.sk_box.get_node("node_cinder_thread") as BaseButton
	node.pressed.emit()
	await _frames()
	_check(ui.skill_hover == null, "Selecting a talent without hovering leaves the tooltip closed")
	for i in 2:
		var rank_button: Button = ui.sk_detail.get_node("rank_up")
		_check(not rank_button.disabled, "A point can still be spent on a learned spell")
		rank_button.pressed.emit()
		await _frames()
	var kindle := _button(ui.sk_detail, "Kindle")
	_check(kindle != null and not kindle.disabled, "Kindle unlocks at the modifier rank")
	if not kindle.disabled:
		kindle.pressed.emit()
		await _frames()
	node = ui.sk_box.get_node("node_cinder_thread") as BaseButton
	_pointer(node.get_global_rect().get_center())
	await _frames()
	_check("Rank 3 / 5" in _texts(ui.skill_hover) and "Burning" in _texts(ui.skill_hover),
		"Talent hover reflects the purchased rank and active modifier")
	await _capture("--talents=")
	var locked := ui.sk_box.get_node("node_winter_crown") as BaseButton
	_pointer(locked.get_global_rect().get_center())
	await _frames()
	_check("Winter Crown" in _texts(ui.skill_hover) and "Rank 0 / 5" in _texts(ui.skill_hover),
		"An unlearned talent remains inspectable")
	_key(KEY_K)
	await _frames()
	_check(not ui.sk_panel.visible and ui.skill_hover == null, "Closing Skills dismisses the hover tooltip")
	print("CAMPAIGN CHARACTER AND SKILLS %d checks, %d failures" % [checks, failures])
	lab.queue_free()
	await process_frame
	quit(1 if failures else 0)
