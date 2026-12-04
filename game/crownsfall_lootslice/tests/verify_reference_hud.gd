extends SceneTree
## Isolated Crownsfall HUD layout test. Pass 720 or 1080 and optionally --shot=/path.jpg.
const STATE := preload("res://scripts/game/game_state.gd")
const BOOT := preload("res://scripts/game/game_boot.gd")
const GAME := preload("res://scenes/game.tscn")
const CARD := preload("res://scripts/three_d/action_bar_skill_tooltip.gd")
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
	starting.bar[0] = "cinder_thread"
	starting.bar[5] = "glacial_stitch"
	starting.skill_points = 2
	starting.rank_up("cinder_thread")
	starting.rank_up("cinder_thread")
	starting.choose_mod("cinder_thread", "kindle")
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
	_check(hud.left_piece.texture.resource_path.ends_with("/reference/corner_left.png")
		and hud.right_piece.texture.resource_path.ends_with("/reference/corner_right.png"),
		"The campaign uses the Warrior and Mage globe art")
	_check(is_equal_approx(hud.orb_l.z, hud.orb_r.z)
		and is_equal_approx(hud.hp_shade.size.x, hud.hp_shade.size.y)
		and hud.hp_shade.size.is_equal_approx(hud.mp_shade.size),
		"Both glass openings share the same circular display diameter")
	_check(_has_clean_corners(hud.left_piece.texture) and _has_clean_corners(hud.right_piece.texture),
		"Both globe sprites have a transparent matte")
	_check(_statues_cover_screen_edges(hud, bounds), "Visible globe artwork touches the sides and bottom")
	_check(hud.potion_icons[0].texture.resource_path.ends_with("/reference/flask_health.png")
		and hud.potion_icons[4].texture.resource_path.ends_with("/reference/flask_mana.png"),
		"The potion belt loads the tall ruby and cobalt flasks")
	_check(hud.skill_loadout.size() == 8 and hud.mouse_skill_buttons.size() == 3, "All eight skill assignments remain available")
	_check(bounds.encloses(hud.hp_label.get_global_rect()) and bounds.encloses(hud.mp_label.get_global_rect()),
		"Both framed value plates fit the viewport")
	_check(hud.strip_rect.position.x >= hud.orb_l.x + hud.orb_l.z
		and hud.strip_rect.end.x <= hud.orb_r.x - hud.orb_r.z
		and hud.xp_rect.position.x < hud.potion_slots[0].rect.position.x
		and hud.xp_rect.end.x > hud.bar_slots[4].rect.end.x,
		"The XP rail joins both bars and its backing stops before the globe glass")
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
	await _capture(args, "--drained-shot=", "Captured the partially drained globes")
	_check(hud._group_number(3420) == "3,420" and hud._group_number(1280) == "1,280",
		"Value plates use the reference thousands grouping")
	lab.player.hp = lab.player.max_hp
	lab.player.mana = lab.player.max_mana
	lab.game.state.xp = int(lab.game.state.xp_need() * .62)
	await _verify_hover(hud, lab, bounds)
	await _capture(args, "--shot=", "Captured live Crownsfall HUD")
	var old_channel_end: float = hud.strip_rect.end.x
	var old_loadout: Array = hud.skill_loadout.duplicate()
	root.size = Vector2i(1440, 720)
	for frame in 4:
		await process_frame
	var resized := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	_check(not is_equal_approx(bounds.size.x, resized.size.x) and _statues_cover_screen_edges(hud, resized)
		and not is_equal_approx(hud.strip_rect.end.x, old_channel_end)
		and hud.xp_rect.end.x > hud.bar_slots[4].rect.end.x
		and hud.bar_slots.size() == 5 and hud.skill_loadout == old_loadout,
		"Changing aspect ratio keeps the HUD against the edges and preserves the loadout")
	print("REFERENCE HUD: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _capture(args: PackedStringArray, flag: String, label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for arg in args:
		if arg.begins_with(flag):
			await process_frame
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			_check(image.save_jpg(arg.trim_prefix(flag), .88) == OK, label)

func _has_clean_corners(texture: Texture2D) -> bool:
	var image := texture.get_image()
	var last := image.get_size() - Vector2i.ONE
	for at in [Vector2i.ZERO, Vector2i(last.x, 0), Vector2i(0, last.y), last]:
		if image.get_pixelv(at).a > .02:
			return false
	return true

func _statues_cover_screen_edges(hud: Node, bounds: Rect2) -> bool:
	for side in ["left", "right"]:
		var piece: TextureRect = hud.left_piece if side == "left" else hud.right_piece
		var rectangle := piece.get_global_rect()
		var edge: Array = hud.meta_cache[side]["edge_inset"]
		var scale_factor := rectangle.size.x / float(piece.texture.get_width())
		var outer := (rectangle.position.x + float(edge[0]) * scale_factor if side == "left"
			else rectangle.end.x - float(edge[0]) * scale_factor)
		var expected := bounds.position.x if side == "left" else bounds.end.x
		var overlap := expected - outer if side == "left" else outer - expected
		if overlap <= 0.5 or absf(rectangle.end.y - float(edge[1]) * scale_factor - bounds.end.y) > .5:
			return false
		# The edge must intersect statue pixels down the lower part of the sprite.
		var source := piece.texture.get_image()
		var screen_x := expected + .5 if side == "left" else expected - .5
		var src_x := floori((screen_x - rectangle.position.x) / scale_factor)
		for fraction in [.60, .70, .80, .90]:
			if source.get_pixel(src_x, roundi(source.get_height() * fraction)).a < .5:
				return false
	return true

func _verify_hover(hud: Node, lab: Node, bounds: Rect2) -> void:
	var well := hud.skill_icons[0].get_parent() as Button
	well.mouse_entered.emit()
	await process_frame
	await process_frame
	var tip = hud.skill_tooltip
	_check(is_instance_valid(tip), "A skill well opens the campaign tooltip")
	if not is_instance_valid(tip):
		return
	var labels: Array = tip.find_children("*", "Label", true, false)
	var texts: Array = labels.map(func(label): return label.text)
	texts.append_array(tip.find_children("*", "RichTextLabel", true, false).map(func(label): return label.get_parsed_text()))
	var definition: Dictionary = lab.game.skill_def("cinder_thread")
	var hits: Vector2i = lab.game.skill_damage_range(definition, "cinder_thread")
	_check("Cinder Thread" in texts and "ACTIVE SKILL" in texts
		and "Rank 3 / 5" in texts and "%s – %s" % [hits.x, hits.y] in texts,
		"The card uses the active spell, hit range and actual saved rank")
	_check(texts.any(func(copy): return "60%" in copy), "The card includes the equipped Kindle modifier")
	var heading := labels[0] as Label if not labels.is_empty() else null
	_check(heading != null and heading.get_theme_font("font") == CARD.TITLE and hud.hp_label.get_theme_font("font") == CARD.TITLE,
		"The card title and resource plate use Cinzel")
	var fire_colored := labels.any(func(label):
		return label.text == "Fire" and label.get_theme_color("font_color") == CARD.HUES["Fire"])
	var damage_colored := labels.any(func(label):
		return label.text == "%s – %s" % [hits.x, hits.y] and label.get_theme_color("font_color") == CARD.DAMAGE_GOLD)
	_check(fire_colored and damage_colored, "The element label and damage run use their distinct palettes")
	var tags := labels.filter(func(label): return label.text in ["Fire", "Line", "|"])
	_check(tags.size() == 3 and tags.all(func(label): return label.get_line_count() == 1),
		"The school, separator and shape stay on one horizontal row")
	_check(bounds.encloses(tip.panel.get_global_rect()) and bounds.encloses(tip.bezel.get_global_rect())
		and tip.panel.get_global_rect().end.y <= well.position.y,
		"The framed card and projecting icon fit above the action bar")
	_check(not tip.panel.get_global_rect().intersects(hud.mp_label.get_global_rect()),
		"The tooltip leaves the neighboring mana value legible")
	_check(tip.pointer.size() == 3 and is_equal_approx(tip.pointer[1].x, well.get_global_rect().get_center().x),
		"The downward pointer aligns to the hovered skill tile")
	well.mouse_exited.emit()
	_check(hud.skill_tooltip == null, "Leaving the tile hides the card")
	var ward_index: int = hud.skill_loadout.find("ashen_ward")
	var ward_button := hud.skill_icons[ward_index].get_parent() as Button
	ward_button.mouse_entered.emit()
	await process_frame
	await process_frame
	var ward_tip = hud.skill_tooltip
	var ward_text: Array = [] if not is_instance_valid(ward_tip) else ward_tip.find_children("*", "Label", true, false).map(func(label): return label.text)
	_check("Ashen Ward" in ward_text and "Damage:" not in ward_text, "Support tooltip omits an ordinary damage roll")
	hud.toggle_bind_menu()
	_check(hud.skill_tooltip == null, "Opening bindings dismisses the card")
	hud.toggle_bind_menu()
	well.mouse_entered.emit()
	await process_frame
	await process_frame
