extends PanelContainer
## Shared Grimoire ability card using the live spell definition.
const TITLE_FONT := preload("res://assets/fonts/Cinzel.ttf")
const BODY_FONT := preload("res://assets/fonts/Lato-Regular.ttf")
const GOLD := Color("d4af73")
const TEXT := Color("f4ebdb")
const SCHOOL_COLORS := {
	"physical": Color("dec8a8"), "fire": Color("ff8245"),
	"frost": Color("8fe9ff"), "arcane": Color("c3a9ff"),
	"radiant": Color("ffe295")
}

var rank_reveal: Tween

func populate(skill: Dictionary, icon: Texture2D, cooldown: float, effects: String, requirements: String) -> void:
	name = "SpellTooltip"
	resized.connect(queue_redraw)
	add_theme_stylebox_override("panel", _frame(Color("100e0d"), Color("997341"), 20))
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	add_child(body)
	var bezel := PanelContainer.new()
	bezel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bezel.add_theme_stylebox_override("panel", _frame(Color("211811"), GOLD, 4))
	body.add_child(bezel)
	var tile := TextureRect.new()
	tile.texture = icon
	tile.custom_minimum_size = Vector2(82, 82)
	tile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tile.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bezel.add_child(tile)

	var title := _label(String(skill.name), 32, TEXT, TITLE_FONT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color", Color.BLACK)
	title.add_theme_constant_override("shadow_offset_y", 2)
	body.add_child(title)
	_center(body, "ACTIVE SKILL", GOLD)
	_divider(body)
	var school := String(skill.get("school", "physical"))
	_center(body, "%s   |   %s" % [school.capitalize(), String(skill.type).capitalize()], SCHOOL_COLORS.get(school, TEXT))
	_divider(body)
	body.add_child(_label(String(skill.desc), 19, TEXT))
	_divider(body)
	_stat(body, "Cooldown", "%.2f s" % cooldown)
	_stat(body, "Mana cost", "%d" % int(skill.mana))
	if float(skill.get("cast_time", 0.0)) > 0.0:
		_stat(body, "Cast time", "%.2f s" % float(skill.cast_time))
	if not effects.is_empty():
		_divider(body)
		body.add_child(_label(effects, 17, TEXT))
	_divider(body)
	body.add_child(_label(requirements, 16, GOLD))

func add_mastery_rank(node: Dictionary, rank: int) -> void:
	var body := get_child(0) as VBoxContainer
	var toggle := Button.new()
	toggle.text = "%s  ·  Rank %d / %d" % [node.name, rank, node.max_rank]
	toggle.toggle_mode = true
	toggle.add_theme_font_override("font", TITLE_FONT)
	toggle.add_theme_color_override("font_color", GOLD)
	body.add_child(toggle)

	var flyout := PanelContainer.new()
	flyout.hide()
	flyout.add_theme_stylebox_override("panel", _frame(Color("1b1510"), Color("624826"), 10))
	flyout.add_child(_label(String(node.desc), 17, TEXT))
	body.add_child(flyout)
	toggle.toggled.connect(func(expanded: bool) -> void:
		if rank_reveal != null and rank_reveal.is_valid():
			rank_reveal.kill()
		if not expanded:
			flyout.hide()
			return
		flyout.modulate.a = 0.0
		flyout.show()
		rank_reveal = flyout.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		rank_reveal.tween_property(flyout, "modulate:a", 1.0, 0.16)
	)

func _draw() -> void:
	var inset := Rect2(Vector2(5, 5), size - Vector2(10, 10))
	if not inset.has_area():
		return
	draw_rect(inset, Color("624826"), false, 1.0)
	for x in [0, 1]:
		for y in [0, 1]:
			var corner := Vector2(7.0 if x == 0 else size.x - 7.0, 7.0 if y == 0 else size.y - 7.0)
			var inward := Vector2(1.0 if x == 0 else -1.0, 1.0 if y == 0 else -1.0)
			var points := PackedVector2Array([corner + Vector2(0, 18) * inward, corner + Vector2(4, 6) * inward,
				corner + Vector2(6, 4) * inward, corner + Vector2(18, 0) * inward])
			draw_polyline(points, GOLD, 1.0, true)

func _frame(fill: Color, edge: Color, padding: int) -> StyleBoxFlat:
	var frame := StyleBoxFlat.new()
	frame.bg_color = fill
	frame.border_color = edge
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(7)
	frame.set_content_margin_all(padding)
	frame.shadow_color = Color(0, 0, 0, 0.7)
	frame.shadow_size = 4
	return frame

func _label(copy: String, font_size: int, tint: Color, font: Font = BODY_FONT) -> Label:
	var label := Label.new()
	label.text = copy
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	return label

func _center(body: VBoxContainer, copy: String, tint: Color) -> void:
	var label := _label(copy, 16, tint, TITLE_FONT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(label)

func _divider(body: VBoxContainer) -> void:
	var line := HBoxContainer.new()
	body.add_child(line)
	for side in 2:
		if side == 1:
			line.add_child(_label("◆", 11, GOLD))
		var rule := ColorRect.new()
		rule.color = Color("775a34")
		rule.custom_minimum_size.y = 1
		rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(rule)

func _stat(body: VBoxContainer, caption: String, value: String) -> void:
	var row := HBoxContainer.new()
	body.add_child(row)
	var label := _label(caption, 17, GOLD)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var amount := _label(value, 18, TEXT, TITLE_FONT)
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(amount)
