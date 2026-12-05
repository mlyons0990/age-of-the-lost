extends CanvasLayer
## Waypoint travel window (opens when the hero walks onto a waypoint they clicked). Lists every waypoint by zone in
## travel order for the current act; unlocked ones are clickable, the rest are counted ("N more to discover"). Esc, the close button or walking away closes it.
signal travel_requested(id: String)
const GOLD := Color("d4b06a")          # approved dark iron + darker gold palette (ui_skin.gd)
const IVORY := Color("e8dfca")
var net                      # waypoints.gd
var current_id := ""
var panel: PanelContainer
var list: VBoxContainer
var buttons := {}            # id -> Button

func _init(network, here_id: String) -> void:
	net = network
	current_id = here_id
	layer = 40
	name = "WaypointPanel"

func _ready() -> void:
	panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.068, 0.064, 0.060, 0.96)
	sb.border_color = Color(0.55, 0.43, 0.24, 0.9); sb.set_border_width_all(1); sb.set_corner_radius_all(1)
	sb.content_margin_left = 18; sb.content_margin_right = 18; sb.content_margin_top = 12; sb.content_margin_bottom = 14
	sb.shadow_color = Color(0, 0, 0, 0.6); sb.shadow_size = 12
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(560, 150)
	panel.custom_minimum_size = Vector2(360, 0)
	add_child(panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	var head := HBoxContainer.new()
	var t := Label.new(); t.text = "Waypoints"; t.add_theme_font_size_override("font_size", 24); t.add_theme_color_override("font_color", GOLD)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var x := Button.new(); x.text = "✕"; x.flat = true; x.pressed.connect(close); x.name = "Close"
	head.add_child(x)
	v.add_child(head)
	var sep := HSeparator.new(); v.add_child(sep)
	# One act at a time (the act this waypoint is in), in travel order. Undiscovered waypoints are counted on one
	# line instead of a "???" row each, and the list scrolls, so the window always fits the screen.
	var here: Dictionary = net.get_entry(current_id)
	var act := int(here.get("act", 1))
	var sub := Label.new()
	sub.text = "Act %s" % ["I", "II", "III", "IV", "V", "VI", "VII"][clampi(act, 1, 7) - 1]
	sub.add_theme_font_size_override("font_size", 14); sub.add_theme_color_override("font_color", Color("a99a80"))
	v.add_child(sub)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.name = "Scroll"
	v.add_child(scroll)
	list = VBoxContainer.new(); list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var zone_seen := ""
	var hidden := 0
	for e in net.act_entries(act):
		var open: bool = net.is_unlocked(e["id"])
		if not open:
			hidden += 1
			continue
		if e["zone_name"] != zone_seen:
			zone_seen = e["zone_name"]
			var zl := Label.new(); zl.text = zone_seen + ("   (Town)" if e["town"] else "")
			zl.add_theme_font_size_override("font_size", 15); zl.add_theme_color_override("font_color", Color("a99a80"))
			list.add_child(zl)
		var b := Button.new()
		b.text = "◆  " + e["name"]
		if e["id"] == current_id: b.text += "   — you are here"
		b.disabled = e["id"] == current_id
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", IVORY)
		b.add_theme_color_override("font_hover_color", GOLD)
		b.name = "WP_" + e["id"]
		var id: String = e["id"]
		b.pressed.connect(func(): travel_requested.emit(id))
		list.add_child(b)
		buttons[id] = b
	if hidden > 0:
		var more := Label.new()
		more.text = "%d more waypoint%s to discover in this act" % [hidden, "" if hidden == 1 else "s"]
		more.add_theme_font_size_override("font_size", 14); more.add_theme_color_override("font_color", Color("8f8372"))
		more.name = "Undiscovered"
		v.add_child(more)
	_fit.call_deferred(scroll)

## Size the scroll area to its content, capped so the window stays on screen, and centre the window vertically.
func _fit(scroll: ScrollContainer) -> void:
	var vs := get_viewport().get_visible_rect().size
	scroll.custom_minimum_size = Vector2(0, minf(list.get_combined_minimum_size().y, vs.y * 0.55))
	panel.reset_size()
	panel.position = Vector2(panel.position.x, maxf(40.0, (vs.y - panel.size.y) * 0.4))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	queue_free()
