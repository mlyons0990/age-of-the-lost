extends SceneTree
const U := preload("res://scripts/utility_affixes.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	if U.FAMILIES.size()!=9: failures.append("family count")
	var stats := U.collect({"weapon":{"slot":"weapon","physical_mitigation":0.1,"resource_generation":0.2},"armor":{"slot":"armor","physical_mitigation":0.1},"belt":{"slot":"belt","potion_effectiveness":0.3,"resource_capacity":30.0}})
	if not is_equal_approx(stats.physical_mitigation,0.1): failures.append("slot legality")
	if not is_equal_approx(stats.resource_capacity,30.0): failures.append("native units")
	if not is_equal_approx(U.physical_after_armor(80.0,0.1),72.0): failures.append("mitigation")
	if not is_equal_approx(U.after_block(100.0,0.2,0.2,0.1,true),50.0): failures.append("block")
	if not is_equal_approx(U.after_block(100.0,0.2,0.2,0.1,false),100.0): failures.append("no shield")
	if not is_equal_approx(U.reduced_cost(100.0,0.9),50.0): failures.append("cost cap")
	print("Utility checks: ",failures)
	quit(0 if failures.is_empty() else 1)
