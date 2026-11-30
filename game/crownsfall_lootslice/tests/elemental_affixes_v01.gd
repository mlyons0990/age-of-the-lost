extends SceneTree
const E := preload("res://scripts/elemental_affixes.gd")
const R := preload("res://scripts/effect_resolver.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	var families := E.families()
	if families.size()!=21: failures.append("family count")
	for f in families:
		if f.id.begins_with("resist_") and ("weapon" in f.slots or "staff" in f.slots or "wand" in f.slots): failures.append("defensive weapon")
	var stats := E.collect({"weapon":{"slot":"weapon","added_fire":30.0,"resist_fire":0.25,"penetrate_fire":0.1},"helm":{"slot":"helm","resist_fire":0.2,"added_fire":50.0},"ring1":{"slot":"ring","added_fire":10.0,"resist_fire":0.1}})
	if not is_equal_approx(stats.added_damage.fire,40.0): failures.append("added damage or illegal slot")
	if not is_equal_approx(stats.resistances.fire,0.3): failures.append("resistance or illegal slot")
	if not is_equal_approx(stats.penetration.fire,0.1): failures.append("penetration")
	stats["dmg"]=100.0
	var packet := R.snapshot({"id":"test","dmg":2.0,"scaling":"weapon"},stats)
	if not is_equal_approx(packet.added_damage.fire,80.0): failures.append("weapon snapshot")
	stats.added_damage.fire=0.0
	if not is_equal_approx(packet.added_damage.fire,80.0): failures.append("snapshot changed")
	var spell := R.snapshot({"id":"test_spell","dmg":1.0,"scaling":"spell"},stats)
	if not spell.added_damage.is_empty(): failures.append("flat weapon damage on spell")
	print("Elemental affix checks: ",failures)
	quit(0 if failures.is_empty() else 1)
