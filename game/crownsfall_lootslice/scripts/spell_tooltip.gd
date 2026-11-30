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
	var m := {"name":String(sk.get("name","Unknown ability")),"description":String(sk.get("desc","")),"classification":"Passive training" if passive else school.capitalize()+" · "+kind.capitalize(),"rank":int(sk.get("spell_rank",0)),"school":school,"learned":learned,"rows":[],"requirements":[]}
	if not learned:
		m.requirements.append("Requires level %d" % int(sk.get("level",1)))
		if not spec_name.is_empty(): m.requirements.append("Specialization: "+spec_name)
		if sk.has("discovery"): m.requirements.append("Recover the plaza stone memory")
	if passive: return m
	var rows: Array=m.rows
	var packet:=Resolver.snapshot(sk,stats,multiplier)
	if cost>0.0: rows.append(["Mana cost","%.1f" % cost,Color("8cafff")])
	elif kind!="aura": rows.append(["Mana cost","Free",Color("8cafff")])
	var cooldown:=float(sk.get("cd",0.0))*(1.0-clampf(float(stats.get("m",{}).get("cdr",0.0)),0.0,0.6))
	if sk.get("id","")=="slash": cooldown/=clampf(1.0+float(stats.get("attack_speed_additive",0.0)),1.0,3.0)
	if cooldown>0.0: rows.append(["Cooldown","%.2f s" % cooldown,BODY])
	var cast:=float(sk.get("cast_time",0.0))
	if sk.get("scaling","weapon")=="spell": cast/=clampf(1.0+float(stats.get("cast_speed_additive",0.0)),1.0,3.0)
	rows.append(["Cast time","Instant" if cast<=0.0 else "%.2f s" % cast,BODY])
	if float(sk.get("range",0.0))>0.0: rows.append(["Range","%.1f units" % float(sk.range),BODY])
	if float(sk.get("radius",0.0))>0.0: rows.append(["Base radius","%.1f units" % float(sk.radius),BODY])
	if float(packet.direct)>0.0:
		rows.append(["Pulse damage" if kind=="aura" else "Direct damage","%.0f–%.0f" % [packet.direct*0.9,packet.direct*1.1],Schools.color_for(school)])
	for element in packet.added_damage:
		var amount:=float(packet.added_damage[element])
		if amount>0: rows.append(["Added "+String(element),"%.0f–%.0f" % [amount*0.9,amount*1.1],Schools.color_for(element)])
	if packet.burn_dps>0.0: rows.append(["Burn · %.1fs" % packet.burn_duration,"%.1f/s" % packet.burn_dps,Schools.color_for("fire")])
	if packet.mana_gain>0.0: rows.append(["Mana on first hit","%.0f" % packet.mana_gain,Color("8cafff")])
	if kind=="ward": rows.append(["Absorption · %.1fs" % float(sk.duration),str(Resolver.ward_capacity(sk,stats)),GOLD])
	if kind=="aura":
		rows.append(["Upkeep","%.2f Mana/s" % (float(sk.pulse_cost)/maxf(0.01,float(sk.pulse_interval))),Color("8cafff")])
		rows.append(["Pulse interval","%.2f s" % float(sk.pulse_interval),BODY])
		rows.append(["Natural Mana regen","25%",MUTED])
	if kind=="buff":
		rows.append(["Life restored","%.0f%%" % (100.0*(float(sk.get("heal",0))+float(stats.get("m",{}).get("rally_heal",0)))),Color("a9cb94")])
		rows.append(["Damage buff · %.1fs" % float(sk.duration),"+%.0f%%" % (100.0*float(sk.get("dmg_buff",0))),GOLD])
	if sk.has("heal_per_hit"): rows.append(["Life per target hit","%.0f%%" % (100.0*float(sk.heal_per_hit)),Color("a9cb94")])
	if packet.slow>0.0: rows.append(["Slow · %.1fs" % packet.slow_duration,"%.0f%%" % (packet.slow*100),Schools.color_for("frost")])
	if packet.stun>0.0: rows.append(["Base stun","%.1f s" % packet.stun,BODY])
	if sk.has("pierce"): rows.append(["Targets pierced",str(sk.pierce),BODY])
	if float(sk.get("delay",0.0))>0.0: rows.append(["Impact delay","%.2f s" % float(sk.delay),BODY])
	return m

static func for_player(player: Node, sk: Dictionary, learned: bool, icon: Texture2D=null, passive:=false) -> Control:
	var spec_name:=""
	for key in GD.SPECS:
		if GD.SPECS[key].skill.id==sk.get("id",""): spec_name=GD.SPECS[key].name
	var m: Dictionary
	if passive: m=model(sk,{},1.0,0.0,learned,spec_name,true)
	else: m=model(sk,player.stats(),player.damage_multiplier(sk),player.spell_mana_cost(sk),learned,spec_name)
	var result:=new()
	result.build(m,icon)
	return result

func line(text: String, size_px: int, color: Color, font: Font=LATO) -> Label:
	var l:=Label.new(); l.text=text; l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",size_px); l.add_theme_color_override("font_color",color)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

func build(m: Dictionary, icon: Texture2D) -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var style:=StyleBoxFlat.new(); style.bg_color=Color("111217"); style.border_color=Color("a38a62")
	style.set_border_width_all(2); style.set_content_margin_all(15)
	style.shadow_color=Color(0,0,0,0.7); style.shadow_size=5
	add_theme_stylebox_override("panel",style)
	custom_minimum_size.x=360
	body=VBoxContainer.new(); body.add_theme_constant_override("separation",6); add_child(body)
	var header:=HBoxContainer.new(); body.add_child(header)
	if icon!=null:
		var art:=TextureRect.new(); art.texture=icon; art.custom_minimum_size=Vector2(48,48)
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		header.add_child(art)
	var heading:=VBoxContainer.new(); heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL; header.add_child(heading)
	heading.add_child(line(m.name,22,GOLD,CINZEL))
	heading.add_child(line(m.classification,13,Schools.color_for(m.school),CINZEL))
	if m.rank>0: heading.add_child(line("Rank %d" % m.rank,13,MUTED,CINZEL))
	body.add_child(HSeparator.new())
	for row in m.rows:
		var h:=HBoxContainer.new(); body.add_child(h)
		var label:=line(row[0],14,MUTED); label.size_flags_horizontal=Control.SIZE_EXPAND_FILL; h.add_child(label)
		h.add_child(line(row[1],15,row[2],CINZEL))
	if not m.rows.is_empty(): body.add_child(HSeparator.new())
	if not String(m.description).is_empty(): body.add_child(line(m.description,15,BODY))
	if not m.requirements.is_empty():
		body.add_child(HSeparator.new())
		for requirement in m.requirements: body.add_child(line(requirement,14,Color("d99386")))
