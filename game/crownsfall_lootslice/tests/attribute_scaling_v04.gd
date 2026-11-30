extends SceneTree
const A := preload("res://scripts/attribute_scaling.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	var stats := ["strength","dexterity","vitality","intelligence","wisdom","charisma"]
	for class_id in A.ENHANCED:
		for stat in stats:
			var priority: int = A.ENHANCED[class_id].find(stat)
			var expected := 1.5 if priority == 0 else (1.25 if priority == 1 else 1.0)
			if not is_equal_approx(A.coefficient(class_id,stat),expected): failures.append("invalid coefficient "+class_id+" "+stat)
		var raw := {"strength":100,"dexterity":100,"vitality":100,"intelligence":100,"wisdom":100,"charisma":100}
		var result := A.bonuses(raw,class_id)
		var ic := A.coefficient(class_id,"intelligence")
		var resource := (500.0 if ic==1.5 else 300.0*ic) + 100.0*A.coefficient(class_id,"wisdom")
		if not is_equal_approx(result.max_resource,resource): failures.append("resource capacity "+class_id)
		if not is_equal_approx(result.resource_regen_per_second,12.0*A.coefficient(class_id,"wisdom")): failures.append("resource regeneration "+class_id)
		if A.resource_id(class_id).is_empty() or result.has("max_mana"): failures.append("resource identity "+class_id)
		if not is_equal_approx(result.attack_speed_additive,0.25*A.coefficient(class_id,"dexterity")): failures.append("attack speed "+class_id)
		if not is_equal_approx(result.max_hp,400.0*A.coefficient(class_id,"vitality")): failures.append("life "+class_id)
		if not is_equal_approx(result.physical_attack_power_additive,0.8*A.coefficient(class_id,"strength")): failures.append("AP "+class_id)
	print("Attribute scaling failures: ",failures)
	quit(0 if failures.is_empty() else 1)
