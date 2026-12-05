extends RefCounted
## The painted AOTL UI kit (assets/ui/kit, cut by tools/cut_ui_kit.py from the 2026-11-27 Higgsfield set that
## matches the HUD's bronze filigree): frames, buttons, slots, cells, tabs, sliders, checkboxes, skill-tree pieces.
## Every game screen (title, inventory / character, skills, options, shop, dialogue, death, epilogue, tooltips) is
## built from these helpers so the whole UI reads as one set.
const DIR := "res://assets/ui/kit/"
## Owner 12-03: the approved dark palette. Dark iron panels, thin gold hairlines and small corner diamonds replace the
## heavy bronze filigree frames ("borders too large and bright"), matching the approved HUD tooltip card.
const GOLD := Color("d4b06a")
const GOLD_DIM := Color("7d6338")
const GOLD_LINE := Color(0.62, 0.49, 0.27, 0.85)
const IRON := Color(0.068, 0.064, 0.060, 0.97)
const IRON_HI := Color(0.11, 0.10, 0.092, 0.98)
const IRON_EDGE := Color(0.20, 0.185, 0.17)
const IVORY := Color("e8dfca")
const MUTED := Color("9a8c74")
const BORDER := 8.0                  # frame thickness of every window
const HEADER := 44.0                 # window title strip
## Content sizes of the whole windows (unchanged from the painted kit so the layouts inside keep working).
const TALL_INNER := Rect2(0, 0, 601, 708)
const TALL_SMALL_INNER := Rect2(0, 0, 417, 467)
const WIDE_INNER := Rect2(0, 0, 1281, 404)

static var _tex := {}

static func tex(name: String) -> Texture2D:
	if not _tex.has(name): _tex[name] = load(DIR + name + ".png")
	return _tex[name]

static func fonts() -> Array:
	return [load("res://assets/fonts/Cinzel.ttf"), load("res://assets/fonts/Lato-Regular.ttf")]

static func flat(bg: Color, border: Color, bw := 1, pad := Vector4(10, 6, 10, 6), radius := 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad.x; sb.content_margin_top = pad.y
	sb.content_margin_right = pad.z; sb.content_margin_bottom = pad.w
	sb.anti_aliasing = true
	return sb

## Kit names still used by screens map to the flat iron styles; other names stay 9-slice kit art.
static func box(name: String, margin: Vector4, content := Vector4(-1, -1, -1, -1), tile := true) -> StyleBox:
	var c := margin if content.x < 0 else content
	var pad := Vector4(minf(c.x, 16), minf(c.y, 8), minf(c.z, 16), minf(c.w, 8))
	match name:
		"choice": return flat(IRON_HI, IRON_EDGE.lightened(0.15), 1, pad)
		"choice_on": return flat(Color(0.16, 0.13, 0.08, 0.98), GOLD, 1, pad)
		"button_pressed": return flat(Color(0.04, 0.038, 0.035, 0.98), IRON_EDGE.lightened(0.1), 1, pad)
		"button_hover": return flat(IRON_HI, GOLD, 1, pad)
		"button_normal": return flat(IRON_HI, GOLD_DIM, 1, pad)
	var sb := StyleBoxTexture.new()
	sb.texture = tex(name)
	sb.texture_margin_left = margin.x; sb.texture_margin_top = margin.y
	sb.texture_margin_right = margin.z; sb.texture_margin_bottom = margin.w
	if tile:
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.content_margin_left = c.x; sb.content_margin_top = c.y
	sb.content_margin_right = c.z; sb.content_margin_bottom = c.w
	return sb

## Frame for panels of any size (dialogue, shop, death, epilogue, options pages): iron with a gold hairline.
static func panel_box(pad := 22.0) -> StyleBoxFlat:
	var sb := flat(IRON, GOLD_LINE, 1, Vector4(18 + pad, 14 + pad, 18 + pad, 14 + pad))
	sb.shadow_color = Color(0, 0, 0, 0.55); sb.shadow_size = 10
	return sb

static func tooltip_box() -> StyleBoxFlat:
	return flat(Color(0.03, 0.028, 0.026, 0.95), GOLD_LINE, 1, Vector4(14, 10, 14, 10))

static func button_boxes() -> Dictionary:
	return {"normal": box("button_normal", Vector4.ZERO, Vector4(14, 4, 14, 4)), "hover": box("button_hover", Vector4.ZERO, Vector4(14, 4, 14, 4)),
		"pressed": box("button_pressed", Vector4.ZERO, Vector4(14, 4, 14, 4)), "disabled": flat(Color(0.05, 0.048, 0.045, 0.9), Color(0.16, 0.15, 0.14), 1, Vector4(14, 4, 14, 4))}

## Small gold diamonds on the corners of a rect (the approved card's accent).
static func draw_corners(ci: CanvasItem, r: Rect2, col := GOLD, s := 4.0) -> void:
	for p in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s), p + Vector2(s, 0), p + Vector2(0, s), p + Vector2(-s, 0)]), col)

