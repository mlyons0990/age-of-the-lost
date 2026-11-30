extends Control
## Left-docked Grimoire. Shares the equipment panel dimensions; no mirrored bar.
const GD := preload("res://scripts/game_data.gd")
const Ranks := preload("res://scripts/mage_spell_ranks.gd")
const Resolver := preload("res://scripts/effect_resolver.gd")
const SpellTooltip := preload("res://scripts/spell_tooltip.gd")
const InventoryPanel := preload("res://scripts/inventory_panel.gd")
const BASE := InventoryPanel.BASE
const GOLD := Color("d5c09a")
var ui: CanvasLayer
var frame: Control
var entries: GridContainer
var heading: Label
var status: Label
var tabs: VBoxContainer
var category := "general"
var query := ""
var font: Font

func _ready() -> void:
	# Ignore the transparent area so native drag/drop reaches the real HUD.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame=InventoryPanel.Frame.new()
	frame.size=BASE
	frame.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(frame)
	font=load("res://assets/fonts/Cinzel-Regular.ttf") as Font
	var title:=Label.new()
	title.text="THE GRIMOIRE"; title.position=Vector2(70,32); title.size=Vector2(540,40)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",27); title.add_theme_color_override("font_color",GOLD)
	if font!=null: title.add_theme_font_override("font",font)
	frame.add_child(title)
	var close: Button=ui._button("×",ui.close_page,Vector2(36,36))
	close.position=Vector2(625,15); frame.add_child(close)
	heading=Label.new(); heading.position=Vector2(42,85); heading.size=Vector2(515,34)
	heading.add_theme_color_override("font_color",GOLD); heading.add_theme_font_size_override("font_size",19)
	frame.add_child(heading)
	var search:=LineEdit.new(); search.position=Vector2(42,124); search.size=Vector2(510,38)
	search.placeholder_text="Search abilities"; search.clear_button_enabled=true
	search.text_changed.connect(func(value: String) -> void: query=value; refresh())
	frame.add_child(search)
	var scroll:=ScrollContainer.new(); scroll.position=Vector2(36,178); scroll.size=Vector2(552,650)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; frame.add_child(scroll)
	entries=GridContainer.new(); entries.columns=2; entries.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	entries.add_theme_constant_override("h_separation",8); entries.add_theme_constant_override("v_separation",12)
	scroll.add_child(entries)
	tabs=VBoxContainer.new(); tabs.position=Vector2(592,120); tabs.size=Vector2(78,640); frame.add_child(tabs)
	status=Label.new(); status.position=Vector2(40,856); status.size=Vector2(560,100)
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_color_override("font_color",GOLD); frame.add_child(status)
	ui.status_label=status
	get_viewport().size_changed.connect(layout)
	layout(); refresh()

func layout() -> void:
	var v:=get_viewport_rect().size
	# Keep the original action bar clear at the bottom even on compact displays.
	var factor:=minf(1.0,minf((v.y-150.0)/BASE.y,v.x*0.45/BASE.x))
	factor=maxf(0.1,factor)
	frame.scale=Vector2.ONE*factor
	frame.position=Vector2(12,12)

func spec_for(id: String) -> String:
	for key in GD.specs_for(ui.player.class_id):
		if GD.SPECS[key].skill.id==id: return key
	return ""

func select_category(key: String) -> void:
	category=key; refresh()

func refresh() -> void:
	if not is_instance_valid(entries): return
	for child in entries.get_children(): entries.remove_child(child); child.queue_free()
	for child in tabs.get_children(): tabs.remove_child(child); child.queue_free()
	add_tab("general","General","")
	for key in GD.specs_for(ui.player.class_id):
		add_tab(key,String(GD.SPECS[key].name),String(GD.SPECS[key].skill.id))
	heading.text=ui.player.hero_name+"  /  "+("General" if category=="general" else String(GD.SPECS[category].name))
	for id in GD.visible_spells(ui.player.class_id):
		var sk: Dictionary=ui.player.known_definition(id)
		var spec:=spec_for(id)
		if category=="general" and not spec.is_empty(): continue
		if category!="general" and spec!=category: continue
		if not query.is_empty() and not String(sk.name).to_lower().contains(query.to_lower()): continue
		add_entry(id,sk)
	# Actual acquired advanced training, not an invented base-class passive.
	if category==ui.player.spec and GD.SPECS.has(category):
		for training in GD.SPECS[category].advanced:
			if training.id==ui.player.adv and (query.is_empty() or String(training.name).to_lower().contains(query.to_lower())):
				add_passive(training)
	status.text="Drag learned square icons onto the actual skill bar.  › opens learned ranks.  Circular icons are passive training."
	if entries.get_child_count()==0: status.text="No abilities match this filter."

func add_tab(key: String, label: String, id: String) -> void:
	var b:=Button.new(); b.custom_minimum_size=Vector2(74,74)
	b.text=label if id.is_empty() else ""
	if not id.is_empty(): b.icon=ui._icon(id); b.expand_icon=true
	b.tooltip_text=label+(" (not selected)" if key!="general" and key!=ui.player.spec else "")
	b.modulate=Color.WHITE if category==key else Color("aca394")
	b.add_theme_font_size_override("font_size",12)
	b.pressed.connect(func() -> void: select_category(key)); tabs.add_child(b)

