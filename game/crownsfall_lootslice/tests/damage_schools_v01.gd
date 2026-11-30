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
	print("Damage school checks: ",failures)
	quit(0 if failures.is_empty() else 1)
