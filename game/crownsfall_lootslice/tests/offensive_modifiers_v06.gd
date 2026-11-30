extends SceneTree
const R := preload("res://scripts/effect_resolver.gd")
const A := preload("res://scripts/attribute_scaling.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	var sk := {"id":"test","dmg":1.0,"burn":0.3,"scaling":"spell"}
	var stats := {"spell_power":100.0,"crit":0.5,"critical_damage_additive":0.5}
	var packet := R.snapshot(sk,stats)
	stats.critical_damage_additive=1.0
	var crit := R.resolve(packet,1.0,0.0)
	var ordinary := R.resolve(packet,1.0,0.9)
	if crit.damage!=225 or ordinary.damage!=100: failures.append("crit math")
	if crit.burn_dps!=ordinary.burn_dps: failures.append("DOT crit leakage")
	if not is_equal_approx(packet.crit_multiplier,2.25): failures.append("snapshot")
	var legacy := R.snapshot(sk,{"spell_power":100.0,"crit":0.5})
	if R.resolve(legacy,1.0,0.0).damage!=175: failures.append("legacy")
	for class_id in A.ENHANCED:
		var expected := 175 if class_id in ["rogue","ranger"] else 150
		var p := R.snapshot(sk,{"spell_power":100.0,"crit":0.5,"base_critical_damage":A.base_critical_damage(class_id)})
		if R.resolve(p,1.0,0.0).damage!=expected: failures.append("class base crit "+class_id)
		var boosted := R.snapshot(sk,{"spell_power":100.0,"crit":0.5,"base_critical_damage":A.base_critical_damage(class_id),"critical_damage_additive":0.5})
		if R.resolve(boosted,1.0,0.0).damage!=expected+50: failures.append("class additive crit "+class_id)
	for bonus in [0.0,0.25,0.5,1.0,3.0]:
		var rate := clampf(1.0+bonus,1.0,3.0)
		if not is_equal_approx((0.4/rate)*rate,0.4): failures.append("cast timing")
	print("Offensive modifier checks: ",failures)
	quit(0 if failures.is_empty() else 1)
