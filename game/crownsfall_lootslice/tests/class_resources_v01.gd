extends SceneTree
const R := preload("res://scripts/class_resources.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	for id in R.CLASSES:
		var d := R.derive(id,100.0,2.0,{"max_resource":100.0,"resource_regen_per_second":10.0},{"resource_capacity":20.0,"resource_regeneration":3.0})
		var c := float(R.CLASSES[id].conversion)
		if not is_equal_approx(d.maximum,round(120.0+100.0*c)): failures.append("capacity "+id)
		if not is_equal_approx(d.regeneration,5.0+10.0*c): failures.append("regen "+id)
	var flat := R.quote_cost({"mode":"flat","flat":40.0},100.0,150.0,0.25)
	if not is_equal_approx(flat.cost,30.0): failures.append("flat")
	var hybrid := R.quote_cost({"mode":"hybrid","flat":10.0,"percent":0.2},100.0,200.0,0.0)
	if not is_equal_approx(hybrid.cost,50.0): failures.append("hybrid")
	if not R.quote_cost({"mode":"percent","percent":0.5},20.0,100.0,0.0).is_empty(): failures.append("unaffordable")
	var variable := R.quote_cost({"mode":"variable","minimum":10.0,"maximum":50.0},30.0,100.0,0.0)
	if not is_equal_approx(variable.cost,30.0): failures.append("bounded variable")
	if not is_equal_approx(R.event_gain("warrior","attack",20.0,0.5,90.0,100.0),10.0): failures.append("generation cap")
	if R.event_gain("warrior","attack",20.0,0.0,0.0,100.0,1)!=0.0: failures.append("recursive gain")
	if R.event_gain("mage","attack",20.0,0.0,0.0,100.0)!=0.0: failures.append("wrong class event")
	if not is_equal_approx(R.tick("warrior",50.0,100.0,1.0,5.0,2.0,false),42.0): failures.append("rage decay")
	print("Resource checks: ",failures)
	quit(0 if failures.is_empty() else 1)
