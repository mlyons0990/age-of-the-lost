extends SceneTree
const T := preload("res://scripts/spell_tooltip.gd")
const GD := preload("res://scripts/game_data.gd")
const Mastery := preload("res://scripts/mastery_data.gd")
const Ranks := preload("res://scripts/mage_spell_ranks.gd")
func _initialize() -> void:
	var failures: Array[String]=[]
	var stats := {"max_hp":1000.0,"dmg":100.0,"spell_power":500.0,"m":{"cdr":0.2,"rally_heal":0.1}}
	var ids := GD.spells()
	if ids.size()!=19: failures.append("ability coverage changed")
	for id in ids:
		var sk: Dictionary=ids[id]
		var m:=T.model(sk,stats,1.0,float(sk.mana),true)
		if m.name!=sk.name or m.rows.is_empty(): failures.append(id)
		if not T.model(sk,stats,1.0,float(sk.mana),false).requirements.size()>0: failures.append("locked "+id)
	var cinder:=Ranks.apply(ids.cinder_thread,70,10)
	var c:=T.model(cinder,stats,1.0,0.0,true)
	if "Restore 3 mana" in c.description: failures.append("stale builder description")
	var ward:=Mastery.definition(ids.ashen_ward,{"ward_temper":2})
	var aura:=Mastery.definition(ids.ashen_ward,{"ward_temper":1,"ember_aura":1},true)
	for sk in [ward,aura]:
		var m:=T.model(sk,stats,1.0,float(sk.mana),true)
		if m.rows.is_empty(): failures.append("mastery variant")
	print("Tooltip audit: ",failures)
	quit(0 if failures.is_empty() else 1)
