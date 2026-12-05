extends CanvasLayer
## Game screens over the HUD, all built from the painted AOTL UI kit (scripts/game/ui_skin.gd): notifications, area
## banner, boss bar, NPC dialogue, shop, inventory (I), character stats (C), skills (K), and pause/options (Esc).
const SKILLS_DB := preload("res://scripts/game/skills.gd")
const SKILLS := preload("res://scripts/game/skills.gd")
const SYS := preload("res://scripts/systems.gd")
const GD := preload("res://scripts/game_data.gd")
const SAVE := preload("res://scripts/three_d/aotl_save.gd")
const SKIN := preload("res://scripts/game/ui_skin.gd")
const SKILL_CARD := preload("res://scripts/three_d/action_bar_skill_tooltip.gd")
const ART := preload("res://scripts/art_library.gd")
const GOLD := Color("d4b06a")
const GOLD_DIM := Color("7d6338")
const IVORY := Color("e8dfca")
const MUTED := Color("9a8c74")
const CELL := 48.0
const SLOT := 56.0
const POTION_PRICE := {"health": 20, "mana": 20}

var dir
var font: Font
var font_r: Font
var root: Control
var toasts: VBoxContainer
var banner: Label
var banner_sub: Label
var banner_t := 0.0
var boss_bar: Control
var boss_ref = null
var panel: Control = null          # the one open modal panel (dialogue / shop / pause / options / death / epilogue)
var panel_kind := ""
var inv: Control                   # Inventory window, right (I): live 3D hero, equipment slots, bag (open with the shop)
var inv_draw: Control              # equipment slots + bag (drawn)
var char_win: Control              # Character window, left (C): progression, attributes, Offense / Defence / Journey
var char_page: Control             # its content
var char_tab := "offense"
var hover_item: Dictionary = {}
var tip: PanelContainer
var tip_box: VBoxContainer

func setup(director) -> void:
	dir = director
	layer = 30
	font = SKIN.fonts()[0]
	font_r = SKIN.fonts()[1]
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	toasts = VBoxContainer.new()
	toasts.alignment = BoxContainer.ALIGNMENT_BEGIN
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toasts.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toasts.position = Vector2(-500, 166)
	toasts.size = Vector2(1000, 300)
	toasts.add_theme_constant_override("separation", 4)
	root.add_child(toasts)
	banner = _label("", 44, GOLD)
	banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.position = Vector2(-500, 70); banner.size = Vector2(1000, 60)
	root.add_child(banner)
	banner_sub = _label("", 20, IVORY, false)
	banner_sub.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_sub.position = Vector2(-500, 122); banner_sub.size = Vector2(1000, 30)
	root.add_child(banner_sub)
	boss_bar = Control.new()
	boss_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_bar.position = Vector2(-330, 22); boss_bar.size = Vector2(660, 48)
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_bar.visible = false
	boss_bar.draw.connect(_draw_boss)
	root.add_child(boss_bar)
	_build_inventory()
	_build_skills()
	tip = PanelContainer.new()
	tip.add_theme_stylebox_override("panel", SKIN.tooltip_box())
	tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip.visible = false
	tip_box = VBoxContainer.new()
	tip_box.add_theme_constant_override("separation", 0)
	tip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip.add_child(tip_box)
	add_child(tip)

# ---------------- small widgets ----------------

func _label(text: String, size: int, col: Color, bold := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font if bold else font_r)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(text: String, cb: Callable, w := 300.0) -> Button:
	var b := SKIN.button(text, w, 50.0, 19)
	b.pressed.connect(func(): dir.play("click", -10.0); if cb.is_valid(): cb.call())
	return b

## Detach then free (a rebuilt node can reuse its name at once; safe from inside a child's signal).
func _clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func _centered(c: Control) -> CenterContainer:
	var cc := CenterContainer.new()
	cc.add_child(c)
	return cc

## A framed modal (crownless bronze frame, 9-slice) with an optional title plaque. Returns its content column.
func _modal(kind: String, width := 560.0, title := "") -> VBoxContainer:
	close_panel()
	panel_kind = kind
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.5 if kind in ["pause", "options", "death", "epilogue"] else 0.0)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP if kind in ["pause", "options", "death", "epilogue"] else Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", SKIN.panel_box(8.0))
	pc.custom_minimum_size = Vector2(width, 0)
	shade.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	if title != "":
		var pl := SKIN.plaque(title, 330.0, 23)
		v.add_child(_centered(pl))
	panel = shade
	pc.resized.connect(func(): _place(pc, kind))
	_place.call_deferred(pc, kind)
	return v

func _place(pc: Control, kind: String) -> void:
	var vs := root.get_viewport_rect().size
	if kind in ["dialogue"]: pc.position = Vector2((vs.x - pc.size.x) * 0.5, vs.y - pc.size.y - 210)
	elif kind == "shop": pc.position = Vector2(40, (vs.y - pc.size.y) * 0.5 - 30)
	else: pc.position = (vs - pc.size) * 0.5

func close_panel() -> void:
	if panel != null and is_instance_valid(panel): panel.queue_free()
	panel = null
	if panel_kind in ["pause", "options"]: get_tree().paused = false
	panel_kind = ""

## True while a screen that takes the mouse is open (world clicks ignored).
func blocking() -> bool:
	return panel != null or inv.visible or char_win.visible or (sk_panel != null and sk_panel.visible)

func over_ui(m: Vector2) -> bool:
	if inv.visible and Rect2(inv.position, inv.size).has_point(m): return true
	if char_win.visible and Rect2(char_win.position, char_win.size).has_point(m): return true
	if sk_panel != null and sk_panel.visible and sk_panel.get_global_rect().has_point(m): return true
	if panel != null and is_instance_valid(panel):
		for c in panel.get_children():
			if c is Control and Rect2(c.position, c.size).has_point(m): return true
		if panel_kind in ["pause", "options", "death", "epilogue"]: return true
	return false

# ---------------- notifications ----------------

func toast(text: String, col := IVORY, secs := 2.5, size := 24) -> void:
	var l := _label(text, size, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# a soft dark backing hugging the text keeps stacked notices readable over bright painted zones
	l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.03, 0.02, 0.02, 0.5)
	bg.set_corner_radius_all(8)
	bg.content_margin_left = 18; bg.content_margin_right = 18
	bg.content_margin_top = 1; bg.content_margin_bottom = 2
	l.add_theme_stylebox_override("normal", bg)
	toasts.add_child(l)
	while toasts.get_child_count() > 5: toasts.get_child(0).free()
	var tw := l.create_tween()
	tw.tween_interval(secs)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)

func float_xp(n: int) -> void:
	pass   # XP shows on the bar; kept as a hook for a future floating "+XP"

func area_banner(title: String, sub: String) -> void:
	banner.text = title.to_upper()
	banner_sub.text = sub
	banner.modulate.a = 1.0; banner_sub.modulate.a = 1.0
	var tw := banner.create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(banner, "modulate:a", 0.0, 1.0)
	tw.parallel().tween_property(banner_sub, "modulate:a", 0.0, 1.0)

func update_boss(b) -> void:
	boss_ref = b if b != null and is_instance_valid(b) and b.state not in ["idle", "dead"] else null
	boss_bar.visible = boss_ref != null
	if boss_bar.visible: boss_bar.queue_redraw()

