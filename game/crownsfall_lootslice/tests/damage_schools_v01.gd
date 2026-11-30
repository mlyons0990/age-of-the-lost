extends SceneTree
const D := preload("res://scripts/damage_schools.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	for school in D.SCHOOLS:
		if not is_equal_approx(D.mitigate(100.0,school,{}, {},1),100.0): failures.append("neutral "+school)
		if not D.COLORS.has(school): failures.append("missing palette "+school)
		if school=="physical": continue
		if not is_equal_approx(D.mitigate(100.0,school,{school:0.3},{school:0.1},1),80.0): failures.append("penetration "+school)
		if not is_equal_approx(D.mitigate(100.0,school,{school:1.0},{},1),25.0): failures.append("cap "+school)
		if not is_equal_approx(D.mitigate(100.0,school,{school:0.0},{school:1.0},1),150.0): failures.append("floor "+school)
	var mix := D.resolve_components({"physical":100.0,"fire":40.0},{"armor":13.0,"fire":0.3},{},1)
	if not is_equal_approx(mix.total,108.0): failures.append("mixed component mitigation")
	if D.mitigate(100.0,"unknown",{}, {},1)!=0.0: failures.append("unknown school")
	var packet := {"school":"physical","direct":100.0,"added_damage":{"fire":40.0,"frost":20.0},"crit_multiplier":1.5}
	var hit := D.hit_components(packet,1.0,false,{"armor":13.0,"fire":0.3,"frost":0.1},1)
	if hit.damage!=126 or hit.components.physical!=80 or hit.components.fire!=28 or hit.components.frost!=18: failures.append("mixed hit")
	var critical := D.hit_components(packet,1.0,true,{"armor":13.0,"fire":0.3,"frost":0.1},1)
	if critical.damage!=189: failures.append("mixed critical")
	var small := D.hit_components({"school":"physical","direct":0.4,"added_damage":{"fire":0.4,"frost":0.4}},1.0,false,{},1)
	var sum := 0
	for component in small.components.values(): sum+=int(component)
	if small.damage!=1 or sum!=small.damage: failures.append("rounding conservation")
	print("Damage school checks: ",failures)
	quit(0 if failures.is_empty() else 1)
