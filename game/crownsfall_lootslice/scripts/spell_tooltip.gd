extends PanelContainer
## Shared native custom tooltip for spellbook icons and real action-bar buttons.
const GD := preload("res://scripts/game_data.gd")
const Resolver := preload("res://scripts/effect_resolver.gd")
const Schools := preload("res://scripts/damage_schools.gd")
const CINZEL := preload("res://assets/fonts/Cinzel-Regular.ttf")
const LATO := preload("res://assets/fonts/Lato-Regular.ttf")
const GOLD := Color("d5c09a")
const BODY := Color("eee6d7")
const MUTED := Color("afa79a")
var body: VBoxContainer

static func model(sk: Dictionary, stats: Dictionary, multiplier: float, cost: float, learned: bool, spec_name := "", passive := false) -> Dictionary:
	var kind := String(sk.get("type","passive" if passive else "ability"))
	var school := String(sk.get("school","physical"))
	var id := String(sk.get("id",""))
	var kinds := {"arc":"Melee sweep","melee":"Melee strike","dash":"Charge","buff":"Battle cry","nova":"Area spell","cone":"Cone attack","ground":"Ground targeted","projectile":"Projectile","blink":"Mobility","ward":"Protection","aura":"Toggle aura"}
	var m := {"name":String(sk.get("name","Unknown ability")),"description":String(sk.get("desc","")),"classification":"Passive training" if passive else school.capitalize()+" · "+String(kinds.get(kind,kind.capitalize())),"rank":int(sk.get("spell_rank",0)),"school":school,"learned":learned,"rows":[],"requirements":[]}
	if not learned:
		m.requirements.append("Requires level %d" % int(sk.get("level",1)))
		if not spec_name.is_empty(): m.requirements.append("Specialization: "+spec_name)
		if sk.has("discovery"): m.requirements.append("Recover the plaza stone memory")
	if passive: return m
	var rows: Array=m.rows
	# Descriptions describe behavior, not stale base values duplicated in rows.
	var descriptions := {"cinder_thread":"Launch a narrow fire projectile. Restore Mana on the first successful hit per cast.","slash":"Strike swiftly and restore Mana on the first successful hit.","glacial_stitch":"Pierce enemies and slow them. Two successful hits within six seconds briefly freeze the target; elites resist the duration.","rally":"Restore life and temporarily increase damage.","starfall_script":"Mark a circle with arcane energy that strikes after a delay. Damage snapshots at activation.","harvest":"Repel enemies and recover life for each target hit.","winter_crown":"Release a freezing nova. Elites resist the stun duration."}
	if descriptions.has(id): m.description=descriptions[id]
	var packet:=Resolver.snapshot(sk,stats,multiplier)
	if cost>0.0: rows.append(["Mana cost","%.1f" % cost,Color("8cafff")])
	elif kind!="aura": rows.append(["Mana cost","Free",Color("8cafff")])
	var cooldown:=float(sk.get("cd",0.0))*(1.0-clampf(float(stats.get("m",{}).get("cdr",0.0)),0.0,0.6))
	if sk.get("id","")=="slash": cooldown/=clampf(1.0+float(stats.get("attack_speed_additive",0.0)),1.0,3.0)
	if cooldown>0.0: rows.append(["Cooldown","%.2f s" % cooldown,BODY])
	var cast:=float(sk.get("cast_time",0.0))
	if sk.get("scaling","weapon")=="spell": cast/=clampf(1.0+float(stats.get("cast_speed_additive",0.0)),1.0,3.0)
	rows.append(["Cast time","Instant" if cast<=0.0 else "%.2f s" % cast,BODY])
	var reach:=float(sk.get("range",7.0 if kind=="ground" else 0.0))
	if reach>0.0: rows.append(["Range","%.1f units" % reach,BODY])
	if float(sk.get("radius",0.0))>0.0: rows.append(["Radius","%.1f units" % float(sk.radius),BODY])
	if float(packet.direct)>0.0:
		rows.append(["Pulse damage" if kind=="aura" else "Damage (non-crit)","%.0f–%.0f" % [packet.direct*0.9,packet.direct*1.1],Schools.color_for(school)])
	for element in packet.added_damage:
		var amount:=float(packet.added_damage[element])
		if amount>0: rows.append(["Added "+String(element),"%.0f–%.0f" % [amount*0.9,amount*1.1],Schools.color_for(element)])
	if packet.burn_dps>0.0: rows.append(["Burn · %.1fs" % packet.burn_duration,"%.1f/s" % packet.burn_dps,Schools.color_for("fire")])
	if packet.mana_gain>0.0: rows.append(["Mana on first hit","%.0f" % packet.mana_gain,Color("8cafff")])
	if kind=="ward": rows.append(["Absorption · %.1fs" % float(sk.duration),str(Resolver.ward_capacity(sk,stats)),GOLD])
	if kind=="aura":
		rows.append(["Upkeep","%.2f Mana/s" % (float(sk.pulse_cost)/maxf(0.01,float(sk.pulse_interval))),Color("8cafff")])
		rows.append(["Pulse interval","%.2f s" % float(sk.pulse_interval),BODY])
		rows.append(["Natural Mana regen","%.0f%%" % (100.0*float(sk.get("regen_multiplier",1.0))),MUTED])
		if float(sk.get("burn_extension",0.0))>0.0: rows.append(["Burn extension","+%.2fs (cap 4s)" % float(sk.burn_extension),GOLD])
	if kind=="buff":
		rows.append(["Life restored","%.0f%%" % (100.0*(float(sk.get("heal",0))+float(stats.get("m",{}).get("rally_heal",0)))),Color("a9cb94")])
		rows.append(["Damage buff · %.1fs" % float(sk.duration),"+%.0f%%" % (100.0*float(sk.get("dmg_buff",0))),GOLD])
	if sk.has("heal_per_hit"): rows.append(["Life per target hit","%.0f%%" % (100.0*float(sk.heal_per_hit)),Color("a9cb94")])
	if packet.slow>0.0: rows.append(["Slow · %.1fs" % packet.slow_duration,"%.0f%%" % (packet.slow*100),Schools.color_for("frost")])
	if packet.stun>0.0: rows.append(["Base stun","%.1f s" % packet.stun,BODY])
	if id=="glacial_stitch": rows.append(["Freeze on second hit","0.75s / 0.35s elite",Schools.color_for("frost")])
	if kind=="dash": rows.append(["Invulnerability","0.35 s",BODY])
	if sk.has("pierce"): rows.append(["Targets pierced",str(sk.pierce),BODY])
	if float(sk.get("delay",0.0))>0.0: rows.append(["Impact delay","%.2f s" % float(sk.delay),BODY])
	return m

