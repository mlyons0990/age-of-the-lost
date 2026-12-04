extends Control
## The campaign skill card, displayed above an action button or inside the Skills panel.

const TITLE := preload("res://assets/fonts/Cinzel.ttf")
const BODY := preload("res://assets/fonts/Lato-Regular.ttf")
const GOLD := Color("d6ae6b")
const DAMAGE_GOLD := Color("f7bd54")
const IVORY := Color("f3e9d6")
const TRIM := Color("826444")
const EDGE := Color("b79159")
const MAGIC_SCHOOLS := {"cinder_thread": "Fire", "glacial_stitch": "Frost",
	"arcane_fold": "Arcane", "ashen_ward": "Fire", "starfall_script": "Arcane", "winter_crown": "Frost"}
const HUES := {"Fire": Color("ff8f45"), "Frost": Color("a8e7ff"),
	"Arcane": Color("d8a3ff"), "Radiant": Color("ffd87e")}
const SHAPES := {"arc": "Strike   |   AoE", "line": "Line", "nova": "Nova   |   AoE",
	"ground": "Ground   |   AoE", "dash": "Dash", "blink": "Movement", "ward": "Ward", "buff": "Support"}

var panel: PanelContainer
var bezel: PanelContainer
var anchor: Rect2
var ui_scale: float
var pointer: PackedVector2Array
var damage_font: FontVariation

func configure(data: Dictionary, icon: Texture2D, class_id: String, hit: Vector2i, rank: int, cap: int,
		button_bounds: Rect2, viewport_size: Vector2) -> void:
	name = "ActionBarSkillTooltip"
	anchor = button_bounds
	ui_scale = clampf(viewport_size.y / 1080.0, .65, 1.4)
	_build(data, icon, class_id, hit, rank, cap, minf(viewport_size.x - 24.0, 402.0 * ui_scale))
	_place(viewport_size)

func configure_detail(data: Dictionary, icon: Texture2D, class_id: String, hit: Vector2i, rank: int,
		cap: int, width: float) -> void:
	name = "SkillDetailCard"
	ui_scale = .83
	_build(data, icon, class_id, hit, rank, cap, width, true)
	panel.minimum_size_changed.connect(_layout_detail)
	_layout_detail()

func _layout_detail() -> void:
	panel.reset_size()
	bezel.reset_size()
	panel.position = Vector2(0, ceilf(bezel.size.y * .5) + 4.0)
	bezel.position = Vector2((panel.size.x - bezel.size.x) * .5, 4.0)
	custom_minimum_size = Vector2(panel.size.x, panel.position.y + panel.size.y + 3.0)

static func deals_damage(data: Dictionary) -> bool:
	var shape: String = data.get("shape", "")
	return shape not in ["ward", "buff"] and (shape != "blink" or data.has("radius"))

func _build(data: Dictionary, icon: Texture2D, class_id: String, hit: Vector2i, rank: int,
		cap: int, width: float, compact := false) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size.x = width
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.set_content_margin_all(22.0 * ui_scale)
	frame.content_margin_top = (30.0 if compact else 45.0) * ui_scale
	if compact:
		frame.content_margin_bottom = 10.0 * ui_scale
	panel.add_theme_stylebox_override("panel", frame)
	panel.draw.connect(_draw_panel_trim)
	add_child(panel)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", roundi((2.5 if compact else 8.0) * ui_scale))
	panel.add_child(content)

	_add_text(content, str(data["name"]), TITLE, 30, IVORY, HORIZONTAL_ALIGNMENT_CENTER)
	_add_text(content, "ACTIVE SKILL", TITLE, 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_rule(content)
	var school := _school(data, class_id)
	_add_tags(content, school, SHAPES.get(data.get("shape"), "Skill"))
	_rule(content)
	_add_text(content, str(data.get("desc", "")), BODY, 16, IVORY)
	_rule(content)
	damage_font = FontVariation.new()
	damage_font.base_font = TITLE
	damage_font.variation_embolden = .65
	if hit != Vector2i.ZERO:
		_stat(content, "Damage", "%s – %s" % [hit.x, hit.y], DAMAGE_GOLD, damage_font)
	_stat(content, "Cooldown", "%.1f s" % float(data.get("cd", 0.0)), IVORY, BODY)
	_stat(content, "Mana Cost", "%d" % int(data.get("cost", 0)), IVORY, BODY)

	var effects := _effects(data, hit)
	if not effects.is_empty():
		_rule(content)
		for effect in effects:
			_add_effect(content, effect, school)
	_rule(content)
	var italic := FontVariation.new()
	italic.base_font = TITLE
	italic.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-.22, 1.0), Vector2.ZERO)
	_add_text(content, "Rank %d / %d" % [rank, cap], italic, 17, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)

	bezel = PanelContainer.new()
	bezel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rim := StyleBoxFlat.new()
	rim.set_border_width_all(2)
	rim.set_content_margin_all(5.0 * ui_scale)
	rim.bg_color = Color("241b12")
	rim.border_color = EDGE
	bezel.add_theme_stylebox_override("panel", rim)
	var tile := TextureRect.new()
	tile.texture = icon
	tile.custom_minimum_size = Vector2.ONE * (55.0 if compact else 67.0) * ui_scale
	tile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tile.stretch_mode = TextureRect.STRETCH_SCALE
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bezel.add_child(tile)
	add_child(bezel)

