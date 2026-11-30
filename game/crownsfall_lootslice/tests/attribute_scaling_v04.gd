extends SceneTree
const A := preload("res://scripts/attribute_scaling.gd")
func _initialize() -> void:
	var failures: Array[String] = []
	var stats := ["strength","dexterity","vitality","intelligence","wisdom","charisma"]
	for class_id in A.ENHANCED:
		var count := 0
		for stat in stats:
			var c := A.coefficient(class_id,stat)
			if c==1.5: count+=1
			elif c!=1.0: failures.append("invalid coefficient")
		if count!=2: failures.append("invalid class pair")
		var raw := {"strength":100,"dexterity":100,"vitality":100,"intelligence":100,"wisdom":0,"charisma":100}
		var result := A.bonuses(raw,class_id)
		var mana := 500.0 if "intelligence" in A.ENHANCED[class_id] else 300.0
		if not is_equal_approx(result.max_mana,mana): failures.append("mana "+class_id)
		if not is_equal_approx(result.attack_speed_additive,0.25*A.coefficient(class_id,"dexterity")): failures.append("attack speed "+class_id)
		if not is_equal_approx(result.max_hp,400.0*A.coefficient(class_id,"vitality")): failures.append("life "+class_id)
		if not is_equal_approx(result.physical_attack_power_additive,0.8*A.coefficient(class_id,"strength")): failures.append("AP "+class_id)
	print("Attribute scaling failures: ",failures)
	quit(0 if failures.is_empty() else 1)