static func for_player(player: Node, sk: Dictionary, learned: bool, icon: Texture2D=null, passive:=false) -> Control:
	var spec_name:=""
	for key in GD.SPECS:
		if GD.SPECS[key].skill.id==sk.get("id",""): spec_name=GD.SPECS[key].name
	var m: Dictionary
	if passive: m=model(sk,{},1.0,0.0,learned,spec_name,true)
	else:
		var display:=sk.duplicate(true)
		var stats: Dictionary=player.stats()
		if display.get("type","")=="nova" and GD.SPECS.has(player.spec) and GD.SPECS[player.spec].skill.id==display.id:
			display.radius=float(display.radius)*(1.0+float(stats.get("m",{}).get("spec_radius",0.0)))
		m=model(display,stats,player.damage_multiplier(sk),player.spell_mana_cost(sk),learned,spec_name)
		if display.get("type","")=="aura":
			if player.mastery.has("siphon_embers"): m.rows.append(["Aura healing","2% dealt (3% life/s cap)",Color("a9cb94")])
			if player.mastery.has("cinder_bloom"): m.rows.append(["Burning kills","Create bounded fire patches",GOLD])
	var result:=new()
	result.build(m,icon)
	return result

func line(text: String, size_px: int, color: Color, font: Font=LATO) -> Label:
	var l:=Label.new(); l.text=text; l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",size_px); l.add_theme_color_override("font_color",color)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

## Original vector ornamentation: no borrowed game textures.
class Ornament extends Control:
	func _ready() -> void:
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
	func _draw() -> void:
		if size.x<50 or size.y<50: return
		var bronze:=Color("695437")
		var gold:=Color("b69a65")
		var glint:=Color("e0c28a")
		draw_rect(Rect2(Vector2(5,5),size-Vector2(10,10)),bronze,false,1.0)
		draw_rect(Rect2(Vector2(8,8),size-Vector2(16,16)),Color("30291f"),false,1.0)
		for corner in [Vector2(7,7),Vector2(size.x-7,7),Vector2(7,size.y-7),size-Vector2(7,7)]:
			var dx:=1.0 if corner.x<size.x/2.0 else -1.0
			var dy:=1.0 if corner.y<size.y/2.0 else -1.0
			var x:=Vector2(dx,0); var y:=Vector2(0,dy)
			draw_polyline(PackedVector2Array([corner+y*29,corner+y*9+x*3,corner+x*9+y*3,corner+x*29]),gold,2.0,true)
			draw_polyline(PackedVector2Array([corner+y*20,corner+y*8+x*8,corner+x*20]),bronze,1.0,true)
			var c: Vector2=corner+(x+y)*5
			draw_colored_polygon(PackedVector2Array([c-Vector2(0,4),c+Vector2(4,0),c+Vector2(0,4),c-Vector2(4,0)]),glint)
		for yy in [5.0,size.y-5.0]:
			var c:=Vector2(size.x/2.0,yy)
			draw_colored_polygon(PackedVector2Array([c-Vector2(10,0),c-Vector2(0,3),c+Vector2(10,0),c+Vector2(0,3)]),gold)

