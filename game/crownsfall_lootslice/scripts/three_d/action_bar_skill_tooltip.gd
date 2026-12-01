extends Control
## The in-campaign hover card. The anchor is the live action button in viewport coordinates.

const TITLE := preload("res://assets/fonts/Cinzel.ttf")
const BODY := preload("res://assets/fonts/Lato-Regular.ttf")
const GOLD := Color("d6ae6b")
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

func configure(data: Dictionary, icon: Texture2D, class_id: String, hit: Vector2i, rank: int, cap: int,
		button_bounds: Rect2, viewport_size: Vector2) -> void:
	name = "ActionBarSkillTooltip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor = button_bounds
	ui_scale = clampf(viewport_size.y / 1080.0, .65, 1.4)
	panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size.x = minf(viewport_size.x - 24.0, 402.0 * ui_scale)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("100e0d")
	frame.border_color = EDGE
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(roundi(7 * ui_scale))
	frame.set_content_margin_all(22.0 * ui_scale)
	frame.content_margin_top = 45.0 * ui_scale
	frame.shadow_color = Color(0, 0, 0, .8)
	frame.shadow_size = roundi(5.0 * ui_scale)
	panel.add_theme_stylebox_override("panel", frame)
	panel.draw.connect(_draw_panel_trim)
	add_child(panel)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", roundi(8.0 * ui_scale))
	panel.add_child(content)

	_add_text(content, str(data["name"]), TITLE, 30, IVORY, HORIZONTAL_ALIGNMENT_CENTER)
	_add_text(content, "ACTIVE SKILL", TITLE, 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_rule(content)
	var school := _school(data, class_id)
	var descriptor := "%s   |   %s" % [school, SHAPES.get(data.get("shape"), "Skill")]
	_add_text(content, descriptor, BODY, 17, HUES.get(school, IVORY), HORIZONTAL_ALIGNMENT_CENTER)
	_rule(content)
	_add_text(content, str(data.get("desc", "")), BODY, 16, IVORY)
	_rule(content)
	if hit != Vector2i.ZERO:
		_stat(content, "Damage", "%s – %s" % [hit.x, hit.y], GOLD, TITLE)
	_stat(content, "Cooldown", "%.1f s" % float(data.get("cd", 0.0)), IVORY, BODY)
	_stat(content, "Mana Cost", "%d" % int(data.get("cost", 0)), IVORY, BODY)

	var effects := _effects(data, hit)
	if not effects.is_empty():
		_rule(content)
		for effect in effects:
			_add_effect(content, effect)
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
	tile.custom_minimum_size = Vector2.ONE * 67.0 * ui_scale
	tile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tile.stretch_mode = TextureRect.STRETCH_SCALE
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bezel.add_child(tile)
	add_child(bezel)
	_place(viewport_size)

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
	var margin := Vector2.ONE * 5.0 * ui_scale
	var inset := Rect2(margin, panel.size - margin * 2.0)
	if not inset.has_area():
		return
	panel.draw_rect(inset, Color("513924"), false, 1.0)
	for x in [0, 1]:
		for y in [0, 1]:
			var corner := Vector2(inset.position.x if x == 0 else inset.end.x,
				inset.position.y if y == 0 else inset.end.y)
			var inward := Vector2(1.0 if x == 0 else -1.0, 1.0 if y == 0 else -1.0) * ui_scale
			var trim := PackedVector2Array([corner + Vector2(0, 16) * inward, corner + Vector2(4, 5) * inward,
				corner + Vector2(6, 3) * inward, corner + Vector2(16, 0) * inward])
			panel.draw_polyline(trim, EDGE, maxf(1.0, ui_scale), true)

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
		rule.draw_line(Vector2(0, center.y), Vector2(rule.size.x, center.y), TRIM, 1.0, true)
		var diamond := PackedVector2Array([Vector2(-4,0), Vector2(0,-4), Vector2(4,0), Vector2(0,4)])
		for i in diamond.size():
			diamond[i] = center + diamond[i] * ui_scale
		rule.draw_colored_polygon(diamond, GOLD)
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

func _add_effect(parent: Control, copy: String) -> void:
	var effect := RichTextLabel.new()
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.fit_content = true
	effect.scroll_active = false
	effect.add_theme_font_override("normal_font", BODY)
	effect.add_theme_font_size_override("normal_font_size", maxi(10, roundi(15.0 * ui_scale)))
	effect.add_theme_color_override("default_color", IVORY)
	var parts := copy.split(": ", true, 1)
	effect.push_color(HUES["Fire"] if parts[0] == "Burning" else GOLD)
	effect.add_text("◇  " + parts[0] + ": ")
	effect.pop()
	effect.add_text(parts[1])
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
