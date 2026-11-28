extends Control
## In-game overlay map (owner 11-28, after Path of Exile's Tab overlay) and area-transition name plates.
##   Tab: a translucent map drawn over the game, centred on the hero and in the painting's own orientation: the
##        outline of the zone's walkable ground (only what the hero has explored), exits with their destinations,
##        the waypoint, points of interest, quest objectives and the hero's arrow.
##   Plates: an exit's destination name in a dark plate above its mist, shown while the hero is near it or the mouse
##        is over it (PoE's "The Clearfell Encampment").
## The outline comes from the zone JSON "map_outline" (closed polylines in painting px, built by tools/campaign_build.py
## from the walkable polygons); zones without one fall back to their walkable polygons.
const LINE := Color(0.78, 0.86, 1.0, 0.85)
const LINE_GLOW := Color(0.45, 0.62, 1.0, 0.22)
const PLATE := Color(0.03, 0.03, 0.035, 0.82)
const GOLD := Color("f2d38a")
const SCALE := 0.085                  # screen px per painting px at 1080p
const NEAR_M := 7.0                   # plates show within this distance of the hero (metres)

var lab: Node3D
var hud
var world_map
var shown := false
var outline: Array = []               # [PackedVector2Array] painting px
var outline_zone := ""

func setup(owner_lab: Node3D, owner_hud, map) -> void:
	lab = owner_lab; hud = owner_hud; world_map = map
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func toggle() -> void:
	shown = not shown
	queue_redraw()

func _process(_d: float) -> void:
	queue_redraw()

func _zone_id() -> String:
	return world_map.current_zone_id() if world_map != null else ""

func _ensure_outline() -> void:
	var zid := _zone_id()
	if zid == outline_zone: return
	outline_zone = zid; outline.clear()
	var src: Array = lab.zone.get("map_outline", [])
	if src.is_empty(): src = lab.zone.get("walkable", [])
	for poly in src:
		var pa := PackedVector2Array()
		for p in poly: pa.append(Vector2(float(p[0]), float(p[1])))
		if pa.size() > 2: pa.append(pa[0]); outline.append(pa)

func _scale() -> float:
	return SCALE * get_viewport_rect().size.y / 1080.0

func _to_screen(px: Vector2, hero: Vector2) -> Vector2:
	return get_viewport_rect().size * 0.5 + (px - hero) * _scale()

func _draw() -> void:
	if lab == null or lab.zone.is_empty() or lab.player == null: return
	_draw_plates()
	if shown: _draw_overlay()

# ---------------- Tab overlay ----------------

func _draw_overlay() -> void:
	_ensure_outline()
	var zid := _zone_id()
	var hero: Vector2 = lab.zone_world_to_px(lab.player.global_position)
	var g: Dictionary = world_map._grid(zid)
	var cell: float = world_map.FOG_CELL
	var w := 2.0 * get_viewport_rect().size.y / 1080.0
	for pa in outline:
		var run := PackedVector2Array()
		for i in pa.size():
			var p: Vector2 = pa[i]
			var cx := int(p.x / cell); var cy := int(p.y / cell)
			var seen: bool = cx >= 0 and cy >= 0 and cx < g["w"] and cy < g["h"] and g["bits"][cy * g["w"] + cx] != 0
			if seen:
				run.append(_to_screen(p, hero))
			elif run.size() > 0:
				_stroke(run, w); run = PackedVector2Array()
		_stroke(run, w)
	# markers the hero has seen: exits, waypoint, POIs, quest objectives
	for m in world_map.zone_markers(zid):
		var at: Vector2 = m["at"]
		if not world_map._seen(zid, at) and not (m.get("kind", "") in ["quest", "hero"]): continue
		var sp := _to_screen(at, hero)
		if not get_viewport_rect().grow(-8).has_point(sp): continue
		world_map._draw_marker(m, sp, m.get("kind", "") in ["exit", "waypoint", "quest"], 0.85 if m.get("kind", "") != "hero" else 1.1, self)

func _stroke(run: PackedVector2Array, w: float) -> void:
	if run.size() < 2: return
	draw_polyline(run, LINE_GLOW, w * 3.0, true)
	draw_polyline(run, LINE, w, true)

# ---------------- exit name plates ----------------

func _draw_plates() -> void:
	var cam: Camera3D = lab.get("camera")
	if cam == null: return
	var hero: Vector3 = lab.player.global_position
	var mouse: Vector3 = lab.cursor_ground(get_viewport().get_mouse_position())
	var font: Font = hud.font if hud != null and hud.get("font") != null else ThemeDB.fallback_font
	var fs := int(round(20.0 * get_viewport_rect().size.y / 1080.0))
	for n in get_tree().get_nodes_in_group("zone_portal"):
		if not n.has_meta("exit_name") or not n.is_inside_tree(): continue
		var at: Vector3 = n.to_global(n.get_meta("exit_at"))
		var near := Vector2(at.x - hero.x, at.z - hero.z).length() < NEAR_M
		var hovered := mouse != Vector3.INF and Vector2(at.x - mouse.x, at.z - mouse.z).length() < 2.5
		if not (near or hovered or shown): continue
		if cam.is_position_behind(at + Vector3.UP * 2.2): continue
		var sp := cam.unproject_position(at + Vector3.UP * 2.2)
		var text := String(n.get_meta("exit_name"))
		var ts := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		var r := Rect2(sp - Vector2(ts.x * 0.5 + 12, ts.y * 0.5 + 5), Vector2(ts.x + 24, ts.y + 10))
		draw_rect(r, PLATE)
		draw_rect(r, Color(GOLD, 0.55 if hovered else 0.3), false, 1.0)
		draw_string(font, Vector2(r.position.x + 12, r.position.y + 5 + font.get_ascent(fs)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
			Color(1, 1, 1) if hovered else GOLD)