func _place(viewport_size: Vector2) -> void:
	panel.reset_size()
	bezel.reset_size()
	var tip := Vector2(anchor.get_center().x, anchor.position.y - 3.0 * ui_scale)
	var frame_y := tip.y - panel.size.y - 48.0 * ui_scale
	panel.position = Vector2(clampf(tip.x - panel.size.x * .5, 8.0, maxf(8.0, viewport_size.x - panel.size.x - 8.0)),
		maxf(frame_y, bezel.size.y * .5 + 8.0))
	bezel.position = panel.position + Vector2((panel.size.x - bezel.size.x) * .5, -bezel.size.y * .50)
	var base_y := panel.position.y + panel.size.y - 2.0
	var base_x := clampf(tip.x, panel.position.x + 22.0 * ui_scale, panel.position.x + panel.size.x - 22.0 * ui_scale)
	pointer = PackedVector2Array([Vector2(base_x - 13.0 * ui_scale, base_y), tip,
		Vector2(base_x + 13.0 * ui_scale, base_y)]) if tip.y > base_y else PackedVector2Array()
	queue_redraw()

func _draw() -> void:
	if anchor.has_area():
		draw_rect(anchor.grow(ui_scale), Color("e7a741"), false, maxf(1.0, 2.0 * ui_scale))
	if pointer.size() == 3:
		draw_colored_polygon(pointer, Color("17120e"))
		draw_polyline(pointer, EDGE, maxf(1.0, ui_scale), true)

func _draw_panel_trim() -> void:
	if panel.size.x <= 28.0 or panel.size.y <= 28.0:
		return
	var edge := Rect2(Vector2.ONE, panel.size - Vector2.ONE * 2.0)
	var cut := 12.0 * ui_scale
	panel.draw_colored_polygon(_chamfer(edge.grow(3.0 * ui_scale), cut), Color(0, 0, 0, .75))
	panel.draw_colored_polygon(_chamfer(edge, cut), Color("100e0d"))
	for rail in [[0.0, Color("976f45")], [2.4, Color("2b1d14")], [4.1, Color("c1955c")], [7.0, Color("5a3b25")]]:
		var inset_rect := edge.grow(-float(rail[0]) * ui_scale)
		var path := _chamfer(inset_rect, maxf(cut - float(rail[0]) * ui_scale, 3.0))
		path.append(path[0])
		panel.draw_polyline(path, rail[1], maxf(1.0, ui_scale), true)
	var inset := edge.grow(-7.0 * ui_scale)
	for x in [0, 1]:
		for y in [0, 1]:
			var corner := Vector2(inset.position.x if x == 0 else inset.end.x,
				inset.position.y if y == 0 else inset.end.y)
			var inward := Vector2(1.0 if x == 0 else -1.0, 1.0 if y == 0 else -1.0) * ui_scale
			var trim := PackedVector2Array([corner + Vector2(0, 16) * inward, corner + Vector2(4, 5) * inward,
				corner + Vector2(7, 6) * inward, corner + Vector2(5, 4) * inward, corner + Vector2(17, 0) * inward])
			panel.draw_polyline(trim, EDGE, maxf(1.0, ui_scale), true)
	_diamond(panel, Vector2(panel.size.x * .5, edge.end.y - 3.0 * ui_scale), 6.0 * ui_scale)

static func _chamfer(bounds: Rect2, cut: float) -> PackedVector2Array:
	var p := bounds.position
	var e := bounds.end
	return PackedVector2Array([Vector2(p.x + cut, p.y), Vector2(e.x - cut, p.y),
		Vector2(e.x, p.y + cut), Vector2(e.x, e.y - cut), Vector2(e.x - cut, e.y),
		Vector2(p.x + cut, e.y), Vector2(p.x, e.y - cut), Vector2(p.x, p.y + cut)])

static func _diamond(canvas: Control, at: Vector2, radius: float) -> void:
	var points := PackedVector2Array([at + Vector2.LEFT * radius, at + Vector2.UP * radius,
		at + Vector2.RIGHT * radius, at + Vector2.DOWN * radius])
	canvas.draw_colored_polygon(points, Color("583921"))
	points.append(points[0])
	canvas.draw_polyline(points, EDGE, 1.0, true)
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2.LEFT * radius * .55,
		at + Vector2.UP * radius * .55, at, at + Vector2.DOWN * radius * .25]), GOLD)