func _draw_boss() -> void:
	if boss_ref == null: return
	var w := boss_bar.size.x
	var nx := w * 0.5 - font.get_string_size(boss_ref.ename, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x * 0.5
	boss_bar.draw_string_outline(font, Vector2(nx, 18), boss_ref.ename, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 5, Color(0, 0, 0, 0.9))
	boss_bar.draw_string(font, Vector2(nx, 18), boss_ref.ename, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ffb08a"))
	var r := Rect2(0, 26, w, 16)
	boss_bar.draw_texture_rect(SKIN.tex("slider_track"), r.grow_individual(10, 5, 10, 5), false)
	boss_bar.draw_rect(Rect2(r.position + Vector2(2, 3), Vector2((w - 4) * boss_ref.hp / boss_ref.max_hp, r.size.y - 6)), Color("b3261e"))

# ---------------- dialogue ----------------

## NPC dialogue; with a portrait (painted NPC bust) it sits in a medallion beside the text.
func dialogue(speaker: String, lines: Array, options: Array, portrait: Texture2D = null) -> void:
	var outer := _modal("dialogue", 900.0 if portrait != null else 820.0)
	var v := outer
	if portrait != null:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		outer.add_child(row)
		row.add_child(_medallion(portrait, 150.0))
		v = VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		row.add_child(v)
	v.add_child(_label(speaker, 26, GOLD))
	for l in lines:
		var t := _label(String(l), 19, IVORY, false)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(700 if portrait == null else 640, 0)
		v.add_child(t)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	outer.add_child(row)
	for o in options:
		var cb: Callable = o[1]
		row.add_child(_button(String(o[0]), func(): close_panel(); if cb.is_valid(): cb.call(), 270.0))

## A portrait in the bronze medallion (NPC busts are square crops; no shader needed).
func _medallion(tex: Texture2D, sz: float) -> Control:
	var med := Control.new()
	med.custom_minimum_size = Vector2(sz, sz)
	med.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face := TextureRect.new()
	face.texture = tex
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.position = Vector2(sz * 0.13, sz * 0.13); face.size = Vector2(sz * 0.74, sz * 0.74)
	var sm := ShaderMaterial.new()
	sm.shader = _circle_shader()
	face.material = sm
	med.add_child(face)
	var ring := TextureRect.new()
	ring.texture = SKIN.tex("medallion")
	ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ring.stretch_mode = TextureRect.STRETCH_SCALE
	ring.position = Vector2.ZERO; ring.size = Vector2(sz, sz)
	med.add_child(ring)
	return med

var _circle_sh: Shader
func _circle_shader() -> Shader:
	if _circle_sh == null:
		_circle_sh = Shader.new()
		_circle_sh.code = """shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = distance(UV, vec2(0.5));
	vec3 bg = mix(vec3(0.16, 0.13, 0.11), vec3(0.05, 0.045, 0.04), d * 2.0);
	COLOR = vec4(mix(bg, c.rgb, c.a), smoothstep(0.5, 0.48, d));
}"""
	return _circle_sh

# ---------------- shop ----------------

func open_vendor() -> void:
	var st = dir.state
	if st.vendor_stock.is_empty() or int(st.vendor_stock[0].get("level", 1)) < st.level - 2:
		st.vendor_stock.clear()
		for i in 4: st.vendor_stock.append(SYS.make_item(st.level, 0.25, "", st.class_id))
	var who: String = dir.talking_npc if dir.talking_npc != "" else "quartermaster"
	var title := String(dir.npc_def(who).get("name", "Quartermaster")).split(" ")[0].to_upper()
	var v := _modal("shop", 560.0, title)
	var face: Texture2D = dir.npc_portrait(who)
	if face != null: v.add_child(_centered(_medallion(face, 120.0)))
	var hi := _label("\"Coin for steel, steel for coin. Click your own gear to sell it.\"", 16, Color("cfc7b8"), false)
	hi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; hi.custom_minimum_size = Vector2(440, 0)
	v.add_child(hi)
	var gold_l := _label("", 19, Color("f2d27a"))
	v.add_child(gold_l)
	var refresh := func(): gold_l.text = "Gold: %d    Potions: %d health / %d mana" % [st.gold, st.potions["health"], st.potions["mana"]]
	refresh.call()
	for k in ["health", "mana"]:
		v.add_child(_button("Buy %s Potion  (%d gold)" % [k.capitalize(), POTION_PRICE[k]], func():
			if st.gold < POTION_PRICE[k]: toast("Not enough gold", Color("ff7a6a"), 1.4, 18); return
			st.gold -= POTION_PRICE[k]; st.potions[k] = mini(99, int(st.potions[k]) + 1); refresh.call(); dir.play("pickup", -8.0), 440.0))
	v.add_child(_centered(SKIN.divider(400)))
	v.add_child(_label("Wares", 20, GOLD))
	for it in st.vendor_stock.duplicate():
		var price: int = int(it.get("value", 10)) * 2
		var b := _button("%s  (lv %d)  —  %d gold" % [it["name"], int(it["level"]), price], Callable(), 440.0)
		b.add_theme_font_size_override("font_size", 16)
		b.add_theme_color_override("font_color", Color(String(GD.RARITY[int(it["rarity"])]["color"])))
		b.pressed.connect(func():
			if st.gold < price: toast("Not enough gold", Color("ff7a6a"), 1.4, 18); return
			if not st.add_item(it): toast("Your bag is full", Color("ff7a6a"), 1.4, 18); return
			st.gold -= price; st.vendor_stock.erase(it); b.queue_free(); refresh.call(); inv_draw.queue_redraw(); dir.autosave())
		b.mouse_entered.connect(func(): _show_tip(it, "Buy for %d gold" % price))
		b.mouse_exited.connect(func(): tip.visible = false)
		v.add_child(b)
	v.add_child(_centered(SKIN.divider(400)))
	var respec_cost: int = 25 * st.level
	v.add_child(_button("Unlearn skills, refund points  (%d gold)" % respec_cost, func():
		if st.gold < respec_cost: toast("Not enough gold", Color("ff7a6a"), 1.4, 18); return
		st.gold -= respec_cost; st.respec(); refresh.call(); toast("Skill points refunded — press K", Color("c9a8ff"), 2.0, 18); dir.autosave(), 440.0))
	v.add_child(_button("Sell all Common items", func():
		var n := 0; var g := 0
		for it in st.bag.duplicate():
			if int(it.get("rarity", 0)) == 0:
				g += st.sell_value(it); st.remove_from_bag(String(it["uid"])); n += 1
		st.gold += g; refresh.call(); inv_draw.queue_redraw(); toast("Sold %d items for %d gold" % [n, g], Color("f2d27a"), 1.8, 18); dir.autosave(), 440.0))
	v.add_child(_button("Leave", func(): close_panel(); inv.visible = false; tip.visible = false, 440.0))
	char_win.visible = false
	_show_inv()

func shop_open() -> bool: return panel_kind == "shop"

# ---------------- hero window: equipment + bag (I), character sheet (C) ----------------

var slot_rects := {}
var bag_origin := Vector2.ZERO
var stats_y := 0.0
const SLOT_ART := {"helm": "slot_helm", "amulet": "slot_amulet", "armor": "slot_armor", "gloves": "slot_gloves", "ring1": "slot_ring",
	"weapon": "slot_weapon", "offhand": "slot_offhand", "belt": "slot_belt", "boots": "slot_boots", "ring2": "slot_ring"}
const INV_SIZE := Vector2(520, 744)
const U := 52.0                      # equipment grid unit
const UG := 10.0                     # gap between equipment slots

## Inventory (owner 12-03, after the PoE 2 reference): no hero figure. Weapon (tall) left, off hand (tall) right;
## helmet over body armour over belt in the middle; rings either side of the armour with the amulet above the right
## ring; gloves bottom left, boots bottom right. The bag grid below.
func _build_inventory() -> void:
	var w := SKIN.window("tall", "Inventory", INV_SIZE)
	inv = w["root"]
	inv.visible = false
	root.add_child(inv)
	(w["close"] as TextureButton).pressed.connect(func(): inv.visible = false; tip.visible = false; if shop_open(): close_panel())
	var content: Control = w["content"]
	inv_draw = Control.new()
	inv_draw.position = Vector2(0, 0)
	inv_draw.size = content.size
	inv_draw.mouse_filter = Control.MOUSE_FILTER_STOP
	inv_draw.draw.connect(_draw_inv)
	inv_draw.gui_input.connect(_inv_input)
	inv_draw.mouse_exited.connect(func(): tip.visible = false; hover_item = {})
	content.add_child(inv_draw)
	_layout_slots(content.size.x)
	bag_origin = Vector2((content.size.x - SYS.WIDTH * CELL) * 0.5, stats_y + 40)
	# the character sheet is its own window on the left
	var cw := SKIN.window("tall", "Character", Vector2(500, 520))
	char_win = cw["root"]
	char_win.visible = false
	root.add_child(char_win)
	(cw["close"] as TextureButton).pressed.connect(func(): char_win.visible = false; tip.visible = false)
	char_page = cw["content"]

func _layout_slots(width: float) -> void:
	var x0 := (width - (8.0 * U + 4.0 * UG)) * 0.5
	var y0 := 14.0
	var cx := x0 + 3.0 * U + 2.0 * UG                 # centre column
	var rx := x0 + 6.0 * U + 4.0 * UG                 # right column
	var ring_y := y0 + 4.0 * U + UG                   # rings sit level with the bottom of the body armour
	slot_rects = {
		"weapon": Rect2(x0, y0, 2 * U, 4 * U),
		"offhand": Rect2(rx, y0, 2 * U, 4 * U),
		"helm": Rect2(cx, y0, 2 * U, 2 * U),
		"armor": Rect2(cx, y0 + 2 * U + UG, 2 * U, 3 * U),
		"belt": Rect2(cx, y0 + 5 * U + 2 * UG, 2 * U, U),
		"ring1": Rect2(x0 + 2 * U + UG, ring_y, U, U),
		"ring2": Rect2(x0 + 5 * U + 3 * UG, ring_y, U, U),
		"amulet": Rect2(x0 + 5 * U + 3 * UG, ring_y - U - UG, U, U),
		"gloves": Rect2(x0, y0 + 4 * U + 2 * UG, 2 * U, 2 * U),
		"boots": Rect2(rx, y0 + 4 * U + 2 * UG, 2 * U, 2 * U),
	}
	stats_y = y0 + 6 * U + 2 * UG + 34

func _process(_dt: float) -> void:
	pass

## Inventory on the right (I), character sheet on the left (C); both can be open together.
func _show_inv(_tab := "") -> void:
	inv.visible = true
	tip.visible = false
	if sk_panel != null: sk_panel.visible = false
	var vs := root.get_viewport_rect().size
	inv.position = Vector2(vs.x - inv.size.x - 16, maxf(0.0, (vs.y - inv.size.y) * 0.5 - 20))
	inv_draw.queue_redraw()

func _show_char() -> void:
	char_win.visible = true
	tip.visible = false
	if sk_panel != null: sk_panel.visible = false
	var vs := root.get_viewport_rect().size
	char_win.position = Vector2(16, maxf(0.0, (vs.y - char_win.size.y) * 0.5 - 20))
	_build_character()

func toggle_inventory() -> void:
	if panel_kind == "shop": return
	if inv.visible: inv.visible = false; tip.visible = false; return
	_show_inv()

func toggle_character() -> void:
	if char_win.visible: char_win.visible = false; tip.visible = false; return
	if panel_kind == "shop": return
	_show_char()

func _slot_layout() -> Dictionary:
	return slot_rects

func _rarity_col(it: Dictionary) -> Color:
	return Color(String(GD.RARITY[clampi(int(it.get("rarity", 0)), 0, 3)]["color"]))

func _portrait(it: Dictionary) -> Texture2D:
	return ART.inventory_portrait(String(it.get("unique_id", it.get("slot", "weapon"))))

func _draw_inv() -> void:
	var st = dir.state
	var c := inv_draw
	var w := c.size.x
	for slot in slot_rects:
		var r: Rect2 = slot_rects[slot]
		var it = st.gear.get(slot)
		c.draw_rect(r, Color(0.035, 0.033, 0.031, 0.95))
		if it == null:
			var t := SKIN.tex(SLOT_ART[slot])
			c.draw_texture_rect(t, _fit(t, r.grow(-maxf(6.0, minf(r.size.x, r.size.y) * 0.18))), false, Color(0.55, 0.5, 0.42, 0.16))
			c.draw_rect(r, Color(0.24, 0.22, 0.2), false, 1.0)
		else:
			c.draw_rect(r, Color(_rarity_col(it), 0.08))
			var tex := _portrait(it)
			if tex != null: c.draw_texture_rect(tex, _fit(tex, r.grow(-5)), false)
			c.draw_rect(r, Color(_rarity_col(it), 0.75), false, 1.0)
		if hover_item.get("slot_key", "") == slot: c.draw_rect(r, Color(1, 0.9, 0.6, 0.5), false, 1.0)
	# quick stats
	var s: Dictionary = st.stats()
	var quick := [["Life", "%d" % int(s["max_hp"])], ["Mana", "%d" % int(s["max_mp"])],
		["Spell" if st.class_id == "mage" else "Damage", "%d" % int(s["spell_power"] if st.class_id == "mage" else s["dmg"])], ["Armour", "%d" % int(s["armor"])]]
	SKIN.draw_rule(c, Vector2(24, stats_y - 20), Vector2(w - 24, stats_y - 20))
	for i in quick.size():
		var x := 24.0 + i * (w - 48.0) / 4.0
		c.draw_string(font_r, Vector2(x, stats_y), quick[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MUTED)
		c.draw_string(font, Vector2(x + font_r.get_string_size(quick[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 8, stats_y), quick[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, IVORY)
	# bag
	c.draw_string(font_r, bag_origin + Vector2(0, -10), "Gold  %d" % st.gold, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GOLD)
	c.draw_string(font_r, bag_origin + Vector2(0, -10), "Click: equip%s   ·   Right-click: salvage" % [" / sell" if shop_open() else ""], HORIZONTAL_ALIGNMENT_RIGHT, SYS.WIDTH * CELL, 13, MUTED)
	var bag_r := Rect2(bag_origin, Vector2(SYS.WIDTH, SYS.HEIGHT) * CELL)
	c.draw_rect(bag_r, Color(0.03, 0.028, 0.026, 0.95))
	for x2 in range(1, SYS.WIDTH):
		c.draw_line(bag_origin + Vector2(x2 * CELL, 0), bag_origin + Vector2(x2 * CELL, bag_r.size.y), Color(0.16, 0.15, 0.135), 1.0)
	for y2 in range(1, SYS.HEIGHT):
		c.draw_line(bag_origin + Vector2(0, y2 * CELL), bag_origin + Vector2(bag_r.size.x, y2 * CELL), Color(0.16, 0.15, 0.135), 1.0)
	c.draw_rect(bag_r, Color(0.24, 0.22, 0.2), false, 1.0)
	for it in st.bag:
		var r := _bag_rect(it).grow(-1)
		c.draw_rect(r, Color(_rarity_col(it), 0.10 if int(it.get("rarity", 0)) > 0 else 0.05))
		var tex := _portrait(it)
		if tex != null: c.draw_texture_rect(tex, _fit(tex, r.grow(-3)), false)
		if st.can_equip(it) != "": c.draw_rect(r, Color(0.5, 0.05, 0.05, 0.3))
		if hover_item.get("uid", "") == it.get("uid", "~"): c.draw_rect(r, Color(1, 0.9, 0.6, 0.45), false, 1.0)

func _fit(tex: Texture2D, r: Rect2) -> Rect2:
	var k := minf(r.size.x / tex.get_width(), r.size.y / tex.get_height())
	var sz := Vector2(tex.get_width(), tex.get_height()) * k
	return Rect2(r.get_center() - sz * 0.5, sz)

func _bag_rect(it: Dictionary) -> Rect2:
	var fp: Vector2i = SYS.footprint(it)
	return Rect2(bag_origin + Vector2(int(it.get("x", 0)), int(it.get("y", 0))) * CELL, Vector2(fp) * CELL)

func _item_at(m: Vector2) -> Array:
	for slot in slot_rects:
		if (slot_rects[slot] as Rect2).has_point(m) and dir.state.gear.get(slot) != null: return ["gear", slot, dir.state.gear[slot]]
	for it in dir.state.bag:
		if _bag_rect(it).has_point(m): return ["bag", "", it]
	return []

func _inv_input(e: InputEvent) -> void:
	var st = dir.state
	if e is InputEventMouseMotion:
		var hit := _item_at(e.position)
		var hk := {} if hit.is_empty() else ({"slot_key": hit[1]} if hit[0] == "gear" else {"uid": hit[2].get("uid", "")})
		if hk != hover_item: hover_item = hk; inv_draw.queue_redraw()
		if hit.is_empty(): tip.visible = false; return
		var it: Dictionary = hit[2]
		var extra := ""
		if hit[0] == "bag":
			var why: String = st.can_equip(it)
			extra = ("[color=#ff7a6a]%s[/color]" % why) if why != "" else "Click to equip"
			if shop_open(): extra = "Click to sell for %d gold" % st.sell_value(it)
			extra += "\nRight-click to salvage (%d gold)" % st.sell_value(it)
		else:
			extra = "Click to unequip"
		_show_tip(it, extra)
	elif e is InputEventMouseButton and e.pressed:
		var hit := _item_at(e.position)
		if hit.is_empty(): return
		var it: Dictionary = hit[2]
		var msg := ""
		if hit[0] == "gear":
			msg = st.unequip(String(hit[1]))
		elif e.button_index == MOUSE_BUTTON_RIGHT or shop_open():
			st.gold += st.sell_value(it); st.remove_from_bag(String(it["uid"]))
			toast("+%d gold" % st.sell_value(it), Color("f2d27a"), 1.0, 18)
		else:
			msg = st.equip(String(it["uid"]))
			if msg == "": dir.play("equip", -8.0)
		if msg != "": toast(msg, Color("ff7a6a"), 1.6, 18)
		dir.apply_stats()
		dir.autosave()
		tip.visible = false
		inv_draw.queue_redraw()
		if char_win.visible: _build_character()

## Item tooltip (owner 12-03, after the PoE reference): a rarity-coloured header with the name (and the base type for
## rare and legendary items), then centred blocks split by thin rules: item class and level, base properties,
## requirement, affixes in blue, and the actions. Beside it, the item worn in that slot for comparison.
const MOD_COL := Color("8f9bff")
func _show_tip(it: Dictionary, extra := "") -> void:
	_clear(tip_box)
	var row := HBoxContainer.new()                     # the worn item sits beside the hovered one (PoE comparison)
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_END
	tip_box.add_child(row)
	var worn = null
	if dir.state.bag.any(func(b): return b.get("uid", "") == it.get("uid", "~")): worn = dir.state.gear.get(SYS.default_slot(it))
	if worn != null:
		var eq := _item_card(worn, "", true)
		eq.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(eq)
	var cur := _item_card(it, extra)
	cur.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(cur)
	tip.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	tip.visible = true
	_place_item_tip()
	_place_item_tip.call_deferred()                    # again once the new cards have measured themselves

func _place_item_tip() -> void:
	tip.reset_size()
	var m := root.get_viewport().get_mouse_position()
	tip.position = Vector2(clampf(m.x - tip.size.x - 18, 8, 99999), clampf(m.y - 40, 8, root.get_viewport_rect().size.y - tip.size.y - 8))

func _item_card(it: Dictionary, extra: String, equipped := false) -> Control:
	var rarity := clampi(int(it.get("rarity", 0)), 0, 3)
	var col := _rarity_col(it)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", SKIN.flat(Color(0.02, 0.019, 0.018, 0.96), Color(col, 0.7), 1, Vector4(0, 0, 0, 10), 1))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.custom_minimum_size = Vector2(340, 0)
	card.add_child(v)
	if equipped:
		var tag := _label("EQUIPPED", 12, MUTED, false); tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(tag)
	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", SKIN.flat(Color(col.darkened(0.82), 0.95), Color(col, 0.5), 0, Vector4(10, 6, 10, 6), 0))
	var hv := VBoxContainer.new(); hv.add_theme_constant_override("separation", 0)
	head.add_child(hv)
	var base := String(SYS.NAMES.get(String(it.get("slot", "")), ""))
	for line in ([String(it.get("name", "?"))] + ([base] if rarity >= 2 and base != "" else [])):
		var l := _label(line, 18, col)
		l.add_theme_constant_override("outline_size", 3)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hv.add_child(l)
	v.add_child(head)
	var body := func(bb: String):
		var r := _tip_rich(); r.text = "[center]" + bb + "[/center]"; v.add_child(r)
	var sep := func():
		var d := Control.new(); d.custom_minimum_size = Vector2(0, 9)
		d.draw.connect(func(): d.draw_line(Vector2(60, 4), Vector2(d.size.x - 60, 4), Color(col, 0.45), 1.0))
		v.add_child(d)
	var grey := "[color=#8c867c]%s[/color]"
	var props: Array = ["%s" % (grey % String(it.get("slot", "")).capitalize())]
	if float(it.get("dmg", 0)) > 0: props.append(grey % "Physical Damage: " + "[color=#ffffff]%d[/color]" % int(it["dmg"]))
	if float(it.get("spell_power", 0)) > 0: props.append(grey % "Spell Power: " + "[color=#ffffff]%d[/color]" % int(it["spell_power"]))
	if float(it.get("armor", 0)) > 0: props.append(grey % "Armour: " + "[color=#ffffff]%d[/color]" % int(it["armor"]))
	body.call("\n".join(props))
	sep.call()
	body.call(grey % "Requires Level " + "[color=#ffffff]%d[/color]" % maxi(1, int(it.get("level", 1)) - 2) + grey % ("   ·   Item Level %d" % int(it.get("level", 1))))
	var mods: Array = []
	if float(it.get("hp", 0)) > 0: mods.append("+%d to maximum Life" % int(it["hp"]))
	if float(it.get("crit", 0)) > 0: mods.append("+%.1f%% to Critical Strike Chance" % (float(it["crit"]) * 100.0))
	for key in SYS.ATTRS:
		if float(it.get(key, 0)) > 0: mods.append("+%d to %s" % [int(it[key]), String(key).capitalize()])
	if not mods.is_empty():
		sep.call()
		body.call("[color=#%s]%s[/color]" % [MOD_COL.to_html(false), "\n".join(mods)])
	if extra != "":
		sep.call()
		body.call("[font_size=13][color=#9a8c74]%s[/color][/font_size]" % extra)
	return card

func _tip_rich() -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size = Vector2(340, 0)
	r.add_theme_font_override("normal_font", font_r)
	r.add_theme_font_override("bold_font", font)
	r.add_theme_font_size_override("normal_font_size", 15)
	r.add_theme_font_size_override("bold_font_size", 16)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## Character sheet (C). Keep progression, attributes and tabbed stats together.
func _build_character() -> void:
	_clear(char_page)
	var st = dir.state
	var s: Dictionary = st.stats()
	var sheet := VBoxContainer.new()
	sheet.position = Vector2(14, 10)
	sheet.size = char_page.size - Vector2(28, 20)
	sheet.add_theme_constant_override("separation", 8)
	char_page.add_child(sheet)

	var level := _stat_line("Level %d %s" % [st.level, SKILLS.display_name(st.class_id)],
		"%d skill point%s" % [st.skill_points, "" if st.skill_points == 1 else "s"])
	(level.get_child(0) as Label).add_theme_color_override("font_color", GOLD)
	sheet.add_child(level)
	sheet.add_child(_stat_line("Experience", "%d / %d" % [st.xp, st.xp_need()]))
	var xp := ProgressBar.new()
	xp.show_percentage = false
	xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp.max_value = maxf(1.0, float(st.xp_need()))
	xp.value = st.xp
	xp.custom_minimum_size.y = 7
	xp.add_theme_stylebox_override("background", SKIN.flat(Color("100e0d"), GOLD_DIM))
	xp.add_theme_stylebox_override("fill", SKIN.flat(Color("7246ac"), Color("ac84d9"), 1, Vector4.ZERO))
	sheet.add_child(xp)
	sheet.add_child(SKIN.divider(0))

	var attrs := GridContainer.new()
	attrs.columns = 3
	attrs.add_theme_constant_override("h_separation", 8)
	attrs.add_theme_constant_override("v_separation", 5)
	sheet.add_child(attrs)
	for attr in ["strength", "dexterity", "vitality", "intelligence", "wisdom", "charisma"]:
		var plate := PanelContainer.new()
		plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plate.add_theme_stylebox_override("panel",
			SKIN.flat(SKIN.IRON_HI, SKIN.IRON_EDGE, 1, Vector4(8, 2, 8, 2)))
		plate.add_child(_stat_line(attr.capitalize(), str(int(s["attributes"][attr]))))
		attrs.add_child(plate)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	sheet.add_child(tabs)
	for t in [["offense", "Offense"], ["defence", "Defence"], ["journey", "Journey"]]:
		var tid: String = t[0]
		var button := SKIN.tab(t[1], char_tab == tid, 115.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func():
			dir.play("click", -10.0)
			char_tab = tid
			_build_character())
		tabs.add_child(button)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	sheet.add_child(rows)
	for pair in _char_rows(st, s):
		var plate := PanelContainer.new()
		plate.add_theme_stylebox_override("panel",
			SKIN.flat(SKIN.IRON_HI, SKIN.IRON_EDGE, 0, Vector4(9, 1, 9, 1)))
		plate.add_child(_stat_line(str(pair[0]), str(pair[1])))
		rows.add_child(plate)

func _stat_line(caption: String, amount: String) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.custom_minimum_size.y = 26
	var title := _label(caption, 16, Color("b9ac94"), false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_constant_override("outline_size", 0)
	line.add_child(title)
	var value := _label(amount, 17, IVORY, false)
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value.add_theme_constant_override("outline_size", 0)
	line.add_child(value)
	return line

## The rows of the selected character tab, from the same formulas the game uses (stats, armour, skills).
func _char_rows(st, s: Dictionary) -> Array:
	var lvl := int(st.level)
	match char_tab:
		"defence":
			var armor: float = float(s["armor"])
			var dr: float = armor / (armor + 10.0 * lvl + 40.0)
			return [["Life", "%d" % int(s["max_hp"])], ["Mana", "%d" % int(s["max_mp"])], ["Armour", "%d" % int(armor)],
				["Damage reduction (your level)", "%.1f%%" % (dr * 100.0)], ["Mana regeneration", "%.1f / s" % float(s["mana_regen"])],
				["Health potions", "%d" % int(st.potions["health"])], ["Mana potions", "%d" % int(st.potions["mana"])], ["Deaths", "%d" % int(st.deaths)]]
		"journey":
			var done := 0
			for q in st.quests.values():
				if String(q.get("state", "")) == "done": done += 1
			return [["Time played", _hms(st.play_time)], ["Foes slain", "%d" % int(st.kills)], ["Quests completed", "%d" % done],
				["Gold", "%d" % int(st.gold)], ["Items in the bag", "%d" % st.bag.size()], ["Zone", String(st.zone).capitalize()],
				["Unspent skill points", "%d" % int(st.skill_points)], ["Class", SKILLS.display_name(st.class_id)]]
		_:
			var basic := String(st.bar[5]) if st.bar.size() == 8 else ""
			var bd: Dictionary = SKILLS.def(st.class_id, basic) if basic != "" else {}
			var power: float = float(s["spell_power"]) * 1.9 if st.class_id == "mage" else float(s["dmg"]) * 1.8
			var hit := "—"
			if not bd.is_empty(): hit = "%d  (%s)" % [int(round(power * float(bd.get("dmg", 1.0)) * SKILLS.damage_mult(st.rank(basic)))), bd["name"]]
			return [["Weapon damage", "%d" % int(s["dmg"])], ["Spell power", "%d" % int(s["spell_power"])],
				["Primary attack hit", hit], ["Critical chance", "%.1f%%" % (float(s["crit"]) * 100.0)], ["Critical damage", "160%"],
				["Skill damage per rank", "+%d%%" % int(round(SKILLS.RANK_DMG * 100.0))], ["Strength bonus", "+%.1f%% damage" % (0.8 * float(s["attributes"]["strength"]))],
				["Intelligence bonus", "+%.1f%% spells" % ((1.8 if st.class_id == "mage" else 0.6) * float(s["attributes"]["intelligence"]))]]

# ---------------- skill tree (K) ----------------

var sk_panel: Control
var sk_box: Control                 # the tree (one node per skill)
var sk_detail: VBoxContainer
var sk_detail_scroll: ScrollContainer
var sk_selected := ""
var sk_mode := "spellbook"
var sk_tabs: HBoxContainer
var skill_hover: Control
var skill_hover_target: Control

func _build_skills() -> void:
	var w := SKIN.window("wide", "SKILLS")
	sk_panel = w["root"]
	sk_panel.visible = false
	root.add_child(sk_panel)
	root.resized.connect(_place_skills)
	root.resized.connect(_hide_skill_hover)
	sk_panel.visibility_changed.connect(func():
		if not sk_panel.visible:
			_hide_skill_hover())
	(w["close"] as TextureButton).pressed.connect(func(): sk_panel.visible = false; tip.visible = false)
	var content: Control = w["content"]
	var bg := TextureRect.new()
	bg.texture = SKIN.tex("skill_bg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.modulate = Color(1, 1, 1, 0.92)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(bg)
	content.clip_contents = true
	sk_tabs = HBoxContainer.new()
	sk_tabs.position = Vector2(10, 4)
	sk_tabs.add_theme_constant_override("separation", 6)
	content.add_child(sk_tabs)
	sk_box = Control.new()
	sk_box.position = Vector2(10, 46)
	sk_box.size = Vector2(800, content.size.y - 50)
	sk_box.mouse_filter = Control.MOUSE_FILTER_PASS
	content.add_child(sk_box)
	var detail_bg := PanelContainer.new()
	detail_bg.add_theme_stylebox_override("panel", SKIN.tooltip_box())
	detail_bg.position = Vector2(820, 6)
	detail_bg.size = Vector2(content.size.x - 830, content.size.y - 12)
	detail_bg.custom_minimum_size = detail_bg.size
	content.add_child(detail_bg)
	sk_detail_scroll = ScrollContainer.new()
	sk_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	SKIN.style_scroll(sk_detail_scroll)
	detail_bg.add_child(sk_detail_scroll)
	sk_detail = VBoxContainer.new()
	sk_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sk_detail.add_theme_constant_override("separation", 6)
	sk_detail_scroll.add_child(sk_detail)

func _place_skills() -> void:
	if not sk_panel.visible:
		return
	var available := root.get_viewport_rect().size - Vector2(24, 24)
	var fit := minf(1.0, minf(available.x / sk_panel.size.x, available.y / sk_panel.size.y))
	sk_panel.scale = Vector2.ONE * fit
	var remaining := root.get_viewport_rect().size - sk_panel.size * fit
	sk_panel.position = (remaining * .5 - Vector2(0, minf(40.0, remaining.y * .5 - 12.0))).floor()

func toggle_skills() -> void:
	sk_panel.visible = not sk_panel.visible
	if sk_panel.visible:
		inv.visible = false
		char_win.visible = false
		_place_skills()
		refresh_skills()
		sk_detail_scroll.scroll_vertical = 0
	else: tip.visible = false

func refresh_skills() -> void:
	_hide_skill_hover()
	_clear(sk_tabs)
	for mode in [["spellbook", "Spellbook"], ["talents", "Talent Tree"]]:
		var id: String = mode[0]
		var tab := SKIN.tab(mode[1], sk_mode == id, 162.0)
		tab.pressed.connect(func():
			sk_mode = id
			refresh_skills())
		sk_tabs.add_child(tab)
	_clear(sk_box)
	var st = dir.state
	var defs: Array = SKILLS.defs(st.class_id)
	if sk_selected == "" or SKILLS.def(st.class_id, sk_selected).is_empty(): sk_selected = String(defs[0]["id"])
	if sk_mode == "spellbook":
		var entries := defs.duplicate()
		for id in st.skills:
			var lore := SKILLS.lore_def(String(id))
			if not lore.is_empty():
				entries.append(lore)
		_build_spellbook(entries)
	else:
		if SKILLS.def(st.class_id, sk_selected).get("lorecast", false):
			sk_selected = String(defs[0]["id"])
		_build_talent_tree(defs)
	_refresh_skill_detail()

func _build_talent_tree(defs: Array) -> void:
	var st = dir.state
	# Tiers run left to right by unlock level.
	var tiers := {}
	for d in defs:
		var u := int(d["unlock"])
		if not tiers.has(u): tiers[u] = []
		tiers[u].append(d)
	var levels := tiers.keys(); levels.sort()
	var col_w := sk_box.size.x / float(levels.size())
	var node_sz := 86.0
	var centers := {}
	for ci in levels.size():
		var list: Array = tiers[levels[ci]]
		var x := col_w * (ci + 0.5)
		var lv := _label("Level %d" % levels[ci], 15, GOLD if st.level >= int(levels[ci]) else MUTED)
		lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lv.position = Vector2(x - 60, 8); lv.size = Vector2(120, 22)
		sk_box.add_child(lv)
		for ri in list.size():
			var y := sk_box.size.y * (0.5 if list.size() == 1 else (0.3 + 0.42 * ri)) - 8
			centers[list[ri]["id"]] = Vector2(x, y)
	# connectors: each tier links to the next (drawn first, under the nodes)
	var links := Control.new()
	links.set_anchors_preset(Control.PRESET_FULL_RECT)
	links.mouse_filter = Control.MOUSE_FILTER_IGNORE
	links.draw.connect(func():
		for ci in levels.size() - 1:
			for a in tiers[levels[ci]]:
				for b in tiers[levels[ci + 1]]:
					var p0: Vector2 = centers[a["id"]] + Vector2(node_sz * 0.5, 0)
					var p1: Vector2 = centers[b["id"]] - Vector2(node_sz * 0.5, 0)
					var lit: bool = st.rank(String(b["id"])) > 0
					links.draw_line(p0, p1, Color(0.06, 0.05, 0.04, 0.9), 8.0)
					links.draw_line(p0, p1, Color("d9b46a") if lit else Color(0.42, 0.36, 0.27), 3.0)
					for k in [0.0, 1.0]: links.draw_circle(p0.lerp(p1, k), 5.0, Color("b88a45") if lit else Color(0.35, 0.3, 0.24)))
	sk_box.add_child(links)
	for d in defs:
		var id: String = d["id"]
		var r: int = st.rank(id)
		var c: Vector2 = centers[id]
		var node := TextureButton.new()
		node.texture_normal = SKIN.tex("node_locked" if r == 0 else ("node_master" if r >= SKILLS.MAX_RANK else "node_open"))
		node.ignore_texture_size = true
		node.stretch_mode = TextureButton.STRETCH_SCALE
		node.position = c - Vector2(node_sz, node_sz) * 0.5
		node.size = Vector2(node_sz, node_sz)
		node.focus_mode = Control.FOCUS_NONE
		node.name = "node_" + id
		var ic := TextureRect.new()
		ic.texture = d.get("icon_texture")
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_SCALE
		ic.position = Vector2(14, 14); ic.size = Vector2(node_sz - 28, node_sz - 28)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if r == 0: ic.modulate = Color(0.38, 0.38, 0.38)
		node.add_child(ic)
		if id == sk_selected:
			var sel := Control.new()
			sel.set_anchors_preset(Control.PRESET_FULL_RECT)
			sel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sel.draw.connect(func(): sel.draw_rect(Rect2(Vector2(-4, -4), sel.size + Vector2(8, 8)), Color(1.0, 0.85, 0.45, 0.95), false, 3.0))
			node.add_child(sel)
		_bind_skill_entry(node, id)
		node.mouse_entered.connect(func(): node.modulate = Color(1.18, 1.12, 1.0))
		node.mouse_exited.connect(func(): node.modulate = Color.WHITE)
		sk_box.add_child(node)
		var nm := _label(String(d["name"]), 15, IVORY if r > 0 else MUTED)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.position = c + Vector2(-80, node_sz * 0.5 + 2); nm.size = Vector2(160, 20)
		sk_box.add_child(nm)
		var pips := HBoxContainer.new()
		pips.add_theme_constant_override("separation", 1)
		pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for k in SKILLS.MAX_RANK:
			var pip := TextureRect.new()
			pip.texture = SKIN.tex("pip_on" if k < r else "pip_off")
			pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pip.custom_minimum_size = Vector2(16, 16)
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pips.add_child(pip)
		pips.position = c + Vector2(-42.5, node_sz * 0.5 + 24)
		sk_box.add_child(pips)
	var hint := _label("Hover to inspect  ·  click to select an upgrade", 14, MUTED, false)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(0, sk_box.size.y - 28); hint.size = Vector2(sk_box.size.x, 22)
	sk_box.add_child(hint)
func _build_spellbook(defs: Array) -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	SKIN.style_scroll(scroll)
	sk_box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	for data in defs:
		var id: String = data["id"]
		var rank: int = dir.state.rank(id)
		var row := SKIN.tab(str(data["name"]), sk_selected == id, 300.0)
		row.name = "spell_" + id
		row.custom_minimum_size.y = 46
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.icon = data.get("icon_texture")
		row.add_theme_constant_override("icon_max_width", 34)
		row.add_theme_constant_override("h_separation", 12)
		list.add_child(row)
		var status := _label("Rank %d / %d" % [rank, SKILLS.MAX_RANK] if rank > 0
			else "Level %d" % int(data["unlock"]), 15, IVORY if rank > 0 else MUTED, false)
		status.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		status.offset_right = -16
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(status)
		_bind_skill_entry(row, id)

func _bind_skill_entry(entry: BaseButton, id: String) -> void:
	entry.pressed.connect(func():
		dir.play("click", -10.0)
		sk_selected = id
		refresh_skills()
		sk_detail_scroll.scroll_vertical = 0)
	entry.mouse_entered.connect(func(): _show_skill_hover(entry, id))
	entry.mouse_exited.connect(func():
		if skill_hover_target == entry:
			_hide_skill_hover())

func _show_skill_hover(entry: Control, id: String) -> void:
	_hide_skill_hover()
	if not entry.is_visible_in_tree() or not sk_panel.visible:
		return
	var data: Dictionary = dir.skill_def(id)
	var rank: int = dir.state.rank(id)
	var hit: Vector2i = dir.skill_damage_range(data, id) if SKILL_CARD.deals_damage(data) else Vector2i.ZERO
	var card := SKILL_CARD.new()
	card.z_index = 40
	root.add_child(card)
	skill_hover = card
	skill_hover_target = entry
	card.configure_detail(data, data.get("icon_texture"), dir.state.class_id, hit, rank, SKILLS.MAX_RANK, 358.0)
	card.name = "SkillHoverTooltip"
	_place_skill_hover(card, entry)
	await get_tree().process_frame
	if is_instance_valid(card) and skill_hover == card and is_instance_valid(entry):
		_place_skill_hover(card, entry)

func _place_skill_hover(card: Control, entry: Control) -> void:
	var bounds := root.get_viewport_rect().size
	var target := entry.get_global_rect()
	var extent := card.custom_minimum_size
	var x := target.end.x + 12.0
	if x + extent.x > bounds.x - 10.0:
		x = target.position.x - extent.x - 12.0
	card.position = Vector2(clampf(x, 10.0, maxf(10.0, bounds.x - extent.x - 10.0)),
		clampf(target.get_center().y - extent.y * .5, 10.0, maxf(10.0, bounds.y - extent.y - 10.0)))

func _hide_skill_hover() -> void:
	if is_instance_valid(skill_hover):
		root.remove_child(skill_hover)
		skill_hover.queue_free()
	skill_hover = null
	skill_hover_target = null


func _refresh_skill_detail() -> void:
	_clear(sk_detail)
	var st = dir.state
	var id := sk_selected
	var d: Dictionary = SKILLS.def(st.class_id, id)
	var r: int = st.rank(id)
	var selected := _label(str(d["name"]), 22, GOLD)
	selected.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sk_detail.add_child(selected)
	var status := HBoxContainer.new()
	status.alignment = BoxContainer.ALIGNMENT_CENTER
	status.add_theme_constant_override("separation", 18)
	sk_detail.add_child(status)
	status.add_child(_label("Points: %d" % st.skill_points, 17, Color("c9a8ff") if st.skill_points > 0 else MUTED))
	if r == 0:
		status.add_child(_label("Unlocks at level %d" % int(d["unlock"]), 16, MUTED, false))
	elif d.get("basic", false):
		status.add_child(_label("Primary attack", 16, IVORY, false))
	if r > 0:
		status.add_child(_label("Rank %d / %d" % [r, SKILLS.MAX_RANK], 16, IVORY, false))
	sk_detail.add_child(SKIN.divider(0))
	var up := _button("Rank up  (+14% damage)" if r > 0 else "Not learned yet", func():
		var why: String = st.rank_up(id)
		if why != "": toast(why, Color("ff7a6a"), 1.4, 18)
		refresh_skills(); dir.autosave(), 380.0)
	up.custom_minimum_size = Vector2(380, 46)
	up.disabled = r == 0 or r >= SKILLS.MAX_RANK or st.skill_points <= 0
	up.name = "rank_up"
	sk_detail.add_child(up)
	sk_detail.add_child(_label("Upgrade at rank %d — choose one:" % SKILLS.MOD_RANK, 15, MUTED, false))
	for m in d.get("mods", []):
		var chosen: bool = st.skill_mod(id) == m["id"]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(380, 60)
		b.text = ("✓ " if chosen else "") + String(m["name"]) + "\n" + String(m["desc"])
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_override("font", font_r)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", Color("ffe7a8") if chosen else IVORY)
		b.add_theme_color_override("font_hover_color", Color("ffe7a8"))
		b.add_theme_color_override("font_disabled_color", Color(0.55, 0.52, 0.46))
		var sb := SKIN.box("choice_on" if chosen else "choice", Vector4(26, 18, 26, 18), Vector4(26, 8, 26, 8), false)
		for s in ["normal", "hover", "pressed", "hover_pressed", "disabled"]: b.add_theme_stylebox_override(s, sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.disabled = r < SKILLS.MOD_RANK
		b.pressed.connect(func():
			var why: String = st.choose_mod(id, m["id"])
			if why != "": toast(why, Color("ff7a6a"), 1.4, 18)
			dir.play("click", -10.0); refresh_skills(); dir.autosave())
		sk_detail.add_child(b)

# ---------------- death / pause / options / epilogue ----------------

func show_death() -> void:
	inv.visible = false
	char_win.visible = false
	sk_panel.visible = false
	var v := _modal("death", 600.0)
	var t := _label("YOU HAVE FALLEN", 40, Color("d8463a"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := _label("The wood claims another name. Crownsfall will remember yours.", 17, IVORY, false)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; s.custom_minimum_size = Vector2(480, 0)
	v.add_child(s)
	v.add_child(_centered(SKIN.divider(420)))
	v.add_child(_centered(_button("Rise again in Crownsfall", func(): close_panel(); dir.respawn(), 440.0)))

func toggle_pause() -> void:
	if panel_kind in ["pause", "options"]: close_panel(); return
	if panel_kind == "death": return
	if panel != null or inv.visible or char_win.visible or sk_panel.visible: close_panel(); inv.visible = false; char_win.visible = false; sk_panel.visible = false; tip.visible = false; return
	_open_pause()

func _open_pause() -> void:
	var v := _modal("pause", 480.0, "PAUSED")
	var st = dir.state
	var info := _label("%s · Level %d %s · %s played" % [st.hero_name, st.level, SKILLS.display_name(st.class_id), _hms(st.play_time)], 15, MUTED, false)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(info)
	for b in [["Resume", func(): close_panel()], ["Options", func(): open_options("game")],
			["Key Bindings", func(): close_panel(); dir.lab.hud.toggle_bind_menu()],
			["Save and Exit to Title", func(): dir.autosave(); get_tree().paused = false; get_tree().change_scene_to_file("res://scenes/title.tscn")],
			["Save and Quit", func(): dir.autosave(); get_tree().quit()]]:
		v.add_child(_centered(_button(b[0], b[1], 400.0)))
	_pause_tree()

func _pause_tree() -> void:
	get_tree().paused = true
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS

## Options (from the pause menu): Game, Display, Controls and Profile (player settings), on painted tabs.
func open_options(tab := "game") -> void:
	var v := _modal("options", 760.0, "OPTIONS")
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 6)
	for t in [["game", "Game"], ["display", "Display"], ["controls", "Controls"], ["profile", "Profile"]]:
		var b := SKIN.tab(t[1], tab == t[0], 160.0)
		var id: String = t[0]
		b.pressed.connect(func(): dir.play("click", -10.0); open_options(id))
		tabs.add_child(b)
	v.add_child(tabs)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	body.custom_minimum_size = Vector2(660, 330)
	v.add_child(body)
	var cf: ConfigFile = SAVE.open()
	match tab:
		"game":
			body.add_child(_setting_slider("Master volume", db_to_linear(AudioServer.get_bus_volume_db(0)), 0.0, 1.0, func(x):
				AudioServer.set_bus_volume_db(0, linear_to_db(maxf(x, 0.0001))); _save_settings(), func(x): return "%d%%" % int(round(x * 100))))
			var combine := SKIN.checkbox("Combine move, interact and primary attack on the left mouse button")
			combine.button_pressed = dir.lab.hud.kb.combine_move_attack
			combine.toggled.connect(func(on): dir.lab.hud.kb.combine_move_attack = on; dir.lab.hud.kb.save_to_disk())
			body.add_child(combine)
			var auto := SKIN.checkbox("Pick up gold automatically")
			auto.button_pressed = bool(cf.get_value("settings", "auto_gold", true))
			auto.toggled.connect(func(on): dir.auto_gold = on; _set_setting("auto_gold", on))
			body.add_child(auto)
		"display":
			var fs := SKIN.checkbox("Fullscreen")
			fs.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			fs.toggled.connect(func(on):
				if DisplayServer.get_name() != "headless": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
				_set_setting("fullscreen", on))
			body.add_child(fs)
			var vs := SKIN.checkbox("Vertical sync")
			vs.button_pressed = bool(cf.get_value("settings", "vsync", true))
			vs.toggled.connect(func(on):
				if DisplayServer.get_name() != "headless": DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if on else DisplayServer.VSYNC_DISABLED)
				_set_setting("vsync", on))
			body.add_child(vs)
			body.add_child(_setting_slider("Frame rate limit", float(cf.get_value("settings", "max_fps", 0)), 0.0, 240.0, func(x):
				Engine.max_fps = int(x); _set_setting("max_fps", int(x)), func(x): return "Unlimited" if int(x) == 0 else "%d fps" % int(x), 30.0))
		"controls":
			var l := _label("Every action can be bound to two keys or mouse buttons.", 16, IVORY, false)
			body.add_child(l)
			body.add_child(_button("Open Key Bindings", func(): close_panel(); dir.lab.hud.toggle_bind_menu(), 360.0))
			var keys := _label("I  Equipment   ·   C  Character   ·   K  Skills   ·   M  Map   ·   Esc  Menu   ·   F1  Key bindings", 15, MUTED, false)
			body.add_child(keys)
		"profile":
			var st = dir.state
			body.add_child(_label("Hero name", 17, GOLD))
			var name_edit := _line_edit(String(st.hero_name))
			name_edit.text_submitted.connect(func(t): _rename(name_edit))
			body.add_child(name_edit)
			body.add_child(_button("Rename", func(): _rename(name_edit), 260.0))
			body.add_child(_label("%s · Level %d · %s played" % [SKILLS.display_name(st.class_id), st.level, _hms(st.play_time)], 16, MUTED, false))
	v.add_child(_centered(SKIN.divider(560)))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	row.add_child(_button("Back", func(): _open_pause(), 260.0))
	row.add_child(_button("Resume", func(): close_panel(), 260.0))
	v.add_child(row)
	_pause_tree()

func _line_edit(text: String) -> LineEdit:
	var e := LineEdit.new()
	e.text = text
	e.max_length = 24
	e.custom_minimum_size = Vector2(420, 46)
	e.add_theme_font_override("font", font)
	e.add_theme_font_size_override("font_size", 20)
	e.add_theme_color_override("font_color", IVORY)
	var sb := SKIN.box("button_pressed", Vector4(30, 12, 30, 12), Vector4(30, 8, 30, 8))
	e.add_theme_stylebox_override("normal", sb)
	e.add_theme_stylebox_override("focus", SKIN.box("button_hover", Vector4(30, 12, 30, 12), Vector4(30, 8, 30, 8)))
	return e

func _rename(e: LineEdit) -> void:
	var t := e.text.strip_edges().left(24)
	if t == "": toast("Your hero needs a name", Color("ff7a6a"), 1.4, 18); return
	dir.state.hero_name = t
	dir.autosave()
	toast("You are now known as %s" % t, GOLD, 1.6, 20)

func _setting_slider(title: String, value: float, lo: float, hi: float, on_change: Callable, fmt: Callable, step := 0.05) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var l := _label(title, 17, IVORY, false)
	l.custom_minimum_size = Vector2(190, 0)
	row.add_child(l)
	var s := SKIN.slider(320.0)
	s.min_value = lo; s.max_value = hi; s.step = step
	s.value = value
	row.add_child(s)
	var val := _label(fmt.call(value), 16, GOLD)
	row.add_child(val)
	s.value_changed.connect(func(x): val.text = fmt.call(x); on_change.call(x))
	return row

func _set_setting(key: String, value) -> void:
	var cf: ConfigFile = SAVE.open()
	cf.set_value("settings", key, value)
	SAVE.commit(cf)

func _save_settings() -> void:
	var cf: ConfigFile = SAVE.open()
	cf.set_value("settings", "volume", db_to_linear(AudioServer.get_bus_volume_db(0)))
	SAVE.commit(cf)

func _hms(t: float) -> String:
	return "%dh %02dm" % [int(t) / 3600, (int(t) / 60) % 60]

## Chapter complete: title, the chapter's own lines (quests.json "epilogue"), the hero's totals.
func show_epilogue(ep: Dictionary = {}) -> void:
	var v := _modal("epilogue", 700.0, String(ep.get("chapter", "CHAPTER COMPLETE")))
	var t := _label(String(ep.get("title", "THE WHISPERWOOD IS FREE")), 34, GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var st = dir.state
	var lines: Array = ep.get("lines", ["You have completed this chapter of Age of the Lost."]).duplicate()
	lines.insert(1 if lines.size() > 1 else lines.size(), "Level %d · %d foes slain · %d deaths · %s" % [st.level, st.kills, st.deaths, _hms(st.play_time)])
	for line in lines:
		var l := _label(String(line), 18, IVORY, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(600, 0)
		v.add_child(l)
	v.add_child(_centered(_button("Continue playing", func(): close_panel(), 440.0)))