## A thin gold rule with a centre diamond.
static func draw_rule(ci: CanvasItem, a: Vector2, b: Vector2, col := GOLD_LINE) -> void:
	ci.draw_line(a, b, col, 1.0)
	var m := (a + b) * 0.5
	ci.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -3.5), m + Vector2(3.5, 0), m + Vector2(0, 3.5), m + Vector2(-3.5, 0)]), GOLD)

## A button: dark iron plate with a dim gold hairline, bright gold on hover.
static func button(text: String, w := 300.0, h := 52.0, size := 19) -> Button:
	var f := fonts()
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, minf(h, 40.0))
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", f[0])
	b.add_theme_font_size_override("font_size", mini(size, 17))
	b.add_theme_color_override("font_color", IVORY)
	b.add_theme_color_override("font_hover_color", Color("ffe2a0"))
	b.add_theme_color_override("font_pressed_color", Color("ffe2a0"))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.43, 0.4))
	var bx := button_boxes()
	for st in bx: b.add_theme_stylebox_override(st, bx[st])
	b.add_theme_stylebox_override("hover_pressed", bx["pressed"])
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

## Round kit icon buttons; "close" is a small drawn gold cross on iron.
static func icon_button(name: String, sz := 40.0) -> TextureButton:
	var b := TextureButton.new()
	if name == "close":
		b.texture_normal = _close_tex()
		sz = minf(sz, 26.0)
	else:
		b.texture_normal = tex(name)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = Vector2(sz, sz)
	b.size = Vector2(sz, sz)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_entered.connect(func(): b.modulate = Color(1.4, 1.3, 1.1))
	b.mouse_exited.connect(func(): b.modulate = Color.WHITE)
	return b

static func _close_tex() -> Texture2D:
	if _tex.has("_close"): return _tex["_close"]
	var n := 52
	var im := Image.create(n, n, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	for y in n:
		for x in n:
			var u := Vector2(x + 0.5, y + 0.5) - Vector2(n, n) * 0.5
			var edge := maxf(absf(u.x), absf(u.y))
			if edge > n * 0.5 - 1.0: im.set_pixel(x, y, GOLD_DIM)
			elif edge > n * 0.5 - 3.0: im.set_pixel(x, y, Color(0.05, 0.047, 0.044))
			else:
				var dd := minf(absf(u.x - u.y), absf(u.x + u.y)) / sqrt(2.0)
				var on := dd < 1.9 and edge < n * 0.27
				im.set_pixel(x, y, GOLD if on else Color(0.08, 0.075, 0.07))
	_tex["_close"] = ImageTexture.create_from_image(im)
	return _tex["_close"]

## A tab: iron with a hairline; the selected one is gold-edged with gold text.
static func tab(text: String, on: bool, w := 170.0) -> Button:
	var f := fonts()
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, 34)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", f[0])
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", GOLD if on else MUTED)
	b.add_theme_color_override("font_hover_color", Color("ffe2a0"))
	var sb := flat(Color(0.15, 0.125, 0.08, 0.98) if on else IRON_HI, GOLD if on else IRON_EDGE.lightened(0.1), 1, Vector4(12, 2, 12, 2))
	for st in ["normal", "hover", "pressed", "hover_pressed"]: b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

## Slider styled with the kit track and gem knob.
static func slider(w := 300.0) -> HSlider:
	var s := HSlider.new()
	s.custom_minimum_size = Vector2(w, 32)
	s.focus_mode = Control.FOCUS_NONE
	var track := box("slider_track", Vector4(14, 8, 14, 8), Vector4(0, 6, 0, 6), false)
	s.add_theme_stylebox_override("slider", track)
	var fill := StyleBoxFlat.new(); fill.bg_color = Color(0.85, 0.66, 0.3, 0.75)
	fill.content_margin_top = 4; fill.content_margin_bottom = 4
	fill.set_corner_radius_all(3)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob := _scaled(tex("slider_knob"), 30)
	s.add_theme_icon_override("grabber", knob)
	s.add_theme_icon_override("grabber_highlight", knob)
	return s

static func checkbox(text: String) -> CheckBox:
	var f := fonts()
	var c := CheckBox.new()
	c.text = text
	c.focus_mode = Control.FOCUS_NONE
	c.add_theme_font_override("font", f[1])
	c.add_theme_font_size_override("font_size", 18)
	c.add_theme_color_override("font_color", IVORY)
	c.add_theme_color_override("font_hover_color", Color("ffe7a8"))
	c.add_theme_color_override("font_pressed_color", IVORY)
	c.add_theme_icon_override("unchecked", _scaled(tex("check_off"), 30))
	c.add_theme_icon_override("checked", _scaled(tex("check_on"), 30))
	c.add_theme_constant_override("h_separation", 12)
	for st in ["normal", "hover", "pressed", "hover_pressed", "focus"]: c.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	return c