func _add_text(parent: Control, copy: String, font: Font, size: int, tint: Color,
		alignment := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var label := Label.new()
	label.text = copy
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = alignment
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", maxi(10, roundi(float(size) * ui_scale)))
	label.add_theme_color_override("font_color", tint)
	parent.add_child(label)

func _rule(parent: Control) -> void:
	var rule := Control.new()
	rule.custom_minimum_size.y = 9.0 * ui_scale
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.draw.connect(func():
		var center := rule.size * .5
		var crest := 5.0 * ui_scale
		var fade := Color(TRIM, 0.0)
		var bar := PackedVector2Array([Vector2(0, center.y), center - Vector2(crest, ui_scale),
			center + Vector2(crest, -ui_scale), Vector2(rule.size.x, center.y),
			center + Vector2(crest, ui_scale), center + Vector2(-crest, ui_scale)])
		rule.draw_polygon(bar, PackedColorArray([fade, GOLD, GOLD, fade, TRIM, TRIM]))
		_diamond(rule, center, crest)
	)
	parent.add_child(rule)

func _stat(parent: Control, caption: String, value: String, tint: Color, value_font: Font) -> void:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", roundi(7.0 * ui_scale))
	parent.add_child(row)
	_add_text(row, caption + ":", BODY, 16, GOLD)
	_add_text(row, value, value_font, 16, tint)
	for child in row.get_children():
		(child as Label).autowrap_mode = TextServer.AUTOWRAP_OFF
	if caption == "Damage":
		var amount := row.get_child(1) as Label
		amount.add_theme_color_override("font_shadow_color", Color("4d210e"))
		amount.add_theme_constant_override("shadow_offset_y", 2)

func _add_tags(parent: Control, school: String, shape: String) -> void:
	var tags := HBoxContainer.new()
	tags.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tags.alignment = BoxContainer.ALIGNMENT_CENTER
	tags.add_theme_constant_override("separation", roundi(8.0 * ui_scale))
	parent.add_child(tags)
	_add_text(tags, school, BODY, 17, HUES.get(school, IVORY))
	for tag in shape.split("|"):
		_add_text(tags, "|", BODY, 16, TRIM)
		_add_text(tags, tag.strip_edges(), BODY, 17, IVORY)
	for label in tags.get_children():
		(label as Label).autowrap_mode = TextServer.AUTOWRAP_OFF

func _add_effect(parent: Control, copy: String, school: String) -> void:
	var effect := RichTextLabel.new()
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.fit_content = true
	effect.scroll_active = false
	effect.add_theme_font_override("normal_font", BODY)
	effect.add_theme_font_size_override("normal_font_size", maxi(10, roundi(15.0 * ui_scale)))
	effect.add_theme_color_override("default_color", IVORY)
	var parts := copy.split(": ", true, 1)
	var effect_school: String = {"Burning": "Fire", "Slow": "Frost", "Healing": "Radiant"}.get(parts[0], school)
	effect.push_color(HUES.get(effect_school, GOLD))
	effect.add_text("◇  " + parts[0] + ": ")
	effect.pop()
	var percent := parts[1].find("%")
	if percent < 0:
		effect.add_text(parts[1])
	else:
		var start := percent
		while start > 0 and parts[1][start - 1].is_valid_int():
			start -= 1
		effect.add_text(parts[1].substr(0, start))
		effect.push_color(DAMAGE_GOLD)
		effect.add_text(parts[1].substr(start, percent - start + 1))
		effect.pop()
		effect.add_text(parts[1].substr(percent + 1))
	parent.add_child(effect)

static func _school(data: Dictionary, class_id: String) -> String:
	if data.get("lorecast", false):
		return "Lorecast"
	if class_id == "mage":
		return MAGIC_SCHOOLS.get(data["id"], "Arcane")
	return "Radiant" if class_id == "cleric" else "Physical"

static func _effects(data: Dictionary, hit: Vector2i) -> Array[String]:
	var result: Array[String] = []
	var burn := float(data.get("burn", 0.0))
	if burn > 0.0 and hit != Vector2i.ZERO:
		result.append("Burning: deals %d%% of the hit as additional damage over time." % roundi(burn * 100.0))
	var ward := float(data.get("ward", 0.0))
	if ward > 0.0:
		result.append("Ward: absorbs damage equal to %d%% of maximum life." % roundi(ward * 100.0))
	var heal := float(data.get("heal", 0.0))
	if heal > 0.0:
		result.append("Healing: restores %d%% of maximum life." % roundi(heal * 100.0))
	var slow := float(data.get("slow", 0.0))
	if slow > 0.0:
		result.append("Slow: reduces enemy movement by %d%%." % roundi(slow * 100.0))
	return result