class Rule extends Control:
	func _ready() -> void:
		mouse_filter=Control.MOUSE_FILTER_IGNORE
		custom_minimum_size.y=10
		resized.connect(queue_redraw)
	func _draw() -> void:
		var y:=size.y/2.0
		var c:=Vector2(size.x/2.0,y)
		draw_line(Vector2(0,y),c-Vector2(7,0),Color("6d593b"),1.0)
		draw_line(c+Vector2(7,0),Vector2(size.x,y),Color("6d593b"),1.0)
		draw_colored_polygon(PackedVector2Array([c-Vector2(4,0),c-Vector2(0,3),c+Vector2(4,0),c+Vector2(0,3)]),Color("b69a65"))

func build(m: Dictionary, icon: Texture2D) -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("111217"); style.border_color=Color("a38a62")
	style.set_border_width_all(2); style.set_content_margin_all(19)
	style.shadow_color=Color(0,0,0,0.78); style.shadow_size=8
	add_theme_stylebox_override("panel",style)
	custom_minimum_size.x=390
	body=VBoxContainer.new(); body.add_theme_constant_override("separation",5)
	add_child(body)
	var header:=HBoxContainer.new(); header.add_theme_constant_override("separation",12); body.add_child(header)
	if icon!=null:
		var socket:=PanelContainer.new()
		var bezel:=StyleBoxFlat.new(); bezel.bg_color=Color("08090c")
		bezel.border_color=Color("b69a65"); bezel.set_border_width_all(2); bezel.set_content_margin_all(3)
		socket.add_theme_stylebox_override("panel",bezel)
		var art:=TextureRect.new(); art.texture=icon; art.custom_minimum_size=Vector2(52,52)
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter=Control.MOUSE_FILTER_IGNORE
		socket.add_child(art); header.add_child(socket)
	var heading:=VBoxContainer.new(); heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_theme_constant_override("separation",2); header.add_child(heading)
	var title_face:=FontVariation.new(); title_face.base_font=CINZEL; title_face.variation_embolden=0.35
	var title:=line(m.name,23,GOLD,title_face); title.add_theme_color_override("font_shadow_color",Color("08090c"))
	title.add_theme_constant_override("shadow_offset_y",1); heading.add_child(title)
	heading.add_child(line(m.classification,12,Schools.color_for(m.school),CINZEL))
	var italic_face:=FontVariation.new(); italic_face.base_font=CINZEL
	italic_face.variation_transform=Transform2D(Vector2(1,0),Vector2(-0.16,1),Vector2.ZERO)
	if m.rank>0: heading.add_child(line("Rank %d" % m.rank,12,MUTED,italic_face))
	body.add_child(Rule.new())
	var has_damage:=false
	for row in m.rows:
		var key:=String(row[0])
		if key.contains("damage") or key.begins_with("Burn ·") or key.begins_with("Added "): has_damage=true
		var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",12); body.add_child(h)
		var label:=line(key,13,MUTED,CINZEL)
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(label)
		var value:=line(row[1],15,row[2],CINZEL); value.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		value.custom_minimum_size.x=96; h.add_child(value)
	if has_damage: body.add_child(line("Before target mitigation; non-critical.",12,MUTED,LATO))
	if not m.rows.is_empty(): body.add_child(Rule.new())
	if not String(m.description).is_empty(): body.add_child(line(m.description,15,BODY,LATO))
	if not m.requirements.is_empty():
		body.add_child(Rule.new())
		for requirement in m.requirements: body.add_child(line(requirement,13,Color("d99386"),LATO))
	# The overlay belongs to a plain Control nested in the content, so the
	# PanelContainer cannot stretch it as a competing content child.
	var overlay:=Control.new(); overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(overlay)
	var ornament:=Ornament.new(); overlay.add_child(ornament)
	var sync:=func() -> void:
		ornament.position=-body.position-overlay.position
		ornament.size=size
	resized.connect(sync)
	body.resized.connect(sync)
	overlay.item_rect_changed.connect(sync)
	sync.call_deferred()