static func _scaled(t: Texture2D, px: int) -> Texture2D:
	var key := "%s@%d" % [t.resource_path, px]
	if _tex.has(key): return _tex[key]
	var im := t.get_image()
	im.resize(px, int(round(px * float(im.get_height()) / im.get_width())), Image.INTERPOLATE_LANCZOS)
	var out := ImageTexture.create_from_image(im)
	_tex[key] = out
	return out

## A window title: Cinzel caps in gold between two thin rules (replaces the bronze plaque).
static func plaque(text: String, w := 345.0, size := 24) -> Control:
	var f := fonts()
	var p := Control.new()
	p.custom_minimum_size = Vector2(w, 36)
	p.size = p.custom_minimum_size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.text = text.to_upper()
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", f[0])
	l.add_theme_font_size_override("font_size", mini(size, 21))
	l.add_theme_color_override("font_color", GOLD)
	p.add_child(l)
	p.draw.connect(func():
		var tw: float = f[0].get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, mini(size, 21)).x
		var cy := p.size.y * 0.5
		var gap := tw * 0.5 + 16.0
		var cx := p.size.x * 0.5
		p.draw_line(Vector2(cx - gap - 70, cy), Vector2(cx - gap, cy), GOLD_LINE, 1.0)
		p.draw_line(Vector2(cx + gap, cy), Vector2(cx + gap + 70, cy), GOLD_LINE, 1.0)
		draw_corners(p, Rect2(Vector2(cx - gap, cy), Vector2(gap * 2.0, 0)), GOLD, 3.0))
	return p

## A whole window (fixed size): thin iron frame with a gold hairline, a title strip and a content Control.
## Returns {"root": Control, "content": Control, "close": TextureButton}. `size` overrides the content size.
static func window(kind: String, title: String, size := Vector2.ZERO) -> Dictionary:
	var inner: Rect2 = {"tall": TALL_INNER, "small": TALL_SMALL_INNER, "wide": WIDE_INNER}[kind]
	var csize := inner.size if size == Vector2.ZERO else size
	var root := Control.new()
	root.size = csize + Vector2(BORDER * 2.0, BORDER * 2.0 + HEADER)
	root.custom_minimum_size = root.size
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	var f := fonts()
	root.draw.connect(func():
		var r := Rect2(Vector2.ZERO, root.size)
		root.draw_rect(r, IRON)
		root.draw_rect(Rect2(Vector2(BORDER, HEADER), Vector2(r.size.x - BORDER * 2.0, 2)), Color(0, 0, 0, 0.5))
		root.draw_rect(r, Color(0, 0, 0, 0.9), false, 1.0)
		var g := r.grow(-3.0)
		root.draw_rect(g, GOLD_LINE, false, 1.0)
		draw_corners(root, g, GOLD, 4.0)
		draw_rule(root, Vector2(BORDER + 10, HEADER - 2), Vector2(r.size.x - BORDER - 10, HEADER - 2))
		var tsz := 20
		var tw: float = f[0].get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, tsz).x
		root.draw_string(f[0], Vector2((r.size.x - tw) * 0.5, HEADER * 0.5 + 9), title, HORIZONTAL_ALIGNMENT_LEFT, -1, tsz, GOLD))
	var content := Control.new()
	content.position = Vector2(BORDER, HEADER + 4)
	content.size = csize - Vector2(0, 4)
	content.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(content)
	var close := icon_button("close", 26)
	close.position = Vector2(root.size.x - BORDER - 30, (HEADER - 26) * 0.5 + 1)
	root.add_child(close)
	return {"root": root, "content": content, "close": close, "inner": Rect2(content.position, content.size)}

## A thin gold rule with a centre diamond.
static func divider(w: float) -> Control:
	var d := Control.new()
	d.custom_minimum_size = Vector2(w, 12)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.draw.connect(func(): draw_rule(d, Vector2(0, 6), Vector2(d.size.x, 6)))
	return d

## Bronze scrollbar for scroll areas (key bindings).
static func style_scroll(sc: ScrollContainer) -> void:
	var bar := sc.get_v_scroll_bar()
	var track := StyleBoxFlat.new(); track.bg_color = Color(0.05, 0.045, 0.04, 0.9)
	track.border_color = GOLD_DIM; track.set_border_width_all(1); track.set_corner_radius_all(4)
	track.content_margin_left = 6; track.content_margin_right = 6
	var grab := StyleBoxFlat.new(); grab.bg_color = Color(0.36, 0.29, 0.17)
	grab.border_color = Color(0.92, 0.74, 0.4); grab.set_border_width_all(1); grab.set_corner_radius_all(4)
	var grab_hi := grab.duplicate(); grab_hi.bg_color = Color(0.55, 0.43, 0.24)
	bar.add_theme_stylebox_override("scroll", track)
	bar.add_theme_stylebox_override("grabber", grab)
	bar.add_theme_stylebox_override("grabber_highlight", grab_hi)
	bar.add_theme_stylebox_override("grabber_pressed", grab_hi)
	bar.custom_minimum_size.x = 14