func add_entry(id: String, sk: Dictionary) -> void:
	var learned: bool=GD.unlocked(ui.player,id)
	var row:=HBoxContainer.new(); row.custom_minimum_size=Vector2(260,78); row.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	entries.add_child(row)
	var icon:=SpellIcon.new(); icon.book=self; icon.spell_id=id; icon.learned=learned
	icon.texture=ui._icon(String(sk.get("variant",id))); icon.custom_minimum_size=Vector2(60,60)
	row.add_child(icon)
	var body:=VBoxContainer.new(); body.custom_minimum_size.x=136; body.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(body)
	var label:=Label.new(); label.text=sk.name; label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color",GOLD if learned else Color("918c80"))
	label.add_theme_font_size_override("font_size",16); body.add_child(label)
	var rank_label:=Label.new(); rank_label.text=("Rank %d" % int(sk.spell_rank) if sk.has("spell_rank") else "Active") if learned else "Locked"
	rank_label.add_theme_font_size_override("font_size",13); body.add_child(rank_label)
	icon.tooltip_text=String(sk.desc)+"\n%.1f Mana · %.2fs cooldown\n" % [ui.player.spell_mana_cost(sk),float(sk.cd)*(1.0-clampf(float(ui.player.mods().cdr),0.0,0.6))]+Resolver.summary(sk,ui.player.stats(),ui.player.damage_multiplier(sk))
	if not learned:
		icon.tooltip_text+="\nRequires level %d" % int(sk.get("level",1))
		if not spec_for(id).is_empty(): icon.tooltip_text+=" · "+String(GD.SPECS[spec_for(id)].name)
		if sk.has("discovery"): icon.tooltip_text+=" · recovered plaza memory"
	if learned and sk.has("spell_rank"):
		var arrow:=MenuButton.new(); arrow.text="›"; arrow.custom_minimum_size=Vector2(30,36)
		row.add_child(arrow)
		var pop:=arrow.get_popup()
		pop.add_radio_check_item("Highest learned rank",0)
		var preference: int=int(ui.player.spell_ranks.get(id,0))
		pop.set_item_checked(0,preference==0)
		for rank in range(1,Ranks.maximum_rank(ui.player.level)+1):
			var preview: Dictionary=ui.player.preview_spell_rank(id,rank)
			var cost: float=ui.player.spell_mana_cost(preview)
			pop.add_radio_check_item("Rank %d  ·  %.1f Mana" % [rank,cost],rank)
			pop.set_item_checked(pop.get_item_index(rank),preference==rank)
		pop.id_pressed.connect(func(rank: int) -> void:
			if ui.player.set_spell_rank(id,rank): refresh.call_deferred()
			else: status.text="Rank could not be saved.")

func add_passive(training: Dictionary) -> void:
	var row:=HBoxContainer.new(); row.custom_minimum_size=Vector2(260,78); entries.add_child(row)
	var icon:=SpellIcon.new(); icon.passive=true; icon.learned=true
	icon.book=self
	icon.texture=ui._icon(String(training.id)); icon.custom_minimum_size=Vector2(60,60)
	icon.passive_definition=training.duplicate(true); icon.tooltip_text=training.desc; row.add_child(icon)
	var label:=Label.new(); label.text=String(training.name)+"\nPassive training"
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size",15); label.add_theme_color_override("font_color",GOLD); row.add_child(label)

class SpellIcon extends Control:
	var book: Control
	var spell_id := ""
	var learned := false
	var passive := false
	var texture: Texture2D
	var passive_definition := {}
	func _make_custom_tooltip(_text: String) -> Object:
		if not is_instance_valid(book): return null
		var sk: Dictionary = passive_definition if passive else book.ui.player.known_definition(spell_id)
		return SpellTooltip.for_player(book.ui.player,sk,learned,texture,passive)
	func _ready() -> void:
		mouse_filter=Control.MOUSE_FILTER_STOP
	func _draw() -> void:
		var tint:=Color.WHITE if learned else Color(0.45,0.45,0.45)
		var rect:=Rect2(Vector2(3,3),size-Vector2(6,6))
		if passive:
			var center:=size*0.5
			var radius:=minf(size.x,size.y)*0.5-3.0
			draw_circle(center,radius,Color("242226"))
			if texture!=null:
				var points:=PackedVector2Array(); var uvs:=PackedVector2Array()
				for i in range(40):
					var v:=Vector2.from_angle(TAU*float(i)/40.0)
					points.append(center+v*radius); uvs.append(Vector2(0.5,0.5)+v*0.5)
				var colors:=PackedColorArray()
				for i in points.size(): colors.append(tint)
				draw_polygon(points,colors,uvs,texture)
			draw_arc(center,radius,0.0,TAU,40,Color("a58b5e"),2.0,true)
		else:
			draw_rect(rect,Color("111318"))
			if texture!=null: draw_texture_rect(texture,rect,false,tint)
			draw_rect(rect,Color("a58b5e"),false,2.0)
	func _get_drag_data(_at: Vector2) -> Variant:
		if passive or not learned or not is_instance_valid(book) or not GD.unlocked(book.ui.player,spell_id): return null
		var preview:=TextureRect.new(); preview.texture=texture; preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		preview.size=Vector2(48,48); preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
		set_drag_preview(preview)
		return {"kind":"spellbook_spell","id":spell_id}
